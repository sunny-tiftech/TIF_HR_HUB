from django.db import transaction

from apps.accounts.models import Role, User, UserRole
from apps.leave.models import LeaveBalance, LeaveType
from apps.payroll.models import PayGroup, SalaryStructure
from apps.payroll.services import assign_salary
from apps.people.models import Employee, EmployeePersonal, JobHistory, OnboardingTask


@transaction.atomic
def provision_employee(data, password, request=None):
    user = User.objects.create_user(data["work_email"], password=password, first_name=data["first_name"], last_name=data["last_name"])
    role = Role.objects.filter(code="employee").first()
    if role:
        UserRole.objects.create(user=user, role=role)
    employee = Employee.objects.create(
        user=user,
        employee_code=data["employee_code"].upper(),
        first_name=data["first_name"],
        middle_name=data.get("middle_name", ""),
        last_name=data["last_name"],
        work_email=data["work_email"],
        phone=data.get("phone", ""),
        gender=data["gender"],
        date_of_birth=data.get("date_of_birth"),
        date_of_joining=data["date_of_joining"],
        probation_end=data.get("probation_end"),
        employment_status=data["employment_status"],
        employment_type=data["employment_type"],
        department=data["department"],
        designation=data["designation"],
        location=data["location"],
        business_unit=data["business_unit"],
        cost_center=data["cost_center"],
        manager=data.get("manager"),
        notice_days=data.get("notice_days") or 30,
        penalization_policy=data.get("penalization_policy"),
    )
    EmployeePersonal.objects.create(employee=employee, nationality=data.get("nationality") or "Indian")
    note = "Joined"
    secondary = data.get("secondary_designation")
    if secondary is not None:
        note = f"Joined. Secondary title: {secondary.name}"
    JobHistory.objects.create(
        employee=employee,
        designation=employee.designation,
        department=employee.department,
        effective_from=employee.date_of_joining,
        note=note,
    )
    structure = SalaryStructure.objects.filter(is_active=True).first()
    pay_group = data.get("pay_group") or PayGroup.objects.filter(is_default=True).first() or PayGroup.objects.first()
    if structure and pay_group and data.get("annual_ctc"):
        assign_salary(employee, structure, pay_group, data["annual_ctc"], employee.date_of_joining)
    from apps.payroll.models import BonusPayout

    for bonus in data.get("bonuses") or []:
        BonusPayout.objects.create(
            employee=employee,
            bonus_type=bonus["name"][:80],
            amount=bonus["amount"],
            comment=(bonus.get("note") or "")[:240],
        )
    if data.get("shift") and data.get("weekly_off"):
        from apps.attendance.models import ShiftAssignment

        ShiftAssignment.objects.create(
            employee=employee,
            shift=data["shift"],
            weekly_off=data["weekly_off"],
            effective_from=employee.date_of_joining,
        )
    year = employee.date_of_joining.year
    for leave_type in LeaveType.objects.filter(is_paid=True):
        LeaveBalance.objects.get_or_create(
            employee=employee,
            leave_type=leave_type,
            year=year,
            defaults={"opening": leave_type.annual_quota, "accrued": 0, "used": 0, "pending": 0},
        )
    if data.get("enable_onboarding", True):
        for title in ("Collect ID proof", "Issue laptop", "Introduce the team"):
            OnboardingTask.objects.create(employee=employee, title=title, due_on=employee.date_of_joining)
    manager = data.get("manager")
    if manager is not None and getattr(manager, "work_email", ""):
        from django.urls import reverse

        from apps.core.notices import send_notice

        link = ""
        if request is not None:
            link = request.build_absolute_uri(reverse("people:employee", args=[employee.employee_code]))
        send_notice(
            "reportee_assigned",
            manager.work_email,
            greeting=manager.full_name,
            employee=employee.full_name,
            link=link,
            link_lead="to see your reportee details",
        )
    return employee


ESCALATE_AFTER_DAYS = 7


def remind_ending_probation(today=None):
    """Tell the manager once when someone's probation ends within seven days."""
    from datetime import timedelta

    from django.utils import timezone

    from apps.core.notices import send_notice
    from apps.organization.models import EmailLog
    from apps.people.models import Employee

    today = today or timezone.localdate()
    people = Employee.objects.filter(
        probation_end__gte=today,
        probation_end__lte=today + timedelta(days=7),
    ).exclude(employment_status=Employee.Status.EXITED).select_related("manager")
    for person in people:
        subject_key = f"({person.employee_code})"
        if EmailLog.objects.filter(code="probation_reminder", subject__contains=subject_key).exists():
            continue
        manager = person.manager
        send_notice(
            "probation_reminder",
            manager.work_email if manager else "",
            greeting=manager.full_name if manager else "",
            employee=person.full_name,
            code=person.employee_code,
        )


def chase_overdue_onboarding(today=None):
    """Remind the owner of a late task once a day, and escalate it after a week."""
    from django.utils import timezone

    from apps.core.notices import send_notice

    today = today or timezone.localdate()
    tasks = OnboardingTask.objects.filter(is_done=False, due_on__lt=today).select_related("employee__manager", "owner")
    for task in tasks:
        late = (today - task.due_on).days
        owner = task.owner or task.employee
        updates = []
        if task.reminded_on != today:
            send_notice(
                "onboarding_reminder",
                owner.work_email if owner else "",
                greeting=owner.full_name if owner else "",
                employee=task.employee.full_name,
                task=task.title,
                due=task.due_on.strftime("%d %b %Y"),
                days=late,
                owner=owner.full_name if owner else "",
            )
            task.reminded_on = today
            updates.append("reminded_on")
        if late >= ESCALATE_AFTER_DAYS and not task.escalated_on:
            manager = task.employee.manager
            if manager is None and owner and owner.manager_id:
                manager = owner.manager
            send_notice(
                "onboarding_escalation",
                manager.work_email if manager else (owner.work_email if owner else ""),
                greeting=manager.full_name if manager else "",
                employee=task.employee.full_name,
                task=task.title,
                due=task.due_on.strftime("%d %b %Y"),
                days=late,
                manager=manager.full_name if manager else "HR",
            )
            task.escalated_on = today
            updates.append("escalated_on")
        if updates:
            task.save(update_fields=updates)
    remind_ending_probation(today)


DOCUMENT_CATALOG = (
    ("birth", "Birth certificate", "Family Details", False, False, 1),
    ("marriage", "Marriage certificate", "Family Details", False, False, 2),
    ("aadhaar", "Aadhaar", "Identity Docs", False, False, 1),
    ("offer", "Offer letter", "Employee Letters", True, False, 1),
    ("nda", "NDA", "Employee Letters", True, False, 2),
    ("covering", "Personal covering letter", "Employee Letters", True, False, 3),
    ("relieving", "Relieving letter", "Employee Letters", True, False, 4),
    ("pan", "PAN", "Identity", False, False, 1),
    ("passport", "Passport", "Identity", False, True, 2),
    ("voter", "Voter ID", "Identity", False, False, 3),
    ("licence", "Driving licence", "Identity", False, True, 4),
    ("address-proof", "Address proof", "Identity", False, False, 5),
    ("experience", "Previous Experience", "Previous Experience", True, False, 1),
    ("salary-slips", "Last 3 months salary slips", "Finance documents", True, False, 1),
    ("bank-statement", "Last 3 months bank statement", "Finance documents", True, False, 2),
    ("itr", "ITR for the last 2 assessment years", "Finance documents", True, False, 3),
    ("visa", "Visa", "Travel/Visa Documents", False, True, 1),
    ("passport-copy", "Passport copy", "Travel/Visa Documents", False, False, 2),
    ("travel-insurance", "Travel insurance", "Travel/Visa Documents", False, True, 3),
    ("travel-ticket", "Travel ticket", "Travel/Visa Documents", False, False, 4),
    ("invitation", "Invitation letter", "Travel/Visa Documents", False, False, 5),
    ("education", "Degrees & certificates", "Degrees & Certificates", False, False, 1),
)


def ensure_document_catalog():
    from apps.people.models import DocumentType

    for code, name, folder, mandatory, expiry, order in DOCUMENT_CATALOG:
        DocumentType.objects.update_or_create(
            code=code,
            defaults={
                "name": name,
                "folder": folder,
                "is_mandatory": mandatory,
                "requires_expiry": expiry,
                "sort_order": order,
            },
        )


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
