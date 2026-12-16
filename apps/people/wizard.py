"""Four-step add-employee wizard: basic details, job, work, compensation."""

import calendar
import json
from datetime import datetime
from decimal import Decimal, InvalidOperation

from apps.expenses.models import ExpensePolicy
from apps.leave.models import LeaveType
from apps.organization.models import (
    BusinessUnit,
    Company,
    CostCenter,
    Department,
    Designation,
    HolidayCalendar,
    Location,
    OvertimePolicy,
    PenalizationPolicy,
    Shift,
    WeeklyOffPattern,
)
from apps.payroll.models import PayGroup
from apps.payroll.services import SALARY_BREAKDOWN
from apps.people.models import Employee
from apps.people.services import provision_employee


ONBOARDING_TASKS = ("Collect ID proof", "Issue laptop", "Introduce the team")
WEEKDAYS = ("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")


def _clock(value):
    hour = value.strftime("%I").lstrip("0") or "12"
    return f"{hour}:{value.strftime('%M')} {value.strftime('%p').lower()}"


def _shift_label(shift):
    span = f"{_clock(shift.start_time)} – {_clock(shift.end_time)}"
    if shift.break_minutes:
        return f"{shift.name} · {span} · {shift.break_minutes} min break"
    return f"{shift.name} · {span}"


def _off_label(pattern):
    days = [WEEKDAYS[day] for day in pattern.days.order_by("weekday").values_list("weekday", flat=True) if 0 <= day <= 6]
    if not days:
        return f"{pattern.name} off"
    if len(days) == 1:
        listed = days[0]
    elif len(days) == 2:
        listed = f"{days[0]} and {days[1]}"
    else:
        listed = ", ".join(days[:-1]) + " and " + days[-1]
    return f"{listed} off"


def _day_count(quota):
    if quota is None or quota == 0:
        return "No fixed quota"
    whole = quota == int(quota)
    amount = int(quota) if whole else quota
    return f"{amount} days a year"


def _options(queryset, label=lambda item: item.name):
    return [{"id": item.pk, "label": label(item)} for item in queryset]


def next_employee_code():
    highest = 0
    for code in Employee.objects.values_list("employee_code", flat=True):
        digits = "".join(ch for ch in code if ch.isdigit())
        if digits:
            highest = max(highest, int(digits))
    return f"TIF{highest + 1:03d}"


def wizard_context(posted=None):
    company = Company.objects.order_by("id").first()
    legal = company.legal_name if company and company.legal_name else (company.name if company else "TIF Technologies")
    people = Employee.objects.exclude(employment_status=Employee.Status.EXITED).order_by("first_name", "last_name")
    leave_rows = [
        {"name": item.name, "days": _day_count(item.annual_quota)}
        for item in LeaveType.objects.order_by("name")
    ]
    calendars = HolidayCalendar.objects.order_by("-year", "name")
    holiday_labels = []
    seen = set()
    for calendar_row in calendars:
        label = calendar_row.name
        if str(calendar_row.year) not in label:
            label = f"{label} · {calendar_row.year}"
        if label in seen:
            continue
        seen.add(label)
        holiday_labels.append(label)
    if not holiday_labels:
        holiday_labels = ["Holiday calendar"]
    policies = list(ExpensePolicy.objects.select_related("category"))
    expense_labels = [item.category.name for item in policies] or ["Expense policy"]
    return {
        "legal_name": legal,
        "suggested_code": next_employee_code(),
        "posted": posted or {},
        "titles": _options(Designation.objects.order_by("name")),
        "departments": _options(Department.objects.order_by("name")),
        "units": _options(BusinessUnit.objects.order_by("name")),
        "locations": _options(Location.objects.order_by("name"), lambda item: f"{item.name} · {item.city}"),
        "costs": _options(CostCenter.objects.order_by("code"), lambda item: f"{item.code} · {item.name}"),
        "managers": _options(people, lambda item: f"{item.full_name} · {item.designation.name}"),
        "shifts": _options(sorted(Shift.objects.all(), key=lambda item: (0 if "general" in item.name.lower() else 1, item.start_time)), _shift_label),
        "weekly_offs": _options(WeeklyOffPattern.objects.order_by("name"), _off_label),
        "penalties": _options(PenalizationPolicy.objects.order_by("name")),
        "overtimes": _options(OvertimePolicy.objects.order_by("name")),
        "pay_groups": _options(PayGroup.objects.order_by("name")),
        "leave_rows": leave_rows,
        "holiday_labels": holiday_labels,
        "expense_labels": expense_labels,
        "onboarding_tasks": ONBOARDING_TASKS,
        "salary_lines": json.dumps([{"name": name, "percent": float(percent)} for _code, name, percent in SALARY_BREAKDOWN]),
        "genders": Employee.Gender.choices,
    }


def _date(raw):
    raw = (raw or "").strip()
    if not raw:
        return None
    return datetime.strptime(raw, "%Y-%m-%d").date()


def _add_months(day, months):
    month_index = day.month - 1 + months
    year = day.year + month_index // 12
    month = month_index % 12 + 1
    last = calendar.monthrange(year, month)[1]
    return day.replace(year=year, month=month, day=min(day.day, last))


def _money(raw):
    raw = (raw or "").strip().replace(",", "")
    if not raw:
        return None
    return Decimal(raw)


def _pick(model, raw):
    if not raw:
        return None
    return model.objects.filter(pk=raw).first()


def create_from_wizard(post, request):
    errors = []
    first = (post.get("first_name") or "").strip()
    middle = (post.get("middle_name") or "").strip()
    last = (post.get("last_name") or "").strip()
    email = (post.get("work_email") or "").strip().lower()
    phone = (post.get("phone") or "").strip()
    code = (post.get("employee_code") or "").strip().upper()
    gender = post.get("gender") or ""
    if not first:
        errors.append("First name is required.")
    if not last:
        errors.append("Last name is required.")
    if gender not in dict(Employee.Gender.choices):
        errors.append("Choose a gender.")
    try:
        dob = _date(post.get("date_of_birth"))
    except ValueError:
        dob = None
        errors.append("Date of birth is not a valid date.")
    if dob is None and "Date of birth" not in " ".join(errors):
        errors.append("Date of birth is required.")
    if not email or "@" not in email:
        errors.append("Work email is required.")
    elif Employee.objects.filter(work_email__iexact=email).exists():
        errors.append("That work email is already in use.")
    if not phone:
        errors.append("Mobile number is required.")
    if not code:
        errors.append("Employee number is required.")
    elif Employee.objects.filter(employee_code__iexact=code).exists():
        errors.append("That employee number is already in use.")
    try:
        joined = _date(post.get("date_of_joining"))
    except ValueError:
        joined = None
        errors.append("Joining date is not a valid date.")
    if joined is None and not any("Joining" in item for item in errors):
        errors.append("Joining date is required.")
    designation = _pick(Designation, post.get("designation"))
    if designation is None:
        errors.append("Job title is required.")
    department = _pick(Department, post.get("department"))
    if department is None:
        errors.append("Department is required.")
    location = _pick(Location, post.get("location"))
    if location is None:
        errors.append("Location is required.")
    unit = _pick(BusinessUnit, post.get("business_unit")) or (department.business_unit if department else None)
    if unit is None:
        unit = BusinessUnit.objects.order_by("name").first()
    if unit is None:
        errors.append("Add a business unit before hiring.")
    cost = _pick(CostCenter, post.get("cost_center")) or CostCenter.objects.order_by("code").first()
    if cost is None:
        errors.append("Add a cost center before hiring.")
    manager = _pick(Employee, post.get("reporting_manager"))
    if manager is None:
        errors.append("Reporting manager is required.")
    time_type = post.get("time_type") or "full_time"
    worker = post.get("worker_type") or "permanent"
    if worker == "intern":
        employment_type = Employee.Kind.INTERN
    elif worker == "contract":
        employment_type = Employee.Kind.CONTRACT
    elif time_type == "part_time":
        employment_type = Employee.Kind.PART_TIME
    else:
        employment_type = Employee.Kind.FULL_TIME
    try:
        probation_months = int(post.get("probation_months") or 0)
    except ValueError:
        probation_months = 0
    try:
        notice_days = int(post.get("notice_days") or 60)
    except ValueError:
        notice_days = 60
    skip_salary = post.get("skip_salary") == "1"
    annual = None
    if not skip_salary:
        try:
            annual = _money(post.get("annual_ctc"))
        except (InvalidOperation, ValueError):
            errors.append("Annual salary must be a number.")
        if annual is None and not any("Annual salary" in item for item in errors):
            errors.append("Annual salary is required, or skip this step.")
        elif annual is not None and annual <= 0:
            errors.append("Annual salary must be greater than zero.")
    pay_group = _pick(PayGroup, post.get("pay_group"))
    bonuses = []
    names = post.getlist("bonus_name") if hasattr(post, "getlist") else []
    amounts = post.getlist("bonus_amount") if hasattr(post, "getlist") else []
    notes = post.getlist("bonus_note") if hasattr(post, "getlist") else []
    for index, name in enumerate(names):
        label = (name or "").strip()
        raw_amount = amounts[index] if index < len(amounts) else ""
        if not label and not (raw_amount or "").strip():
            continue
        try:
            amount = _money(raw_amount)
        except (InvalidOperation, ValueError):
            errors.append(f"Bonus amount for {label or 'a bonus'} must be a number.")
            continue
        if not label or amount is None:
            errors.append("Each bonus needs a name and an amount.")
            continue
        bonuses.append({"name": label, "amount": amount, "note": notes[index] if index < len(notes) else ""})
    perk_names = post.getlist("perk_name") if hasattr(post, "getlist") else []
    perk_amounts = post.getlist("perk_amount") if hasattr(post, "getlist") else []
    for index, name in enumerate(perk_names):
        label = (name or "").strip()
        raw_amount = perk_amounts[index] if index < len(perk_amounts) else ""
        if not label and not (raw_amount or "").strip():
            continue
        try:
            amount = _money(raw_amount)
        except (InvalidOperation, ValueError):
            errors.append(f"Perk amount for {label or 'a perk'} must be a number.")
            continue
        if not label or amount is None:
            errors.append("Each perk needs a name and an amount.")
            continue
        bonuses.append({"name": f"Perk · {label}", "amount": amount, "note": ""})
    if errors:
        return None, errors
    status = Employee.Status.PROBATION if probation_months else Employee.Status.ACTIVE
    probation_end = _add_months(joined, probation_months) if probation_months else None
    employee = provision_employee(
        {
            "employee_code": code,
            "first_name": first,
            "middle_name": middle,
            "last_name": last,
            "work_email": email,
            "phone": f"+91 {phone}" if phone and not phone.startswith("+") else phone,
            "gender": gender,
            "date_of_birth": dob,
            "date_of_joining": joined,
            "probation_end": probation_end,
            "employment_status": status,
            "employment_type": employment_type,
            "department": department,
            "designation": designation,
            "secondary_designation": _pick(Designation, post.get("secondary_designation")),
            "location": location,
            "business_unit": unit,
            "cost_center": cost,
            "manager": manager,
            "notice_days": notice_days,
            "penalization_policy": _pick(PenalizationPolicy, post.get("penalization_policy")),
            "annual_ctc": annual,
            "pay_group": pay_group,
            "shift": _pick(Shift, post.get("shift")) if post.get("track_attendance") == "on" else None,
            "weekly_off": _pick(WeeklyOffPattern, post.get("weekly_off")) if post.get("track_attendance") == "on" else None,
            "enable_onboarding": post.get("enable_onboarding") == "on",
            "nationality": (post.get("nationality") or "Indian").strip() or "Indian",
            "bonuses": bonuses,
        },
        password="Welcome@123",
        request=request,
    )
    return employee, []
