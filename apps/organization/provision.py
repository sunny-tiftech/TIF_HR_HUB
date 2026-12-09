from datetime import date, time

from django.contrib.auth import get_user_model
from django.db import transaction

from apps.accounts.models import Role, UserRole
from apps.core.notices import ensure_templates
from apps.core.tenancy import activate, activate_platform
from apps.expenses.models import ExpenseCategory
from apps.helpdesk.models import TicketCategory
from apps.leave.services import ensure_statutory_types
from apps.organization.models import (
    BusinessUnit,
    CaptureSetting,
    Company,
    CostCenter,
    Department,
    Designation,
    HolidayCalendar,
    Location,
    PenalizationPolicy,
    Shift,
    WeeklyOffDay,
    WeeklyOffPattern,
)
from apps.payroll.models import PayGroup, StatutoryConfig
from apps.people.models import Employee

User = get_user_model()


def _code(value):
    cleaned = "".join(ch for ch in (value or "").lower() if ch.isalnum() or ch == "-")
    return cleaned[:40]


@transaction.atomic
def provision_company(*, name, code, legal_name, admin_email, admin_first, admin_last, password):
    slug = _code(code)
    company = Company.objects.create(
        name=name.strip(),
        code=slug,
        legal_name=(legal_name or name).strip(),
        email=admin_email.strip(),
        country="India",
    )
    activate(company.id)
    try:
        unit = BusinessUnit.objects.create(company=company, name="General", code="GEN")
        department = Department.objects.create(company=company, name="General", code="GEN", business_unit=unit)
        designation = Designation.objects.create(company=company, name="Administrator")
        location = Location.objects.create(
            company=company, name="Head office", code="HQ", city="", state="", is_headquarters=True
        )
        cost = CostCenter.objects.create(company=company, name="General", code="GEN")
        shift = Shift.objects.create(
            company=company, name="General", code="GEN", start_time=time(9, 30), end_time=time(18, 30)
        )
        weekend = WeeklyOffPattern.objects.create(company=company, name="Saturday and Sunday")
        WeeklyOffDay.objects.create(pattern=weekend, weekday=5)
        WeeklyOffDay.objects.create(pattern=weekend, weekday=6)
        PenalizationPolicy.objects.create(company=company, name="Standard", is_default=True)
        CaptureSetting.objects.create(company=company)
        HolidayCalendar.objects.create(company=company, name="Head office", location=location, year=date.today().year)
        ensure_statutory_types()
        ensure_templates()
        PayGroup.objects.create(company=company, name="Monthly", is_default=True)
        StatutoryConfig.objects.create(company=company)
        ExpenseCategory.objects.create(company=company, name="General", code="general")
        TicketCategory.objects.create(company=company, name="General")
        user = User.objects.create_user(
            admin_email.strip(),
            password=password,
            first_name=admin_first.strip(),
            last_name=admin_last.strip(),
        )
        user.company = company
        user.is_superuser = True
        user.is_staff = True
        user.save(update_fields=["company", "is_superuser", "is_staff"])
        role = Role.objects.filter(code="global_admin").first()
        if role:
            UserRole.objects.get_or_create(user=user, role=role)
        Employee.objects.create(
            company=company,
            user=user,
            employee_code=f"{slug[:8].upper()}001",
            first_name=admin_first.strip(),
            last_name=admin_last.strip(),
            work_email=admin_email.strip(),
            date_of_joining=date.today(),
            department=department,
            designation=designation,
            location=location,
            business_unit=unit,
            cost_center=cost,
        )
        from apps.attendance.models import ShiftAssignment

        ShiftAssignment.objects.create(employee=user.employee, shift=shift, weekly_off=weekend, effective_from=date.today())
    finally:
        activate_platform()
    return company
