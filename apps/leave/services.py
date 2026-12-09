from datetime import timedelta
from decimal import Decimal

from django.db import transaction
from django.utils import timezone

from apps.attendance.models import AttendanceDay
from apps.leave.models import LeaveBalance, LeaveEncashment, LeaveRequest, LeaveType


DEMO_GENDER = {
    "TIF001": "female",
    "TIF002": "male",
    "TIF003": "male",
    "TIF004": "male",
    "TIF005": "female",
    "TIF006": "male",
    "TIF007": "female",
    "TIF008": "male",
    "TIF009": "female",
    "TIF010": "male",
    "TIF011": "female",
    "TIF012": "male",
    "TIF013": "female",
    "TIF014": "female",
    "TIF015": "male",
    "TIF016": "female",
    "TIF017": "male",
}


def is_eligible(employee, leave_type):
    rule = getattr(leave_type, "eligible_gender", "") or LeaveType.Eligibility.ALL
    if rule == LeaveType.Eligibility.ALL:
        return True
    return getattr(employee, "gender", "") == rule


def ensure_statutory_types():
    specs = (
        {
            "code": "maternity",
            "name": "Maternity Leave",
            "annual_quota": Decimal("182"),
            "is_paid": True,
            "color": "#9b4d96",
            "allow_half_day": False,
            "eligible_gender": LeaveType.Eligibility.FEMALE,
            "policy_summary": "Statutory maternity leave of 26 weeks (182 days) under the Maternity Benefit Act, for eligible women. It can be taken around childbirth for up to two surviving children. A woman with two or more surviving children is entitled to 12 weeks.",
        },
        {
            "code": "paternity",
            "name": "Paternity Leave",
            "annual_quota": Decimal("5"),
            "is_paid": True,
            "color": "#7dae2f",
            "allow_half_day": True,
            "eligible_gender": LeaveType.Eligibility.MALE,
            "policy_summary": "Male employees are granted 5 working days of paternity leave. It should be taken within three weeks of the birth, for up to two children.",
        },
        {
            "code": "comp_off",
            "name": "Comp-off",
            "annual_quota": Decimal("0"),
            "is_paid": True,
            "color": "#5b4bd6",
            "allow_half_day": True,
            "eligible_gender": LeaveType.Eligibility.ALL,
            "policy_summary": "Comp-off is not a yearly quota. HR grants days after you work a weekly off or holiday, and those days are added to this balance.",
        },
    )
    for spec in specs:
        code = spec["code"]
        item, created = LeaveType.objects.get_or_create(code=code, defaults=spec)
        if created:
            continue
        updates = []
        for field in ("name", "annual_quota", "is_paid", "color", "allow_half_day", "eligible_gender"):
            if field == "annual_quota" and code == "paternity":
                continue
            if getattr(item, field) != spec[field]:
                setattr(item, field, spec[field])
                updates.append(field)
        if not item.policy_summary:
            item.policy_summary = spec["policy_summary"]
            updates.append("policy_summary")
        if updates:
            item.save(update_fields=updates + ["updated_at"])


def sync_statutory_leave():
    """Create maternity, paternity, and comp-off, then credit only eligible people."""
    from apps.people.models import Employee

    ensure_statutory_types()
    undisclosed = Employee.objects.filter(gender=Employee.Gender.UNDISCLOSED, employee_code__in=DEMO_GENDER)
    for employee in undisclosed:
        employee.gender = DEMO_GENDER[employee.employee_code]
        employee.save(update_fields=["gender", "updated_at"])
    year = timezone.localdate().year
    employees = list(Employee.objects.exclude(employment_status=Employee.Status.EXITED))
    for leave_type in LeaveType.objects.filter(code__in=["maternity", "paternity", "comp_off"]):
        for employee in employees:
            balance = LeaveBalance.objects.filter(employee=employee, leave_type=leave_type, year=year).first()
            if not is_eligible(employee, leave_type):
                if balance and balance.used == 0 and balance.pending == 0 and balance.accrued == 0:
                    balance.delete()
                continue
            opening = Decimal("0") if leave_type.code == "comp_off" else leave_type.annual_quota
            if balance is None:
                LeaveBalance.objects.create(employee=employee, leave_type=leave_type, year=year, opening=opening)


def span_days(start, end, session):
    if session != LeaveRequest.Session.FULL:
        return Decimal("0.50")
    return Decimal((end - start).days + 1)


@transaction.atomic
def apply_leave(*, employee, leave_type, start, end, session, reason):
    if not is_eligible(employee, leave_type):
        raise ValueError(f"{leave_type.name} is not available for this employee. Eligibility: {leave_type.get_eligible_gender_display()}.")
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
