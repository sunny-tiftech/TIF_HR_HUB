from datetime import timedelta
from decimal import Decimal

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.db import IntegrityError
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.accounts.models import UserRole
from apps.core.access import can_act, current_employee, has_perm, require
from apps.core.http import safe_next
from apps.core.money import dmy
from apps.core.present import plain, render_module, status
from apps.people.models import Employee
from apps.psa.models import Client, Project, ProjectMember, Timesheet, TimesheetEntry


def _can_manage_projects(user):
    if user.is_superuser:
        return True
    roles = set(UserRole.objects.filter(user=user).values_list("role__code", flat=True))
    return bool(roles - {"employee"})


def _manage_or_deny(request):
    if not _can_manage_projects(request.user):
        raise PermissionDenied("Employees cannot add clients or projects.")


def _week_start(day=None):
    day = day or timezone.localdate()
    return day - timedelta(days=day.weekday())


@login_required
def clients(request):
    require(request, "psa.view")
    rows = [{"cells": [plain(c.name), plain(c.code), plain(c.contact_name or "—"), plain(c.contact_email or "—"), plain(c.projects.count())]} for c in Client.objects.all()]
    actions = [{"label": "Add client", "href": reverse("psa:client_new")}] if _can_manage_projects(request.user) else []
    return render_module(request, title="Clients", nav="projects", crumbs=["Projects", "Clients"], columns=["Client", "Code", "Contact", "Email", "Projects"], rows=rows, intro="Clients that projects and timesheets bill against.", actions=actions)


@login_required
def client_new(request):
    require(request, "psa.view")
    _manage_or_deny(request)
    if request.method == "POST":
        name = (request.POST.get("name") or "").strip()
        code = (request.POST.get("code") or "").strip().upper()
        if not name or not code:
            messages.error(request, "Name and code are required.")
        else:
            try:
                Client.objects.create(name=name, code=code, contact_name=(request.POST.get("contact_name") or "").strip(), contact_email=(request.POST.get("contact_email") or "").strip())
            except IntegrityError:
                messages.error(request, "A client with that name or code already exists.")
            else:
                messages.success(request, f"{name} added.")
                return redirect("psa:clients")
    return render(request, "ui/form.html", {
        "page_title": "Add client",
        "crumbs": ["Projects", "Clients", "New"],
        "submit_label": "Add client",
        "cancel_href": reverse("psa:clients"),
        "manual": True,
        "fields": [
            {"name": "name", "label": "Client name"},
            {"name": "code", "label": "Code"},
            {"name": "contact_name", "label": "Contact name"},
            {"name": "contact_email", "label": "Contact email", "type": "email"},
        ],
    })


@login_required
def projects(request):
    require(request, "psa.view")
    rows = [{"cells": [plain(p.name, reverse("psa:project", args=[p.pk])), plain(p.code), plain(p.client.name), plain(p.manager.full_name), plain(dmy(p.start_date)), status(p.status)]} for p in Project.objects.select_related("client", "manager")]
    actions = [{"label": "Add project", "href": reverse("psa:project_new")}] if _can_manage_projects(request.user) else []
    return render_module(request, title="Projects", nav="projects", crumbs=["Projects", "Projects"], columns=["Project", "Code", "Client", "Manager", "Start", "Status"], rows=rows, intro="Delivery work people log time against.", actions=actions)


@login_required
def project_new(request):
    require(request, "psa.view")
    _manage_or_deny(request)
    clients = Client.objects.all()
    managers = Employee.objects.exclude(employment_status=Employee.Status.EXITED).order_by("first_name", "last_name")
    if request.method == "POST":
        name = (request.POST.get("name") or "").strip()
        code = (request.POST.get("code") or "").strip().upper()
        if not name or not code or not request.POST.get("client") or not request.POST.get("manager") or not request.POST.get("start_date"):
            messages.error(request, "Name, code, client, manager, and start date are required.")
        else:
            try:
                project = Project.objects.create(
                    client_id=request.POST.get("client"),
                    name=name,
                    code=code,
                    manager_id=request.POST.get("manager"),
                    status=request.POST.get("status") or Project.Status.ACTIVE,
                    start_date=request.POST.get("start_date"),
                    end_date=request.POST.get("end_date") or None,
                )
            except IntegrityError:
                messages.error(request, "A project with that code already exists.")
            else:
                ProjectMember.objects.get_or_create(project=project, employee_id=project.manager_id, defaults={"role_name": "Manager"})
                messages.success(request, f"{name} added.")
                return redirect("psa:project", pk=project.pk)
    return render(request, "ui/form.html", {
        "page_title": "Add project",
        "crumbs": ["Projects", "Projects", "New"],
        "submit_label": "Add project",
        "cancel_href": reverse("psa:projects"),
        "manual": True,
        "fields": [
            {"name": "name", "label": "Project name"},
            {"name": "code", "label": "Code"},
            {"name": "client", "label": "Client", "options": [(c.pk, c.name) for c in clients]},
            {"name": "manager", "label": "Manager", "options": [(e.pk, e.full_name) for e in managers]},
            {"name": "status", "label": "Status", "options": list(Project.Status.choices)},
            {"name": "start_date", "label": "Start date", "type": "date"},
            {"name": "end_date", "label": "End date", "type": "date"},
        ],
    })


@login_required
def project_detail(request, pk):
    require(request, "psa.view")
    project = get_object_or_404(Project.objects.select_related("client", "manager"), pk=pk)
    return render(request, "psa/project.html", {"page_title": project.name, "project": project, "members": project.members.select_related("employee"), "crumbs": ["Projects", project.name]})


@login_required
def timesheets(request):
    require(request, "psa.view")
    employee = current_employee(request.user)
    week = _week_start()
    sheet = None
    if employee:
        sheet, _ = Timesheet.objects.get_or_create(employee=employee, week_start=week, defaults={"approver": employee.manager, "status": Timesheet.Status.DRAFT})
    if request.method == "POST" and sheet and sheet.status in (Timesheet.Status.DRAFT, Timesheet.Status.REJECTED):
        if request.POST.get("op") == "add":
            TimesheetEntry.objects.update_or_create(
                timesheet=sheet,
                project_id=request.POST.get("project"),
                work_date=request.POST.get("work_date"),
                defaults={"hours": Decimal(request.POST.get("hours") or "0"), "note": request.POST.get("note", "")},
            )
            messages.success(request, "Time entry saved.")
        elif request.POST.get("op") == "submit":
            sheet.status = Timesheet.Status.PENDING
            sheet.approver = employee.manager
            sheet.save(update_fields=["status", "approver", "updated_at"])
            messages.success(request, "Timesheet submitted.")
        return redirect("psa:timesheets")
    mine = Timesheet.objects.filter(employee=employee).prefetch_related("entries") if employee else []
    return render(request, "psa/timesheet.html", {
        "page_title": "Timesheets",
        "sheet": sheet,
        "history": mine,
        "projects": Project.objects.filter(status="active"),
        "crumbs": ["Projects", "Timesheets"],
    })


@login_required
def approvals(request):
    if not has_perm(request.user, "psa.approve") and not has_perm(request.user, "people.manage"):
        raise PermissionDenied("Timesheet approvals are for project managers.")
    me = current_employee(request.user)
    qs = Timesheet.objects.filter(status=Timesheet.Status.PENDING).select_related("employee")
    if not has_perm(request.user, "people.manage"):
        qs = qs.filter(approver=me)
    rows = [{"cells": [plain(t.employee.full_name), plain(dmy(t.week_start)), plain(t.total_hours), status(t.status)]} for t in qs]
    return render_module(request, title="Timesheet approvals", nav="projects", crumbs=["Projects", "Approvals"], columns=["Employee", "Week", "Hours", "Status"], rows=rows, intro="Submitted weeks waiting for approval.")


@login_required
def decide(request, pk):
    item = get_object_or_404(Timesheet, pk=pk)
    if not can_act(request, item, "people.manage"):
        raise PermissionDenied("You cannot decide this timesheet.")
    if request.method == "POST" and item.status == Timesheet.Status.PENDING:
        item.status = Timesheet.Status.APPROVED if request.POST.get("action") == "approve" else Timesheet.Status.REJECTED
        item.decision_note = request.POST.get("note", "")
        item.save()
        messages.success(request, "Timesheet updated.")
    return redirect(safe_next(request, reverse("psa:approvals")))
