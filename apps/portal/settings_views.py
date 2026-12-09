from decimal import Decimal

from django.contrib import messages
from django.contrib.auth import update_session_auth_hash
from django.contrib.auth.decorators import login_required
from django.db import IntegrityError, transaction
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.accounts.models import Permission, Role, User, UserRole
from apps.core.tenancy import bypass_tenant
from apps.core.access import require
from apps.core.present import plain, qtabs, render_module, status
from apps.leave.models import LeaveBalance, LeaveType
from apps.organization.models import CaptureSetting, Company
from apps.payroll.models import PayGroup, StatutoryConfig
from apps.people.models import Employee


@login_required
def organization(request):
    require(request, "settings.manage")
    company = Company.objects.first()
    if request.method == "POST" and company:
        for field in ("name", "legal_name", "cin", "pan", "tan", "gstin", "email", "phone", "address_line1", "city", "state", "postal_code"):
            setattr(company, field, request.POST.get(field, getattr(company, field)))
        company.save()
        messages.success(request, "Organization profile saved.")
        return redirect("settings:organization")
    return render(request, "portal/settings_org.html", {"page_title": "Organization", "company": company, "crumbs": ["Settings", "Organization"]})


@login_required
def roles(request):
    require(request, "settings.manage")
    matrix = []
    permissions = list(Permission.objects.all())
    for role in Role.objects.prefetch_related("role_permissions__permission"):
        owned = {rp.permission_id for rp in role.role_permissions.all()}
        matrix.append({"role": role, "owned": owned})
    return render(request, "portal/settings_roles.html", {"page_title": "Roles & permissions", "matrix": matrix, "permissions": permissions, "crumbs": ["Settings", "Roles"]})


def _user_rows():
    rows = []
    users = User.objects.prefetch_related("user_roles__role").order_by("email")
    for user in users:
        roles = [link.role for link in user.user_roles.all()]
        employee = getattr(user, "employee", None)
        rows.append({
            "user": user,
            "name": user.get_full_name() or "—",
            "role": ", ".join(role.name for role in roles) or "—",
            "role_id": roles[0].pk if roles else "",
            "employee": employee.employee_code if employee else "",
            "active": user.is_active,
        })
    return rows


@login_required
def users(request):
    require(request, "settings.manage")
    from apps.people.services import close_finished_exits

    close_finished_exits()
    company = request.user.company
    roles = list(Role.objects.order_by("name"))
    editing = None
    if request.GET.get("edit"):
        editing = User.objects.filter(pk=request.GET.get("edit")).first()
    if request.method == "POST":
        user_id = (request.POST.get("id") or "").strip()
        editing = User.objects.filter(pk=user_id).first() if user_id else None
        first = (request.POST.get("first_name") or "").strip()
        last = (request.POST.get("last_name") or "").strip()
        email = (request.POST.get("email") or "").strip().lower()
        password = request.POST.get("password") or ""
        role = Role.objects.filter(pk=request.POST.get("role")).first()
        active = request.POST.get("is_active") == "yes"
        problems = []
        if not first or not last:
            problems.append("First name and last name are required.")
        if not email:
            problems.append("Email is required.")
        if editing is None and len(password) < 8:
            problems.append("The password needs at least 8 characters.")
        if editing is not None and password and len(password) < 8:
            problems.append("A new password needs at least 8 characters.")
        if role is None:
            problems.append("Choose a role.")
        if company is None:
            problems.append("This login is not attached to an organization.")
        if editing is not None and editing.pk == request.user.pk and not active:
            problems.append("You can't deactivate the login you are using.")
        if editing is not None and editing.pk == request.user.pk and role is not None:
            own = UserRole.objects.filter(user=editing).values_list("role_id", flat=True)
            if role.pk not in own:
                problems.append("You can't change your own role.")
        if email:
            with bypass_tenant():
                if User.objects.filter(email__iexact=email).exclude(pk=getattr(editing, "pk", None)).exists():
                    problems.append("That email already has a login.")
                elif Employee.objects.filter(work_email__iexact=email).exclude(user=editing).exists():
                    problems.append("That email already belongs to someone in the directory.")
        posted = {
            "first_name": first,
            "last_name": last,
            "email": email,
            "role": request.POST.get("role") or "",
            "is_active": "yes" if active else "no",
        }
        if problems:
            for problem in problems:
                messages.error(request, problem)
        else:
            with transaction.atomic():
                if editing is None:
                    editing = User.objects.create_user(email, password=password, first_name=first, last_name=last)
                    editing.company = company
                    editing.is_active = active
                    editing.save(update_fields=["company", "is_active"])
                    UserRole.objects.create(user=editing, role=role)
                    messages.success(request, f"{email} can sign in with the {role.name} role.")
                else:
                    editing.first_name = first
                    editing.last_name = last
                    editing.email = email
                    editing.username = email
                    editing.is_active = active
                    if password:
                        editing.set_password(password)
                    editing.save()
                    employee = getattr(editing, "employee", None)
                    if employee is not None:
                        employee.first_name = first
                        employee.last_name = last
                        employee.work_email = email
                        employee.save(update_fields=["first_name", "last_name", "work_email", "updated_at"])
                    UserRole.objects.filter(user=editing).exclude(role=role).delete()
                    UserRole.objects.get_or_create(user=editing, role=role)
                    if password and editing.pk == request.user.pk:
                        update_session_auth_hash(request, editing)
                    messages.success(request, f"{email} now has the {role.name} role.")
            return redirect("settings:users")
    else:
        posted = None
    current_role = ""
    if posted is not None:
        current_role = int(posted["role"]) if str(posted["role"]).isdigit() else ""
    elif editing is not None:
        link = editing.user_roles.select_related("role").order_by("role__name").first()
        current_role = link.role_id if link else ""
    return render(request, "portal/settings_users.html", {
        "page_title": "Users",
        "crumbs": ["Settings", "Users"],
        "intro": "Add a login or change the role, name, and password. The role decides which menus that person can open.",
        "rows": _user_rows(),
        "roles": roles,
        "editing": editing,
        "posted": posted,
        "current_role": current_role,
    })


def _yes(value):
    return value in ("1", "yes", "on", "true")


def _credit_type(leave_type, year):
    from apps.leave.services import is_eligible

    opening = 0 if leave_type.code == "comp_off" else leave_type.annual_quota
    for employee in Employee.objects.exclude(employment_status=Employee.Status.EXITED):
        if not is_eligible(employee, leave_type):
            continue
        LeaveBalance.objects.get_or_create(
            employee=employee,
            leave_type=leave_type,
            year=year,
            defaults={"opening": opening, "accrued": 0},
        )


@login_required
def leave(request):
    require(request, "settings.manage")
    tabs, current = qtabs(request, "settings:leave", [("types", "Leave types"), ("counts", "Leave counts"), ("policy", "Policies")], "types")
    from apps.leave.services import sync_statutory_leave

    sync_statutory_leave()
    year = timezone.localdate().year
    types = list(LeaveType.objects.all())
    editing = None
    if request.GET.get("edit"):
        editing = LeaveType.objects.filter(pk=request.GET.get("edit")).first()
    if request.method == "POST":
        op = request.POST.get("op")
        if op == "type":
            name = (request.POST.get("name") or "").strip()
            code = (request.POST.get("code") or "").strip().lower().replace(" ", "-")
            quota = Decimal(request.POST.get("annual_quota") or "0")
            item = LeaveType.objects.filter(pk=request.POST.get("id")).first() if request.POST.get("id") else None
            if not name or not code:
                messages.error(request, "Name and code are required.")
            else:
                try:
                    if item is None:
                        item = LeaveType.objects.create(
                            name=name,
                            code=code,
                            annual_quota=quota,
                            is_paid=_yes(request.POST.get("is_paid")),
                            allow_half_day=_yes(request.POST.get("allow_half_day")),
                            requires_approval=_yes(request.POST.get("requires_approval")),
                            color=(request.POST.get("color") or "#c4552a").strip(),
                        )
                        _credit_type(item, year)
                        messages.success(request, f"{name} added and credited for {year}.")
                    else:
                        item.name = name
                        item.code = code
                        item.annual_quota = quota
                        item.is_paid = _yes(request.POST.get("is_paid"))
                        item.allow_half_day = _yes(request.POST.get("allow_half_day"))
                        item.requires_approval = _yes(request.POST.get("requires_approval"))
                        item.color = (request.POST.get("color") or item.color).strip()
                        item.save()
                        if _yes(request.POST.get("apply_counts")):
                            LeaveBalance.objects.filter(leave_type=item, year=year).update(opening=quota)
                        messages.success(request, f"{name} updated.")
                except IntegrityError:
                    messages.error(request, "A leave type with that name or code already exists.")
                else:
                    return redirect("settings:leave")
        elif op == "count":
            employee = get_object_or_404(Employee, pk=request.POST.get("employee"))
            leave_type = get_object_or_404(LeaveType, pk=request.POST.get("leave_type"))
            chosen_year = int(request.POST.get("year") or year)
            balance, _ = LeaveBalance.objects.get_or_create(employee=employee, leave_type=leave_type, year=chosen_year, defaults={"opening": 0})
            balance.opening = Decimal(request.POST.get("opening") or "0")
            balance.accrued = Decimal(request.POST.get("accrued") or "0")
            balance.save(update_fields=["opening", "accrued", "updated_at"])
            messages.success(request, f"{employee.full_name} now has {balance.available} {leave_type.name} days available in {chosen_year}.")
            return redirect(f"{reverse('settings:leave')}?tab=counts")
        elif op == "policy":
            item = get_object_or_404(LeaveType, pk=request.POST.get("leave_type"))
            item.policy_summary = (request.POST.get("policy_summary") or "").strip()
            if request.POST.get("annual_quota") not in (None, ""):
                item.annual_quota = Decimal(request.POST.get("annual_quota"))
            item.save(update_fields=["policy_summary", "annual_quota", "updated_at"])
            messages.success(request, f"Policy saved for {item.name}.")
            return redirect(f"{reverse('settings:leave')}?tab=policy&type={item.code}")
    chosen = LeaveType.objects.filter(code=request.GET.get("type")).first() or (types[0] if types else None)
    balances = LeaveBalance.objects.filter(year=year).select_related("employee", "leave_type").order_by("employee__first_name", "leave_type__name")
    return render(request, "portal/settings_leave.html", {
        "page_title": "Leave settings",
        "crumbs": ["Settings", "Leave"],
        "tabs": tabs,
        "current": current,
        "types": types,
        "editing": editing,
        "year": year,
        "balances": balances,
        "employees": Employee.objects.exclude(employment_status=Employee.Status.EXITED).order_by("first_name", "last_name"),
        "chosen": chosen,
        "intro": "Define leave types, the yearly count each person receives, and the policy employees read on Me → Leave.",
    })


@login_required
def attendance(request):
    require(request, "settings.manage")
    setting = CaptureSetting.objects.first()
    if request.method == "POST" and setting:
        setting.web_clock_enabled = bool(request.POST.get("web_clock_enabled"))
        setting.remote_clock_enabled = bool(request.POST.get("remote_clock_enabled"))
        setting.require_remote_note = bool(request.POST.get("require_remote_note"))
        setting.allow_partial_day = bool(request.POST.get("allow_partial_day"))
        setting.save()
        messages.success(request, "Attendance capture updated.")
        return redirect("settings:attendance")
    return render(request, "portal/settings_attendance.html", {"page_title": "Attendance settings", "setting": setting, "crumbs": ["Settings", "Attendance"]})


@login_required
def payroll(request):
    require(request, "settings.manage")
    config = StatutoryConfig.objects.first()
    if request.method == "POST" and config:
        config.pf_employee_percent = request.POST.get("pf_employee_percent") or config.pf_employee_percent
        config.pf_wage_ceiling = request.POST.get("pf_wage_ceiling") or config.pf_wage_ceiling
        config.standard_deduction = request.POST.get("standard_deduction") or config.standard_deduction
        config.fiscal_year = request.POST.get("fiscal_year") or config.fiscal_year
        config.save()
        messages.success(request, "Statutory settings saved.")
        return redirect("settings:payroll")
    return render(request, "portal/settings_payroll.html", {"page_title": "Payroll settings", "config": config, "groups": PayGroup.objects.all(), "crumbs": ["Settings", "Payroll"]})


def _calendar_for_year(year, company):
    from apps.organization.models import HolidayCalendar

    calendar = HolidayCalendar.objects.filter(year=year).order_by("name").first()
    if calendar is None:
        calendar = HolidayCalendar.objects.create(name=f"Holidays {year}", year=year, company=company)
    return calendar


@login_required
def festivals(request):
    require(request, "settings.manage")
    from datetime import datetime

    from apps.organization.models import Holiday

    today = timezone.localdate()
    try:
        year = int(request.GET.get("year") or today.year)
    except (TypeError, ValueError):
        year = today.year
    if request.method == "POST":
        name = (request.POST.get("name") or "").strip()
        raw = request.POST.get("holiday_date") or ""
        try:
            holiday_date = datetime.strptime(raw, "%Y-%m-%d").date()
        except ValueError:
            holiday_date = None
        if not name or holiday_date is None:
            messages.error(request, "A holiday needs a name and a date.")
            return redirect(f"{reverse('settings:festivals')}?year={year}")
        calendar = _calendar_for_year(holiday_date.year, request.user.company)
        holiday, _ = Holiday.objects.update_or_create(
            calendar=calendar,
            name=name[:120],
            defaults={"holiday_date": holiday_date, "is_optional": bool(request.POST.get("is_optional"))},
        )
        Holiday.objects.filter(name=holiday.name, holiday_date=holiday_date).exclude(pk=holiday.pk).delete()
        from apps.core.notices import send_notice

        when = holiday.holiday_date.strftime("%d %b %Y")
        send_notice(
            "holiday",
            name=holiday.name,
            date=when,
            lines=[("Date", when), ("Holiday", holiday.name), ("Optional", "Yes" if holiday.is_optional else "No")],
        )
        messages.success(request, f"{holiday.name} saved for {holiday_date.year}.")
        return redirect(f"{reverse('settings:festivals')}?year={holiday_date.year}")
    holidays = Holiday.objects.filter(holiday_date__year=year).order_by("holiday_date")
    years = list(range(today.year - 1, today.year + 3))
    return render(request, "portal/settings_festivals.html", {
        "page_title": "Holidays list",
        "holidays": holidays,
        "year": year,
        "years": years,
        "crumbs": ["Settings", "Holidays list"],
    })


@login_required
def emails(request):
    require(request, "settings.manage")
    from apps.core.notices import ensure_templates
    from apps.organization.models import EmailLog, EmailTemplate

    ensure_templates()
    from apps.core.notices import DEFAULTS, LABELS, preview_letter

    if request.method == "POST":
        template = get_object_or_404(EmailTemplate, pk=request.POST.get("template"))
        template.subject = (request.POST.get("subject") or template.subject)[:160]
        template.body = request.POST.get("body") or template.body
        template.save(update_fields=["subject", "body", "updated_at"])
        messages.success(request, f"{LABELS.get(template.code, template.name)} saved.")
        return redirect(f"{reverse('settings:emails')}?template={template.code}")
    order = list(DEFAULTS)
    templates = sorted(EmailTemplate.objects.all(), key=lambda item: order.index(item.code) if item.code in order else 99)
    selected_code = request.GET.get("template") or (templates[0].code if templates else "")
    current = next((item for item in templates if item.code == selected_code), templates[0] if templates else None)
    choices = [{"code": item.code, "label": LABELS.get(item.code, item.name)} for item in templates]
    return render(request, "portal/settings_emails.html", {
        "page_title": "Email templates",
        "choices": choices,
        "selected": current.code if current else "",
        "letter": {"template": current, "preview": preview_letter(current)} if current else None,
        "logs": EmailLog.objects.all()[:12],
        "crumbs": ["Settings", "Email templates"],
    })


@login_required
def documents(request):
    require(request, "settings.manage")
    from django.utils.text import slugify

    from apps.people.models import DocumentType
    from apps.people.services import ensure_document_catalog

    ensure_document_catalog()
    editing = DocumentType.objects.filter(pk=request.GET.get("edit")).first()
    if request.method == "POST":
        if request.POST.get("op") == "delete":
            item = get_object_or_404(DocumentType, pk=request.POST.get("id"))
            if item.documents.exists():
                messages.error(request, f"{item.name} already has files, so it stays in the list.")
            else:
                messages.success(request, f"{item.name} removed.")
                item.delete()
            return redirect("settings:documents")
        name = (request.POST.get("name") or "").strip()
        folder = (request.POST.get("folder") or "").strip() or "Identity"
        code = (request.POST.get("code") or "").strip().lower().replace(" ", "-") or slugify(name)[:40]
        if not name or not code:
            messages.error(request, "A name is required.")
            return redirect("settings:documents")
        item = DocumentType.objects.filter(pk=request.POST.get("id")).first()
        try:
            if item is None:
                DocumentType.objects.create(
                    name=name[:80],
                    code=code[:40],
                    folder=folder[:80],
                    is_mandatory=_yes(request.POST.get("is_mandatory")),
                    requires_expiry=_yes(request.POST.get("requires_expiry")),
                )
                messages.success(request, f"{name} added. It shows under Me → Documents.")
            else:
                item.name = name[:80]
                item.code = code[:40]
                item.folder = folder[:80]
                item.is_mandatory = _yes(request.POST.get("is_mandatory"))
                item.requires_expiry = _yes(request.POST.get("requires_expiry"))
                item.save()
                messages.success(request, f"{name} updated.")
        except IntegrityError:
            messages.error(request, "A document type with that name or code already exists.")
        return redirect("settings:documents")
    folders = list(dict.fromkeys(DocumentType.objects.values_list("folder", flat=True)))
    return render(request, "portal/settings_documents.html", {
        "page_title": "Document types",
        "types": DocumentType.objects.all(),
        "folders": folders,
        "editing": editing,
        "crumbs": ["Settings", "Document types"],
    })
