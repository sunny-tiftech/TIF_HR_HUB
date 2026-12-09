from django.utils import timezone

from apps.assets.models import AssetRequest
from apps.attendance.models import OvertimeRequest, PartialDayRequest, RegularizationRequest, RemoteWorkRequest
from apps.core.access import has_perm
from apps.core.money import dmy, inr
from apps.expenses.models import ExpenseClaim
from apps.helpdesk.models import Ticket
from apps.leave.models import LeaveRequest
from apps.people.models import Resignation
from apps.psa.models import Timesheet


def _scoped(user, employee, queryset, view_all_perm, approver="approver"):
    if has_perm(user, view_all_perm):
        return queryset
    if employee is None:
        return queryset.none()
    return queryset.filter(**{approver: employee})


def buckets(user, employee):
    leave = _scoped(
        user,
        employee,
        LeaveRequest.objects.filter(status=LeaveRequest.Status.PENDING).select_related("employee", "leave_type"),
        "leave.manage",
    )
    regularize = _scoped(
        user,
        employee,
        RegularizationRequest.objects.filter(status="pending").select_related("employee"),
        "attendance.manage",
    )
    remote = _scoped(
        user,
        employee,
        RemoteWorkRequest.objects.filter(status="pending").select_related("employee"),
        "attendance.manage",
    )
    partial = _scoped(
        user,
        employee,
        PartialDayRequest.objects.filter(status="pending").select_related("employee"),
        "attendance.manage",
    )
    overtime = _scoped(
        user,
        employee,
        OvertimeRequest.objects.filter(status="pending").select_related("employee"),
        "attendance.manage",
    )
    if has_perm(user, "expenses.view") or has_perm(user, "people.manage"):
        expenses = ExpenseClaim.objects.filter(status=ExpenseClaim.Status.PENDING).select_related("employee")
    elif employee is not None:
        expenses = ExpenseClaim.objects.filter(status=ExpenseClaim.Status.PENDING, approver=employee).select_related("employee")
    else:
        expenses = ExpenseClaim.objects.none()
    if has_perm(user, "people.manage"):
        timesheets = Timesheet.objects.filter(status=Timesheet.Status.PENDING).select_related("employee")
    elif employee is not None and has_perm(user, "psa.approve"):
        timesheets = Timesheet.objects.filter(status=Timesheet.Status.PENDING, approver=employee).select_related("employee")
    else:
        timesheets = Timesheet.objects.none()
    exits = _scoped(
        user,
        employee,
        Resignation.objects.filter(status=Resignation.Status.PENDING).select_related("employee"),
        "people.manage",
    )
    if has_perm(user, "assets.manage"):
        assets = AssetRequest.objects.filter(status=AssetRequest.Status.PENDING).select_related("employee", "category")
    else:
        assets = AssetRequest.objects.none()
    if has_perm(user, "helpdesk.manage"):
        tickets = Ticket.objects.filter(status__in=["open", "in_progress"]).select_related("requester", "category")
    elif employee is not None:
        tickets = Ticket.objects.filter(assignee=employee, status__in=["open", "in_progress"]).select_related("requester", "category")
    else:
        tickets = Ticket.objects.none()
    return {
        "leave": leave,
        "regularize": regularize,
        "remote": remote,
        "partial": partial,
        "overtime": overtime,
        "expenses": expenses,
        "timesheets": timesheets,
        "exits": exits,
        "assets": assets,
        "tickets": tickets,
    }


def pending_count(user, employee):
    data = buckets(user, employee)
    return sum(qs.count() for qs in data.values())


def inbox_cards(user, employee, tab):
    data = buckets(user, employee)
    cards = []
    if tab in ("all", "leave"):
        for item in data["leave"]:
            cards.append(_card(
                "Leave",
                f"{item.employee.full_name} · {item.leave_type.name}",
                f"{dmy(item.start_date)} – {dmy(item.end_date)} · {item.days} days",
                item.reason,
                "leave:decide",
                item.pk,
                overdue=item.start_date < timezone.localdate(),
            ))
    if tab in ("all", "attendance"):
        for item in data["regularize"]:
            cards.append(_card(
                "Regularization",
                f"{item.employee.full_name}",
                f"{dmy(item.work_date)} · {item.requested_in:%H:%M}–{item.requested_out:%H:%M}",
                item.reason,
                "attendance:decide_regularization",
                item.pk,
            ))
        for item in data["remote"]:
            cards.append(_card(
                item.get_kind_display(),
                item.employee.full_name,
                f"{dmy(item.start_date)} – {dmy(item.end_date)}",
                item.reason,
                "attendance:decide_remote",
                item.pk,
            ))
        for item in data["partial"]:
            cards.append(_card(
                "Partial day",
                item.employee.full_name,
                f"{dmy(item.work_date)} · {item.from_time:%H:%M}–{item.to_time:%H:%M}",
                item.reason,
                "attendance:decide_partial",
                item.pk,
            ))
        for item in data["overtime"]:
            cards.append(_card(
                "Overtime",
                item.employee.full_name,
                f"{dmy(item.work_date)} · {item.minutes} min",
                item.reason,
                "attendance:decide_overtime",
                item.pk,
            ))
    if tab in ("all", "expenses"):
        for item in data["expenses"]:
            cards.append(_card(
                "Expense",
                f"{item.employee.full_name} · {item.title}",
                f"{dmy(item.submitted_on)} · {inr(item.total_amount)}",
                "",
                "expenses:decide",
                item.pk,
            ))
    if tab in ("all", "timesheets"):
        for item in data["timesheets"]:
            cards.append(_card(
                "Timesheet",
                item.employee.full_name,
                f"Week of {dmy(item.week_start)} · {item.total_hours} h",
                "",
                "psa:decide",
                item.pk,
            ))
    if tab in ("all", "exits"):
        for item in data["exits"]:
            cards.append(_card(
                "Exit",
                item.employee.full_name,
                f"Last day requested {dmy(item.requested_last_day)}",
                item.reason,
                "people:decide_exit",
                item.pk,
            ))
    if tab in ("all", "assets"):
        for item in data["assets"]:
            cards.append(_card(
                "Asset",
                f"{item.employee.full_name} · {item.category.name}",
                "Assignment request",
                item.reason,
                "assets:decide",
                item.pk,
            ))
    if tab in ("all", "helpdesk"):
        for item in data["tickets"]:
            from django.urls import reverse

            due = item.created_at + timezone.timedelta(hours=item.category.sla_hours)
            cards.append({
                "kind": "Helpdesk",
                "title": f"{item.number} · {item.subject}",
                "meta": f"{item.requester.full_name} · {item.category.name}",
                "detail": item.description,
                "href": reverse("helpdesk:ticket", args=[item.number]),
                "overdue": timezone.now() > due and item.status not in ("resolved", "closed"),
            })
    if tab == "all" and has_perm(user, "people.manage"):
        from django.urls import reverse

        from apps.people.models import OnboardingTask

        today = timezone.localdate()
        from apps.people.services import ESCALATE_AFTER_DAYS, chase_overdue_onboarding

        chase_overdue_onboarding(today)
        for task in OnboardingTask.objects.filter(is_done=False, due_on__lt=today).select_related("employee")[:20]:
            late = (today - task.due_on).days
            detail = f"Due {dmy(task.due_on)} · {late} days late"
            if late >= ESCALATE_AFTER_DAYS:
                detail += " · Escalated"
            cards.append({
                "kind": "Onboarding",
                "title": task.title,
                "meta": task.employee.full_name,
                "detail": detail,
                "href": reverse("people:employee", args=[task.employee.employee_code]),
                "overdue": True,
            })
    return cards


def _card(kind, title, meta, detail, url_name, pk, overdue=False):
    from django.urls import reverse

    return {
        "kind": kind,
        "title": title,
        "meta": meta,
        "detail": detail,
        "post": reverse(url_name, args=[pk]),
        "overdue": overdue,
    }
