from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.db import IntegrityError
from django.db.models import Count, Q
from django.http import FileResponse, HttpResponse, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.assets.models import AssetAssignment
from apps.attendance.models import AttendanceDay
from apps.core.access import can_act, current_employee, has_perm, require
from apps.core.http import safe_next
from apps.core.money import dmy, inr
from apps.core.present import plain, qtabs, render_module, status
from apps.engage.models import Praise
from apps.leave.models import LeaveRequest
from apps.organization.models import BusinessUnit, Company, CompanyDocument, CostCenter, Department, Designation, Location
from apps.payroll.models import EmployeeSalary
from apps.people.forms import ProfileForm
from apps.people.models import DocumentType, Employee, EmployeeDocument, EmployeePersonal, OnboardingTask, Resignation
from apps.people.services import ESCALATE_AFTER_DAYS, chase_overdue_onboarding
from apps.performance.models import Review


def _can_pay(request, employee):
    me = current_employee(request.user)
    if me and me.id == employee.id:
        return True
    return has_perm(request.user, "payroll.view")


def _directory_people(request):
    from apps.people.services import close_finished_exits

    close_finished_exits()
    qs = Employee.objects.exclude(employment_status=Employee.Status.EXITED).select_related("department", "designation", "location", "business_unit", "cost_center", "manager")
    q = request.GET.get("q", "").strip()
    unit = request.GET.get("unit", "")
    department = request.GET.get("department", "")
    location = request.GET.get("location", "")
    cost = request.GET.get("cost", "")
    legal = request.GET.get("legal", "")
    if q:
        qs = qs.filter(
            Q(first_name__icontains=q)
            | Q(last_name__icontains=q)
            | Q(employee_code__icontains=q)
            | Q(work_email__icontains=q)
            | Q(designation__name__icontains=q)
            | Q(department__name__icontains=q)
        )
    if unit:
        qs = qs.filter(business_unit_id=unit)
    if department:
        qs = qs.filter(department_id=department)
    if location:
        qs = qs.filter(location_id=location)
    if cost:
        qs = qs.filter(cost_center_id=cost)
    if legal and not Company.objects.filter(pk=legal).exists():
        qs = qs.none()
    return qs, {"q": q, "unit": unit, "department": department, "location": location, "cost": cost, "legal": legal}


@login_required
def directory(request):
    require(request, "people.view")
    people, selected = _directory_people(request)
    people = list(people)
    return render(request, "people/directory.html", {
        "page_title": "Employee Directory",
        "people": people,
        "shown": len(people),
        "selected": selected,
        "units": BusinessUnit.objects.all(),
        "departments": Department.objects.all(),
        "locations": Location.objects.all(),
        "costs": CostCenter.objects.all(),
        "companies": Company.objects.all(),
        "can_add": has_perm(request.user, "people.manage"),
    })


def _org_nodes(people, query):
    needle = query.strip().lower()
    nodes = {person.id: {"employee": person, "children": [], "hit": bool(needle and (needle in person.full_name.lower() or needle in person.employee_code.lower() or needle in person.work_email.lower()))} for person in people}
    roots = []
    for person in people:
        node = nodes[person.id]
        if person.manager_id and person.manager_id in nodes:
            nodes[person.manager_id]["children"].append(node)
        else:
            roots.append(node)
    for node in nodes.values():
        node["children"].sort(key=lambda item: item["employee"].full_name)
    roots.sort(key=lambda item: item["employee"].full_name)
    return roots


@login_required
def org_chart(request):
    require(request, "people.view")
    me = current_employee(request.user)
    query = request.GET.get("q", "").strip()
    scope = request.GET.get("group") or ""
    grouped = scope == "department"
    mine = scope == "mine"
    people = list(Employee.objects.exclude(employment_status=Employee.Status.EXITED).select_related("designation", "department", "location", "business_unit"))
    groups = []
    if grouped or mine:
        for department in Department.objects.order_by("name"):
            if mine and (me is None or department.id != me.department_id):
                continue
            members = [person for person in people if person.department_id == department.id]
            if members:
                groups.append({"department": department, "people": members})
    return render(request, "people/org_chart.html", {
        "page_title": "Organization Tree",
        "roots": _org_nodes(people, query),
        "groups": groups,
        "grouped": grouped,
        "mine": mine,
        "query": query,
        "me": me,
    })


def _org_code(value):
    return "".join(char for char in (value or "").upper() if char.isalnum())[:16]


def _can_manage_org(request):
    return has_perm(request.user, "people.manage")


def _save_org_master(request, kind):
    if request.method != "POST" or not _can_manage_org(request):
        return False
    name = (request.POST.get("name") or "").strip()
    code = _org_code(request.POST.get("code"))
    if not name:
        messages.error(request, "Add a name.")
        return "error"
    try:
        if kind == "unit":
            if not code:
                raise ValueError("Add a short code.")
            BusinessUnit.objects.create(name=name[:80], code=code, head_name=(request.POST.get("head") or "").strip()[:120])
        elif kind == "department":
            if not code:
                raise ValueError("Add a short code.")
            unit = BusinessUnit.objects.filter(pk=request.POST.get("unit")).first()
            if unit is None:
                raise ValueError("Choose a business unit.")
            Department.objects.create(name=name[:80], code=code, business_unit=unit)
        elif kind == "location":
            city = (request.POST.get("city") or "").strip()
            state = (request.POST.get("state") or "").strip()
            if not code or not city or not state:
                raise ValueError("Add a code, city, and state.")
            Location.objects.create(
                name=name[:80],
                code=code,
                city=city[:80],
                state=state[:80],
                address=(request.POST.get("address") or "").strip()[:240],
                is_headquarters=request.POST.get("headquarters") == "on",
            )
        elif kind == "title":
            Designation.objects.create(name=name[:80], band=(request.POST.get("band") or "").strip()[:20])
    except ValueError as exc:
        messages.error(request, str(exc))
        return "error"
    except IntegrityError:
        messages.error(request, "That name or code is already in use.")
        return "error"
    messages.success(request, f"{name} added.")
    return "ok"


def _org_redirect(url_name, outcome):
    if not outcome:
        return None
    target = reverse(url_name)
    if outcome == "error":
        target += "?form=1"
    return redirect(target)


@login_required
def departments(request):
    require(request, "people.view")
    bounced = _org_redirect("people:departments", _save_org_master(request, "department"))
    if bounced:
        return bounced
    rows = []
    for dept in Department.objects.select_related("business_unit").annotate(headcount=Count("employees")):
        rows.append({"cells": [plain(dept.name), plain(dept.code), plain(dept.business_unit.name), plain(dept.headcount)]})
    form = []
    if _can_manage_org(request):
        form = [
            {"name": "name", "label": "Department", "required": True},
            {"name": "code", "label": "Code", "required": True},
            {"name": "unit", "label": "Business unit", "required": True, "options": [(unit.pk, unit.name) for unit in BusinessUnit.objects.all()]},
        ]
    return render_module(request, title="Departments", nav="org", crumbs=["Org", "Departments"], columns=["Department", "Code", "Business unit", "People"], rows=rows, intro="How TIF Technologies is organised.", add_form=form, add_title="Add department", open_form=request.GET.get("form") == "1")


@login_required
def units(request):
    require(request, "people.view")
    bounced = _org_redirect("people:units", _save_org_master(request, "unit"))
    if bounced:
        return bounced
    rows = [{"cells": [plain(unit.name), plain(unit.code), plain(unit.head_name or "—")]} for unit in BusinessUnit.objects.all()]
    form = [{"name": "name", "label": "Business unit", "required": True}, {"name": "code", "label": "Code", "required": True}, {"name": "head", "label": "Head"}] if _can_manage_org(request) else []
    return render_module(request, title="Business units", nav="org", crumbs=["Org", "Business units"], columns=["Unit", "Code", "Head"], rows=rows, intro="The operating units cost and headcount roll up to.", add_form=form, add_title="Add business unit", open_form=request.GET.get("form") == "1")


@login_required
def locations(request):
    require(request, "people.view")
    bounced = _org_redirect("people:locations", _save_org_master(request, "location"))
    if bounced:
        return bounced
    rows = []
    for loc in Location.objects.all():
        rows.append({"cells": [plain(loc.name), plain(loc.city), plain(loc.state), plain("Headquarters" if loc.is_headquarters else "Office"), plain(loc.address)]})
    form = []
    if _can_manage_org(request):
        form = [
            {"name": "name", "label": "Location", "required": True},
            {"name": "code", "label": "Code", "required": True},
            {"name": "city", "label": "City", "required": True},
            {"name": "state", "label": "State", "required": True},
            {"name": "address", "label": "Address"},
            {"name": "headquarters", "label": "Headquarters", "kind": "check"},
        ]
    return render_module(request, title="Locations", nav="org", crumbs=["Org", "Locations"], columns=["Name", "City", "State", "Kind", "Address"], rows=rows, intro="Offices employees can be assigned to.", add_form=form, add_title="Add location", open_form=request.GET.get("form") == "1")


@login_required
def titles(request):
    require(request, "people.view")
    bounced = _org_redirect("people:titles", _save_org_master(request, "title"))
    if bounced:
        return bounced
    rows = [{"cells": [plain(item.name), plain(item.band or "—"), plain(item.employees.count())]} for item in Designation.objects.all()]
    form = [{"name": "name", "label": "Job title", "required": True}, {"name": "band", "label": "Band"}] if _can_manage_org(request) else []
    return render_module(request, title="Job titles", nav="org", crumbs=["Org", "Job titles"], columns=["Title", "Band", "People"], rows=rows, intro="Titles used on offers, letters, and the directory.", add_form=form, add_title="Add job title", open_form=request.GET.get("form") == "1")


@login_required
def onboarding(request):
    require(request, "people.view")
    if request.method == "POST" and has_perm(request.user, "people.manage"):
        task = get_object_or_404(OnboardingTask, pk=request.POST.get("task"))
        task.is_done = not task.is_done
        task.save(update_fields=["is_done"])
        return redirect("people:onboarding")
    today = timezone.localdate()
    chase_overdue_onboarding(today)
    rows = []
    overdue = escalated = 0
    for task in OnboardingTask.objects.select_related("employee__manager", "owner").order_by("is_done", "due_on"):
        actions = []
        if has_perm(request.user, "people.manage"):
            actions.append({"label": "Done" if not task.is_done else "Reopen", "href": reverse("people:onboarding"), "action": "toggle", "tone": "btn-ghost", "fields": {"task": task.pk}})
        due = dmy(task.due_on)
        tone = ""
        state = status("completed" if task.is_done else "pending")
        if not task.is_done and task.due_on and task.due_on < today:
            late = (today - task.due_on).days
            due = f"{dmy(task.due_on)} · {late} days late"
            overdue += 1
            if late >= ESCALATE_AFTER_DAYS:
                manager = task.employee.manager
                who = manager.full_name if manager else "HR"
                due = f"{due} · Escalated to {who}"
                state = status("escalated")
                tone = "escalated"
                escalated += 1
            else:
                state = status("overdue")
                tone = "overdue"
        rows.append({"cells": [plain(task.employee.full_name, reverse("people:employee", args=[task.employee.employee_code])), plain(task.title), plain(due), state], "actions": actions, "tone": tone})
    return render_module(
        request,
        title="Onboarding",
        nav="org",
        crumbs=["Org", "Onboarding"],
        columns=["Employee", "Task", "Due", "Status", ""],
        rows=rows,
        intro="Past-due tasks are highlighted in red. The owner is reminded each day, and a task still open after 7 days is escalated to the manager.",
        stats=[{"label": "Overdue", "value": overdue}, {"label": "Escalated", "value": escalated}],
    )


@login_required
def exits(request):
    require(request, "people.view")
    rows = []
    for item in Resignation.objects.select_related("employee", "approver"):
        rows.append({"cells": [
            plain(item.employee.full_name, reverse("people:employee", args=[item.employee.employee_code])),
            plain(dmy(item.submitted_on)),
            plain(dmy(item.requested_last_day)),
            plain(item.approver.full_name if item.approver else "—"),
            status(item.status),
        ]})
    return render_module(request, title="Exits", nav="org", crumbs=["Org", "Exits"], columns=["Employee", "Submitted", "Requested last day", "Approver", "Status"], rows=rows, intro="Resignations and completed exits.")


@login_required
def decide_exit(request, pk):
    item = get_object_or_404(Resignation, pk=pk)
    if not can_act(request, item, "people.manage"):
        raise PermissionDenied("You cannot decide this exit.")
    if request.method == "POST" and item.status == Resignation.Status.PENDING:
        action = request.POST.get("action")
        item.decision_note = request.POST.get("note", "")
        if action == "approve":
            item.status = Resignation.Status.APPROVED
            item.approved_last_day = item.requested_last_day
            item.employee.employment_status = Employee.Status.NOTICE
            item.employee.save(update_fields=["employment_status", "updated_at"])
            from apps.assets.models import AssetAssignment
            from apps.core.notices import send_notice

            names = [
                assignment.asset.name
                for assignment in AssetAssignment.objects.filter(employee=item.employee, returned_on__isnull=True).select_related("asset")
                if assignment.asset_id
            ]
            send_notice(
                "exit_initiated",
                item.employee.work_email,
                greeting=item.employee.full_name,
                employee=item.employee.full_name,
                lines=[
                    ("Exit Date", dmy(item.approved_last_day or item.requested_last_day)),
                    ("Assets", ", ".join(names) if names else "NOT ASSIGNED"),
                ],
            )
            messages.success(request, f"{item.employee.full_name} is now on notice.")
        elif action == "reject":
            item.status = Resignation.Status.REJECTED if False else Resignation.Status.WITHDRAWN
            messages.success(request, "Exit request sent back.")
        item.save()
    return redirect(safe_next(request, reverse("portal:inbox")))


@login_required
def documents(request):
    require(request, "people.view")
    if request.method == "POST" and has_perm(request.user, "people.manage"):
        title = (request.POST.get("title") or "").strip()
        category = (request.POST.get("category") or "Policies").strip() or "Policies"
        upload = request.FILES.get("file")
        if title and not upload:
            messages.error(request, "Attach the file before saving the document.")
            return redirect("people:documents")
        if title:
            CompanyDocument.objects.create(
                title=title[:160],
                category=category[:60],
                description=(request.POST.get("description") or "").strip(),
                file=upload,
                published_on=timezone.localdate(),
                expires_on=request.POST.get("expires_on") or None,
                size_bytes=upload.size if upload else 0,
            )
            messages.success(request, f"{title} added.")
        return redirect("people:documents")
    query = (request.GET.get("q") or "").strip()
    docs = CompanyDocument.objects.all()
    if query:
        docs = docs.filter(Q(title__icontains=query) | Q(description__icontains=query) | Q(category__icontains=query))
    return render(request, "people/documents.html", {
        "page_title": "Organization documents",
        "documents": docs,
        "query": query,
        "can_upload": has_perm(request.user, "people.manage"),
    })


@login_required
def document_file(request, pk):
    require(request, "people.view")
    document = get_object_or_404(CompanyDocument, pk=pk)
    if document.file:
        return FileResponse(document.file.open("rb"), as_attachment=True, filename=document.file.name.rsplit("/", 1)[-1])
    body = f"{document.title}\n\n{document.description}\n"
    response = HttpResponse(body, content_type="text/plain; charset=utf-8")
    response["Content-Disposition"] = f'inline; filename="{document.title}.txt"'
    return response


@login_required
def employee_new(request):
    require(request, "people.manage")
    from apps.people.wizard import create_from_wizard, wizard_context

    if request.method == "POST":
        employee, errors = create_from_wizard(request.POST, request)
        if employee is not None:
            invited = request.POST.get("invite") == "on"
            if invited:
                messages.success(request, f"{employee.full_name} added. They can sign in with {employee.work_email} and the temporary password Welcome@123.")
            else:
                messages.success(request, f"{employee.full_name} added. Login is created, and no invite was sent.")
            return redirect("people:employee", code=employee.employee_code)
        context = wizard_context(request.POST)
        context.update({"page_title": "Add New Employee", "errors": errors, "crumbs": ["Org", "Directory", "New"]})
        return render(request, "people/employee_wizard.html", context)
    context = wizard_context()
    context.update({"page_title": "Add New Employee", "errors": [], "crumbs": ["Org", "Directory", "New"]})
    return render(request, "people/employee_wizard.html", context)


@login_required
def add_job_title(request):
    require(request, "people.manage")
    if request.method != "POST":
        return JsonResponse({"error": "Use the add form."}, status=405)
    name = (request.POST.get("name") or "").strip()
    if not name:
        return JsonResponse({"error": "Job title is required."}, status=400)
    existing = Designation.objects.filter(name__iexact=name).first()
    if existing:
        return JsonResponse({"id": existing.pk, "name": existing.name})
    try:
        created = Designation.objects.create(name=name[:80])
    except IntegrityError:
        created = Designation.objects.filter(name__iexact=name).first()
        if created is None:
            return JsonResponse({"error": "That job title already exists."}, status=400)
    return JsonResponse({"id": created.pk, "name": created.name})


@login_required
def employee_detail(request, code):
    require(request, "people.view")
    employee = get_object_or_404(
        Employee.objects.select_related("department", "designation", "location", "manager", "business_unit", "cost_center", "personal"),
        employee_code=code,
    )
    tabs, current = qtabs(
        request,
        "people:employee",
        [("about", "About"), ("information", "Information"), ("job", "Job"), ("documents", "Documents"), ("assets", "Assets"), ("attendance", "Attendance"), ("leave", "Leave"), ("salary", "Salary"), ("timeline", "Timeline")],
        "about",
        args=[code],
    )
    if current == "salary" and not _can_pay(request, employee):
        raise PermissionDenied("Compensation is visible to the employee, HR, and payroll.")
    context = {
        "page_title": employee.full_name,
        "employee": employee,
        "tabs": tabs,
        "current": current,
        "crumbs": ["Org", "Directory", employee.full_name],
        "personal": EmployeePersonal.objects.filter(employee=employee).first(),
        "document_types": DocumentType.objects.all(),
        "addresses": employee.addresses.all(),
        "contacts": employee.emergency_contacts.all(),
        "can_message": bool(current_employee(request.user) and current_employee(request.user).pk != employee.pk and employee.employment_status != "exited"),
        "can_upload_doc": has_perm(request.user, "people.manage") or (current_employee(request.user) and current_employee(request.user).pk == employee.pk),
    }
    if current == "documents":
        context["documents"] = employee.documents.select_related("document_type")
    elif current == "assets":
        from apps.assets.models import AssetDamageCharge, AssetRequest

        asset_tab = request.GET.get("asset") or "assigned"
        if asset_tab not in {"assigned", "requests", "charges"}:
            asset_tab = "assigned"
        context["asset_tab"] = asset_tab
        context["assignments"] = AssetAssignment.objects.filter(employee=employee, returned_on__isnull=True).select_related("asset", "asset__category", "asset__asset_type")
        context["asset_requests"] = AssetRequest.objects.filter(employee=employee).select_related("category")
        context["damage_charges"] = AssetDamageCharge.objects.filter(employee=employee).select_related("asset")
    elif current in {"about", "information"}:
        personal = context["personal"]
        context["skill_list"] = [part.strip() for part in (personal.skills or "").split(",") if part.strip()] if personal else []
        context["education"] = employee.education.all()
        context["current_address"] = employee.addresses.filter(kind="current").first()
        context["permanent_address"] = employee.addresses.filter(kind="permanent").first()
        context["addresses"] = employee.addresses.all()
        context["banks"] = employee.bank_accounts.all()
        context["contacts"] = employee.emergency_contacts.all()
    elif current == "attendance":
        context["days"] = employee.attendance_days.all()[:31]
    elif current == "leave":
        context["leaves"] = employee.leave_requests.select_related("leave_type")[:20]
        context["balances"] = employee.leave_balances.select_related("leave_type").filter(year=timezone.localdate().year)
    elif current == "salary":
        context["salary"] = EmployeeSalary.objects.filter(employee=employee, is_current=True).prefetch_related("lines__component").first()
        context["payslips"] = employee.payslips.select_related("cycle")[:6]
    elif current == "timeline":
        events = []
        for item in employee.job_history.select_related("designation", "department"):
            events.append((item.effective_from, f"{item.designation.name}, {item.department.name}", item.note or "Job change"))
        for item in Praise.objects.filter(recipient=employee).select_related("author"):
            events.append((timezone.localtime(item.created_at).date(), f"Praise from {item.author.full_name}", item.message))
        for item in AssetAssignment.objects.filter(employee=employee).select_related("asset"):
            events.append((item.assigned_on, f"Asset {item.asset.tag}", item.asset.name))
        for item in Review.objects.filter(employee=employee, status="released").select_related("cycle"):
            events.append((item.cycle.end_date, item.cycle.name, f"Manager rating {item.manager_rating or '—'}"))
        context["events"] = sorted(events, key=lambda row: row[0], reverse=True)
    elif current == "personal":
        context["addresses"] = employee.addresses.all()
        context["banks"] = employee.bank_accounts.all()
        context["contacts"] = employee.emergency_contacts.all()
    return render(request, "people/employee.html", context)


@login_required
def upload_document(request, code):
    employee = get_object_or_404(Employee, employee_code=code)
    me = current_employee(request.user)
    if not has_perm(request.user, "people.manage") and not (me and me.pk == employee.pk):
        raise PermissionDenied("You can file documents only on your own profile.")
    if request.method == "POST" and request.FILES.get("file"):
        from apps.people.models import DocumentType

        doc_type = get_object_or_404(DocumentType, pk=request.POST.get("document_type"))
        EmployeeDocument.objects.create(
            employee=employee,
            document_type=doc_type,
            title=request.POST.get("title") or doc_type.name,
            file=request.FILES["file"],
        )
        messages.success(request, "Document filed.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=documents")


@login_required
def save_uan(request, code):
    employee = get_object_or_404(Employee, employee_code=code)
    me = current_employee(request.user)
    if not has_perm(request.user, "people.manage") and not (me and me.pk == employee.pk):
        raise PermissionDenied("You can update only your own UAN.")
    if request.method == "POST":
        raw = "".join(ch for ch in (request.POST.get("uan") or "") if ch.isdigit())
        if raw and len(raw) != 12:
            messages.error(request, "UAN is a 12-digit number.")
        else:
            personal, _ = EmployeePersonal.objects.get_or_create(employee=employee)
            personal.uan = raw
            personal.save(update_fields=["uan"])
            messages.success(request, "UAN saved. It prints on the payslip.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=information")


@login_required
def save_summary(request, code):
    employee = get_object_or_404(Employee, employee_code=code)
    me = current_employee(request.user)
    if not has_perm(request.user, "people.manage") and not (me and me.pk == employee.pk):
        raise PermissionDenied("You can update only your own summary.")
    if request.method == "POST":
        personal, _ = EmployeePersonal.objects.get_or_create(employee=employee)
        personal.summary = (request.POST.get("summary") or "").strip()
        personal.skills = (request.POST.get("skills") or "").strip()[:400]
        personal.blood_group = (request.POST.get("blood_group") or "").strip()[:8]
        personal.marital_status = request.POST.get("marital_status") or ""
        personal.nationality = (request.POST.get("nationality") or "Indian").strip()[:60]
        personal.marriage_date = request.POST.get("marriage_date") or None
        personal.physically_handicapped = request.POST.get("physically_handicapped") == "yes"
        employee.personal_email = (request.POST.get("personal_email") or "").strip()
        employee.save(update_fields=["personal_email", "updated_at"])
        personal.save()
        messages.success(request, "About saved.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=about")


@login_required
def save_education(request, code):
    from apps.people.models import EmployeeEducation

    employee = get_object_or_404(Employee, employee_code=code)
    me = current_employee(request.user)
    if not has_perm(request.user, "people.manage") and not (me and me.pk == employee.pk):
        raise PermissionDenied("You can update only your own education.")
    if request.method == "POST":
        degree = (request.POST.get("degree") or "").strip()
        if not degree:
            messages.error(request, "Degree is required.")
        else:
            EmployeeEducation.objects.create(
                employee=employee,
                degree=degree[:160],
                branch=(request.POST.get("branch") or "")[:120],
                university=(request.POST.get("university") or "")[:160],
                score=(request.POST.get("score") or "")[:20],
                started_on=request.POST.get("started_on") or None,
                completed_on=request.POST.get("completed_on") or None,
            )
            messages.success(request, "Education added.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=about")


@login_required
def acknowledge_asset(request, code, pk):
    employee = get_object_or_404(Employee, employee_code=code)
    me = current_employee(request.user)
    if not has_perm(request.user, "people.manage") and not (me and me.pk == employee.pk):
        raise PermissionDenied("You cannot acknowledge this asset.")
    assignment = get_object_or_404(AssetAssignment, pk=pk, employee=employee, returned_on__isnull=True)
    if request.method == "POST" and assignment.acknowledged_on is None:
        assignment.acknowledged_on = timezone.localdate()
        assignment.save(update_fields=["acknowledged_on", "updated_at"])
        messages.success(request, f"{assignment.asset.name} acknowledged.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=assets&asset=assigned")


@login_required
def add_damage_charge(request, code):
    require(request, "people.manage")
    from decimal import Decimal, InvalidOperation

    from apps.assets.models import AssetDamageCharge

    employee = get_object_or_404(Employee, employee_code=code)
    if request.method == "POST":
        assignment = get_object_or_404(AssetAssignment, pk=request.POST.get("assignment"), employee=employee)
        try:
            amount = Decimal(request.POST.get("amount") or "0")
        except InvalidOperation:
            amount = Decimal("0")
        note = (request.POST.get("note") or "").strip()
        if amount <= 0 or not note:
            messages.error(request, "Enter an amount and what was damaged.")
        else:
            AssetDamageCharge.objects.create(
                employee=employee,
                asset=assignment.asset,
                amount=amount,
                note=note[:200],
                charged_on=timezone.localdate(),
            )
            messages.success(request, "Damage charge recorded.")
    return redirect(f"{reverse('people:employee', args=[code])}?tab=assets&asset=charges")
