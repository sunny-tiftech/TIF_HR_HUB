from datetime import timedelta
from decimal import Decimal

from django.db import transaction
from django.utils import timezone

from apps.attendance.models import AttendanceDay
from apps.leave.models import LeaveBalance, LeaveEncashment, LeaveRequest, LeaveType


def ensure_statutory_types():
    specs = (
        ("maternity", "Maternity leave", Decimal("182"), "26 weeks for eligible women."),
        ("paternity", "Paternity leave", Decimal("15"), "For eligible men."),
        ("comp_off", "Comp off", Decimal("0"), "Days granted after working a weekly off or holiday."),
    )
    for code, name, quota, summary in specs:
        LeaveType.objects.get_or_create(
            code=code,
            defaults={"name": name, "annual_quota": quota, "is_paid": True, "policy_summary": summary},
        )


def span_days(start, end, session):
    if session != LeaveRequest.Session.FULL:
        return Decimal("0.50")
    return Decimal((end - start).days + 1)


@transaction.atomic
def apply_leave(*, employee, leave_type, start, end, session, reason):
    if end < start:
        raise ValueError("The end date has to be on or after the start date.")
    if session != LeaveRequest.Session.FULL and start != end:
        raise ValueError("A half-day request has to be a single date.")
    days = span_days(start, end, session)
    overlap = LeaveRequest.objects.filter(
        employee=employee,
        status__in=[LeaveRequest.Status.PENDING, LeaveRequest.Status.APPROVED],
        start_date__lte=end,
        end_date__gte=start,
    ).exists()
    if overlap:
        raise ValueError("Those dates already have a leave request.")
    if leave_type.is_paid:
        try:
            balance = LeaveBalance.objects.select_for_update().get(
                employee=employee, leave_type=leave_type, year=start.year
            )
        except LeaveBalance.DoesNotExist:
            balance = LeaveBalance.objects.create(
                employee=employee, leave_type=leave_type, year=start.year, opening=leave_type.annual_quota
            )
        if balance.available < days:
            raise ValueError(f"Only {balance.available} {leave_type.name} days are available.")
        balance.pending += days
        balance.save(update_fields=["pending", "updated_at"])
    return LeaveRequest.objects.create(
        employee=employee,
        leave_type=leave_type,
        start_date=start,
        end_date=end,
        days=days,
        session=session,
        reason=reason,
        approver=employee.manager,
    )


@transaction.atomic
def decide_leave(leave, *, action, note):
    if leave.status != LeaveRequest.Status.PENDING:
        raise ValueError("This request is no longer pending.")
    balance = None
    if leave.leave_type.is_paid:
        balance = LeaveBalance.objects.select_for_update().get(
            employee=leave.employee, leave_type=leave.leave_type, year=leave.start_date.year
        )
        balance.pending -= leave.days
    if action == "approve":
        leave.status = LeaveRequest.Status.APPROVED
        if balance is not None:
            balance.used += leave.days
        _paint_attendance(leave)
    elif action == "reject":
        leave.status = LeaveRequest.Status.REJECTED
    else:
        raise ValueError("Unknown action.")
    leave.decision_note = note
    leave.decided_at = timezone.now()
    leave.save(update_fields=["status", "decision_note", "decided_at", "updated_at"])
    if balance is not None:
        balance.save(update_fields=["pending", "used", "updated_at"])
    return leave


@transaction.atomic
def decide_encashment(item, *, action, note, approver):
    if item.status != LeaveEncashment.Status.PENDING:
        raise ValueError("This request is no longer pending.")
    balance = None
    if item.leave_type.is_paid:
        balance = LeaveBalance.objects.select_for_update().get(
            employee=item.employee, leave_type=item.leave_type, year=timezone.localdate().year
        )
    if action == "approve":
        if balance is not None and balance.available < item.days:
            raise ValueError(f"Only {balance.available} {item.leave_type.name} days are available to encash.")
        item.status = LeaveEncashment.Status.APPROVED
        if balance is not None:
            balance.used += item.days
    elif action == "reject":
        item.status = LeaveEncashment.Status.REJECTED
    else:
        raise ValueError("Unknown action.")
    item.decision_note = note
    item.approver = approver
    item.decided_at = timezone.now()
    item.save(update_fields=["status", "decision_note", "approver", "decided_at", "updated_at"])
    if balance is not None and action == "approve":
        balance.save(update_fields=["used", "updated_at"])
    return item


def _paint_attendance(leave):
    day = leave.start_date
    while day <= leave.end_date:
        record, _ = AttendanceDay.objects.get_or_create(
            employee=leave.employee,
            work_date=day,
            defaults={"status": AttendanceDay.Status.LEAVE, "note": leave.leave_type.name},
        )
        if record.status not in (AttendanceDay.Status.HOLIDAY, AttendanceDay.Status.WEEK_OFF):
            record.status = AttendanceDay.Status.LEAVE
            record.note = leave.leave_type.name
            record.save(update_fields=["status", "note", "updated_at"])
        day += timedelta(days=1)
