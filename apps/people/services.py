from django.db import transaction

from apps.accounts.models import Role, User, UserRole
from apps.leave.models import LeaveBalance, LeaveType
from apps.payroll.models import PayGroup, SalaryStructure
from apps.payroll.services import assign_salary
from apps.people.models import Employee, EmployeePersonal, JobHistory, OnboardingTask


@transaction.atomic
def provision_employee(data, password):
    user = User.objects.create_user(data["work_email"], password=password, first_name=data["first_name"], last_name=data["last_name"])
    role = Role.objects.filter(code="employee").first()
    if role:
        UserRole.objects.create(user=user, role=role)
    employee = Employee.objects.create(
        user=user,
        employee_code=data["employee_code"].upper(),
        first_name=data["first_name"],
        last_name=data["last_name"],
        work_email=data["work_email"],
        phone=data.get("phone", ""),
        gender=data["gender"],
        date_of_joining=data["date_of_joining"],
        employment_status=data["employment_status"],
        employment_type=data["employment_type"],
        department=data["department"],
        designation=data["designation"],
        location=data["location"],
        business_unit=data["business_unit"],
        cost_center=data["cost_center"],
        manager=data.get("manager"),
    )
    EmployeePersonal.objects.create(employee=employee)
    JobHistory.objects.create(
        employee=employee,
        designation=employee.designation,
        department=employee.department,
        effective_from=employee.date_of_joining,
        note="Joined",
    )
    structure = SalaryStructure.objects.filter(is_active=True).first()
    pay_group = PayGroup.objects.filter(is_default=True).first() or PayGroup.objects.first()
    if structure and pay_group and data.get("annual_ctc"):
        assign_salary(employee, structure, pay_group, data["annual_ctc"], employee.date_of_joining)
    year = employee.date_of_joining.year
    for leave_type in LeaveType.objects.filter(is_paid=True):
        LeaveBalance.objects.get_or_create(
            employee=employee,
            leave_type=leave_type,
            year=year,
            defaults={"opening": leave_type.annual_quota, "accrued": 0, "used": 0, "pending": 0},
        )
    for title in ("Collect ID proof", "Issue laptop", "Introduce the team"):
        OnboardingTask.objects.create(employee=employee, title=title, due_on=employee.date_of_joining)
    return employee


def close_finished_exits():
    """Once the last working day has passed, the login and the directory stop counting the person."""
    from django.utils import timezone

    from apps.people.models import Resignation

    today = timezone.localdate()
    rows = Resignation.objects.filter(status__in=[Resignation.Status.APPROVED, Resignation.Status.COMPLETED]).select_related("employee__user")
    for item in rows:
        last = item.approved_last_day or item.requested_last_day
        if item.status != Resignation.Status.COMPLETED and (last is None or last > today):
            continue
        employee = item.employee
        if employee.employment_status != Employee.Status.EXITED or employee.date_of_exit != last:
            employee.employment_status = Employee.Status.EXITED
            employee.date_of_exit = last
            employee.save(update_fields=["employment_status", "date_of_exit", "updated_at"])
        if employee.user_id and employee.user.is_active:
            employee.user.is_active = False
            employee.user.save(update_fields=["is_active"])
        if item.status != Resignation.Status.COMPLETED:
            item.status = Resignation.Status.COMPLETED
            item.save(update_fields=["status", "updated_at"])
