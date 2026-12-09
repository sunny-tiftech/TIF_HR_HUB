import random
from datetime import date, datetime, time, timedelta
from decimal import Decimal

from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone

from apps.accounts.models import Permission, Role, RolePermission, User, UserRole
from apps.assets.models import Asset, AssetAssignment, AssetCategory, AssetConditionOption, AssetIdSeries, AssetRequest, AssetType, AssetUnavailableReason
from apps.attendance.models import AttendanceDay, AttendancePunch, OvertimeRequest, RegularizationRequest, RemoteWorkRequest, ShiftAssignment
from apps.engage.models import Badge, Poll, PollOption, Post, PostComment, Praise, Survey, SurveyQuestion
from apps.expenses.models import AdvanceRequest, ExpenseCategory, ExpenseClaim, ExpenseItem, ExpensePolicy, TravelRequest
from apps.helpdesk.models import Ticket, TicketCategory, TicketComment
from apps.hiring.models import Candidate, Interview, JobOpening, Offer, PipelineStage
from apps.learn.models import Course, CourseCategory, Enrollment
from apps.leave.models import LeaveBalance, LeaveRequest, LeaveType
from apps.organization.models import (
    BusinessUnit,
    CaptureSetting,
    Company,
    CompanyDocument,
    CostCenter,
    Department,
    Designation,
    Holiday,
    HolidayCalendar,
    Location,
    OvertimePolicy,
    PenalizationPolicy,
    Shift,
    WeeklyOffDay,
    WeeklyOffPattern,
)
from apps.payroll.models import (
    AdhocTransaction,
    BonusPayout,
    EmployeeSalaryLine,
    IncomeTaxSlab,
    Loan,
    PayGroup,
    PayrollCycle,
    PayrollInput,
    Payslip,
    PayslipLine,
    ProfessionalTaxSlab,
    SalaryComponent,
    SalaryRevision,
    SalaryStructure,
    SalaryStructureLine,
    Settlement,
    StatutoryConfig,
)
from apps.payroll.services import assign_salary, compute_pay
from apps.people.models import (
    DocumentType,
    EmergencyContact,
    Employee,
    EmployeeAddress,
    EmployeeBank,
    EmployeeDocument,
    EmployeePersonal,
    JobHistory,
    OnboardingTask,
    ProfileChangeRequest,
    Resignation,
)
from apps.performance.models import (
    CareerLevel,
    CareerPath,
    EmployeeSkill,
    Feedback,
    Goal,
    GrowthItem,
    GrowthPlan,
    KeyResult,
    OneOnOne,
    PerformancePlan,
    PlanTask,
    Review,
    ReviewCycle,
    ReviewQuestion,
    Skill,
)
from apps.psa.models import Client, Project, ProjectMember, Timesheet, TimesheetEntry

PASSWORD = "Welcome@123"
PERMS = [
    ("people.view", "View people", "people"),
    ("people.manage", "Manage people", "people"),
    ("attendance.view", "View attendance", "attendance"),
    ("attendance.manage", "Manage attendance", "attendance"),
    ("leave.view", "View leave", "leave"),
    ("leave.manage", "Manage leave", "leave"),
    ("payroll.view", "View payroll", "payroll"),
    ("payroll.run", "Run payroll", "payroll"),
    ("performance.view", "View performance", "performance"),
    ("performance.manage", "Manage performance", "performance"),
    ("hire.view", "View hiring", "hire"),
    ("hire.manage", "Manage hiring", "hire"),
    ("engage.post", "Post on the wall", "engage"),
    ("helpdesk.manage", "Manage helpdesk", "helpdesk"),
    ("assets.view", "View assets", "assets"),
    ("assets.manage", "Manage assets", "assets"),
    ("expenses.approve", "Approve expenses", "expenses"),
    ("expenses.view", "View all expenses", "expenses"),
    ("psa.view", "View projects", "projects"),
    ("psa.approve", "Approve timesheets", "projects"),
    ("reports.view", "View reports", "reports"),
    ("settings.manage", "Manage settings", "settings"),
    ("learn.manage", "Manage courses", "learn"),
]
ROLES = {
    "global_admin": "All permissions",
    "executive": ["people.view", "payroll.view", "performance.view", "performance.manage", "hire.view", "reports.view", "attendance.view", "leave.view", "engage.post", "assets.view", "psa.view", "expenses.view"],
    "hr_manager": ["people.view", "people.manage", "attendance.view", "attendance.manage", "leave.view", "leave.manage", "payroll.view", "performance.view", "performance.manage", "hire.view", "hire.manage", "engage.post", "helpdesk.manage", "assets.view", "assets.manage", "expenses.approve", "reports.view", "settings.manage", "learn.manage", "psa.view"],
    "payroll_admin": ["people.view", "payroll.view", "payroll.run", "reports.view", "attendance.view", "leave.view", "settings.manage", "expenses.view"],
    "finance": ["people.view", "expenses.view", "expenses.approve", "payroll.view", "reports.view", "assets.view"],
    "manager": ["people.view", "attendance.view", "leave.view", "performance.view", "hire.view", "expenses.approve", "psa.view", "psa.approve", "engage.post", "assets.view"],
    "employee": ["people.view", "attendance.view", "leave.view", "engage.post", "assets.view", "psa.view"],
}


def working_days(start, end, holidays):
    count = 0
    day = start
    while day <= end:
        if day.weekday() < 5 and day not in holidays:
            count += 1
        day += timedelta(days=1)
    return count


class Command(BaseCommand):
    help = "Load the TIF Technologies sample company."

    def add_arguments(self, parser):
        parser.add_argument("--reset", action="store_true")

    @transaction.atomic
    def handle(self, *args, **options):
        if User.objects.filter(email="sunny@tiftechnologies.com").exists() and not options["reset"]:
            from apps.chat.services import ensure_sample

            ensure_sample()
            self.stdout.write("Sample company already loaded.")
            return
        if options["reset"]:
            from django.core.management import call_command

            call_command("flush", interactive=False)
        self.build()
        from apps.chat.services import ensure_sample
        from apps.core.tenancy import deactivate

        ensure_sample()
        deactivate()
        if not User.objects.filter(email="platform@hrms.local").exists():
            User.objects.create_superuser("platform@hrms.local", password="Platform@123", first_name="Platform", last_name="Admin")
        self.stdout.write(self.style.SUCCESS("TIF People is ready. Sign in as sunny@tiftechnologies.com / Welcome@123"))

    def build(self):
        company = Company.objects.create(
            name="TIF Technologies",
            code="tif-technologies",
            legal_name="TIF Technologies Private Limited",
            cin="U72900TG2016PTC109441",
            pan="AAGCT1234F",
            tan="HYDT12345E",
            gstin="36AAGCT1234F1Z8",
            email="people@tiftechnologies.com",
            phone="+91 40 4000 2200",
            website="https://tiftechnologies.com",
            address_line1="8th Floor, Orion Towers, HITEC City",
            city="Hyderabad",
            state="Telangana",
            postal_code="500081",
            founded_on=date(2016, 11, 11),
        )
        from apps.core.tenancy import activate

        activate(company.id)
        units = {code: BusinessUnit.objects.create(name=name, code=code, head_name=head) for code, name, head in [
            ("PROD", "Product", "Arjun Deshmukh"),
            ("GTM", "Go to market", "Lakshmi Menon"),
            ("CORP", "Corporate", "Meera Iyer"),
        ]}
        depts = {}
        for code, name, unit in [("LED", "Leadership", "CORP"), ("PPL", "People", "CORP"), ("FIN", "Finance", "CORP"), ("ENG", "Engineering", "PROD"), ("DES", "Design", "PROD"), ("SAL", "Sales", "GTM")]:
            depts[code] = Department.objects.create(name=name, code=code, business_unit=units[unit])
        titles = {name: Designation.objects.create(name=name, band=band) for name, band in [
            ("Chief Executive Officer", "L"), ("Chief People Officer", "L"), ("VP Engineering", "L"),
            ("HR Manager", "M"), ("Payroll Manager", "M"), ("Finance Manager", "M"), ("Engineering Manager", "M"), ("Sales Lead", "M"),
            ("Senior Engineer", "IC3"), ("Engineer", "IC2"), ("Product Designer", "IC3"), ("Sales Executive", "IC2"), ("Intern", "IC1"),
        ]}
        hyd = Location.objects.create(name="Hyderabad HQ", code="HYD", city="Hyderabad", state="Telangana", address="HITEC City", is_headquarters=True)
        blr = Location.objects.create(name="Bengaluru", code="BLR", city="Bengaluru", state="Karnataka", address="Indiranagar")
        locs = {"HYD": hyd, "BLR": blr}
        costs = {code: CostCenter.objects.create(name=name, code=code) for code, name in [("CC-ENG", "Engineering"), ("CC-GTM", "Go to market"), ("CC-CORP", "Corporate")]}
        general = Shift.objects.create(name="General", code="GEN", start_time=time(9, 30), end_time=time(18, 30), break_minutes=60, grace_minutes=10)
        flexi = Shift.objects.create(name="Flexible", code="FLEX", start_time=time(8, 0), end_time=time(17, 0), break_minutes=60, grace_minutes=15)
        weekend = WeeklyOffPattern.objects.create(name="Saturday and Sunday")
        WeeklyOffDay.objects.create(pattern=weekend, weekday=5)
        WeeklyOffDay.objects.create(pattern=weekend, weekday=6)
        PenalizationPolicy.objects.create(name="Standard late policy", late_grace_minutes=10, late_incidents_before_lop=3, lop_days=Decimal("0.5"), is_default=True)
        OvertimePolicy.objects.create(name="1.5x after 30 minutes", multiplier=Decimal("1.5"), minimum_minutes=30, is_default=True)
        CaptureSetting.objects.create()
        calendar = HolidayCalendar.objects.create(name="Telangana", location=hyd, year=2026)
        holiday_dates = {}
        for name, day, optional in [("Republic Day", date(2026, 1, 26), False), ("Independence Day", date(2026, 8, 15), False), ("Gandhi Jayanti", date(2026, 10, 2), False), ("TIF Foundation Day", date(2026, 11, 11), False), ("Christmas", date(2026, 12, 25), True)]:
            Holiday.objects.create(calendar=calendar, name=name, holiday_date=day, is_optional=optional)
            holiday_dates[day] = name
        for title, description, published, size in [
            ("Leave Policy", "Casual, sick, and paid leave for the year.", date(2023, 2, 15), 58030),
            ("Exit Policy", "Notice, handover, and full-and-final settlement.", date(2023, 2, 15), 53678),
            ("Referral Policy", "How to refer someone, and when the bonus is paid.", date(2023, 2, 15), 44954),
            ("Work From Home Policy", "When remote work is allowed and how to record it.", date(2023, 2, 15), 50248),
            ("Employee Referral Policy", "Eligibility and the payout timeline for referrals.", date(2023, 11, 9), 45169),
            ("Remote Work Policy", "Equipment, hours, and availability while working remotely.", date(2023, 11, 9), 65679),
            ("POSH Policy", "How to raise a concern and how it is investigated.", date(2024, 4, 22), 238715),
            ("Salary Advance Policy", "Who can request an advance and how it is recovered.", date(2026, 3, 12), 16205005),
        ]:
            CompanyDocument.objects.create(title=title, category="Policies", description=description, published_on=published, size_bytes=size)

        perm_objs = {}
        for code, name, module in PERMS:
            perm_objs[code] = Permission.objects.create(code=code, name=name, module=module)
        role_objs = {}
        for code, value in ROLES.items():
            role = Role.objects.create(code=code, name=code.replace("_", " ").title(), description="")
            codes = [item[0] for item in PERMS] if code == "global_admin" else value
            for perm_code in codes:
                RolePermission.objects.create(role=role, permission=perm_objs[perm_code])
            role_objs[code] = role

        components = {}
        for order, code, name, kind, taxable in [
            (1, "basic", "Basic", "earning", True),
            (2, "hra", "HRA", "earning", True),
            (3, "medical", "Medical Allowance", "earning", True),
            (4, "conveyance", "Conveyance Allowance", "earning", True),
            (5, "special", "Other Allowance", "earning", True),
            (6, "tds", "Income tax", "deduction", False),
            (7, "reimburse", "Miscellaneous expenses", "reimbursement", False),
        ]:
            components[code] = SalaryComponent.objects.create(code=code, name=name, kind=kind, is_taxable=taxable, display_order=order)
        structure = SalaryStructure.objects.create(
            name="Standard CTC",
            description="Basic 50%, HRA 25%, medical allowance 4.80%, conveyance allowance 3.20%, and other allowance 17% of monthly salary.",
        )
        for order, (code, _name, percent) in enumerate(
            [("basic", "Basic", "50.00"), ("hra", "HRA", "25.00"), ("medical", "Medical Allowance", "4.80"), ("conveyance", "Conveyance Allowance", "3.20"), ("special", "Other Allowance", "17.00")],
            start=1,
        ):
            SalaryStructureLine.objects.create(structure=structure, component=components[code], percent_of_ctc=percent, sort_order=order)
        group = PayGroup.objects.create(name="TIF Monthly", state_for_pt="Telangana", is_default=True)
        StatutoryConfig.objects.create(fiscal_year="2026-27")
        for order, cap, rate in [(1, 400000, 0), (2, 800000, 5), (3, 1200000, 10), (4, 1600000, 15), (5, 2000000, 20), (6, 2400000, 25), (7, 999999999, 30)]:
            IncomeTaxSlab.objects.create(regime="new", fiscal_year="2026-27", upto_amount=cap, rate_percent=rate, sort_order=order)
        ProfessionalTaxSlab.objects.create(state="Telangana", min_gross=0, max_gross=15000, monthly_tax=0)
        ProfessionalTaxSlab.objects.create(state="Telangana", min_gross=15000.01, max_gross=20000, monthly_tax=150)
        ProfessionalTaxSlab.objects.create(state="Telangana", min_gross=20000.01, max_gross=99999999, monthly_tax=200)

        leave_types = {}
        for code, name, quota, paid, color, eligibility in [
            ("casual", "Casual Leave", 8, True, "#c4552a", "all"),
            ("paid", "Paid Leave", 18, True, "#1d6b45", "all"),
            ("maternity", "Maternity Leave", 182, True, "#9b4d96", "female"),
            ("paternity", "Paternity Leave", 5, True, "#7dae2f", "male"),
            ("comp_off", "Comp-off", 0, True, "#5b4bd6", "all"),
            ("sick", "Sick Leave", 7, True, "#3aa6c9", "all"),
            ("unpaid", "Unpaid Leave", 0, False, "#9d2430", "all"),
        ]:
            leave_types[code] = LeaveType.objects.create(name=name, code=code, annual_quota=quota, is_paid=paid, color=color, eligible_gender=eligibility, allow_half_day=code != "maternity")
        for code, name, expiry in [("pan", "PAN", False), ("aadhaar", "Aadhaar", False), ("offer", "Offer letter", False), ("education", "Education", False)]:
            DocumentType.objects.create(code=code, name=name, requires_expiry=expiry)

        roster = [
            ("TIF001", "Meera", "Iyer", "meera.iyer@tiftechnologies.com", "executive", "Chief Executive Officer", "LED", "HYD", "CORP", "CC-CORP", None, "active", "full_time", date(2016, 11, 11), date(1982, 3, 14), 3600000, True, False),
            ("TIF002", "Sunny", "Rao", "sunny@tiftechnologies.com", "global_admin", "Chief People Officer", "PPL", "HYD", "CORP", "CC-CORP", "TIF001", "active", "full_time", date(2018, 1, 8), date(1986, 11, 2), 2400000, True, True),
            ("TIF003", "Arjun", "Deshmukh", "arjun.deshmukh@tiftechnologies.com", "manager", "VP Engineering", "ENG", "HYD", "PROD", "CC-ENG", "TIF001", "active", "full_time", date(2017, 6, 1), date(1984, 7, 19), 3000000, True, False),
            ("TIF004", "Rohan", "Gupta", "rohan.gupta@tiftechnologies.com", "hr_manager", "HR Manager", "PPL", "HYD", "CORP", "CC-CORP", "TIF002", "active", "full_time", date(2019, 4, 15), date(1990, 1, 23), 1400000, True, False),
            ("TIF005", "Priya", "Nair", "priya.nair@tiftechnologies.com", "payroll_admin", "Payroll Manager", "FIN", "HYD", "CORP", "CC-CORP", "TIF002", "active", "full_time", date(2020, 8, 3), date(1991, 9, 9), 1200000, True, False),
            ("TIF006", "Dev", "Patel", "dev.patel@tiftechnologies.com", "finance", "Finance Manager", "FIN", "HYD", "CORP", "CC-CORP", "TIF001", "active", "full_time", date(2019, 2, 11), date(1988, 12, 5), 1300000, True, False),
            ("TIF007", "Aisha", "Khan", "aisha.khan@tiftechnologies.com", "manager", "Engineering Manager", "ENG", "HYD", "PROD", "CC-ENG", "TIF003", "active", "full_time", date(2019, 9, 16), date(1992, 5, 28), 2200000, False, False),
            ("TIF008", "Kabir", "Shah", "kabir.shah@tiftechnologies.com", "employee", "Senior Engineer", "ENG", "HYD", "PROD", "CC-ENG", "TIF007", "active", "full_time", date(2021, 3, 1), date(1994, 11, 18), 1800000, False, False),
            ("TIF009", "Neha", "Reddy", "neha.reddy@tiftechnologies.com", "employee", "Senior Engineer", "ENG", "BLR", "PROD", "CC-ENG", "TIF007", "active", "full_time", date(2021, 7, 12), date(1995, 2, 2), 1600000, False, False),
            ("TIF010", "Vikram", "Joshi", "vikram.joshi@tiftechnologies.com", "employee", "Engineer", "ENG", "HYD", "PROD", "CC-ENG", "TIF007", "active", "full_time", date(2023, 1, 9), date(1997, 6, 6), 1100000, False, False),
            ("TIF011", "Sara", "D'Souza", "sara.dsouza@tiftechnologies.com", "employee", "Engineer", "ENG", "BLR", "PROD", "CC-ENG", "TIF007", "active", "full_time", date(2022, 11, 21), date(1996, 8, 30), 1000000, False, False),
            ("TIF012", "Imran", "Qureshi", "imran.qureshi@tiftechnologies.com", "employee", "Product Designer", "DES", "HYD", "PROD", "CC-ENG", "TIF003", "active", "full_time", date(2020, 5, 4), date(1993, 4, 11), 1400000, False, False),
            ("TIF013", "Lakshmi", "Menon", "lakshmi.menon@tiftechnologies.com", "manager", "Sales Lead", "SAL", "HYD", "GTM", "CC-GTM", "TIF001", "active", "full_time", date(2018, 10, 1), date(1989, 10, 17), 1600000, False, False),
            ("TIF014", "Ananya", "Bose", "ananya.bose@tiftechnologies.com", "employee", "Sales Executive", "SAL", "HYD", "GTM", "CC-GTM", "TIF013", "active", "full_time", date(2024, 2, 19), date(1998, 1, 8), 900000, False, False),
            ("TIF015", "Harsh", "Vardhan", "harsh.vardhan@tiftechnologies.com", "employee", "Intern", "ENG", "HYD", "PROD", "CC-ENG", "TIF007", "probation", "intern", date(2026, 11, 9), date(2003, 9, 14), 420000, False, False),
            ("TIF016", "Fatima", "Ali", "fatima.ali@tiftechnologies.com", "employee", "Engineer", "ENG", "HYD", "PROD", "CC-ENG", "TIF007", "notice", "full_time", date(2022, 4, 4), date(1996, 12, 12), 1500000, False, False),
            ("TIF017", "Ravi", "Kumar", "ravi.kumar@tiftechnologies.com", "employee", "Engineer", "ENG", "HYD", "PROD", "CC-ENG", "TIF007", "exited", "full_time", date(2020, 1, 6), date(1992, 3, 3), 1200000, False, False),
        ]
        employees = {}
        for row in roster:
            code, first, last, email, role, title, dept, loc, unit, cost, _mgr, status, kind, doj, dob, ctc, staff, superuser = row
            user = User.objects.create_user(email, password=PASSWORD, first_name=first, last_name=last)
            user.is_staff = staff
            user.is_superuser = superuser
            user.company = company
            user.save(update_fields=["is_staff", "is_superuser", "company"])
            UserRole.objects.create(user=user, role=role_objs[role])
            employee = Employee.objects.create(
                user=user, employee_code=code, first_name=first, last_name=last, work_email=email,
                phone=f"+91 98{code[-3:]}00{code[-2:]}", gender={"TIF001": "female", "TIF002": "male", "TIF003": "male", "TIF004": "male", "TIF005": "female", "TIF006": "male", "TIF007": "female", "TIF008": "male", "TIF009": "female", "TIF010": "male", "TIF011": "female", "TIF012": "male", "TIF013": "female", "TIF014": "female", "TIF015": "male", "TIF016": "female", "TIF017": "male"}.get(code, Employee.Gender.UNDISCLOSED), date_of_birth=dob,
                date_of_joining=doj, date_of_exit=date(2026, 10, 31) if code == "TIF017" else None,
                employment_status=status, employment_type=kind, department=depts[dept], designation=titles[title],
                location=locs[loc], business_unit=units[unit], cost_center=costs[cost],
            )
            employees[code] = employee
            EmployeePersonal.objects.create(employee=employee, father_name=f"{last} Sr.", blood_group="O+", marital_status="single", pan_number=f"ABCDE{code[-4:]}F", aadhaar_last4=code[-4:])
            EmployeeAddress.objects.create(employee=employee, kind="current", line1="12 Lake View Apartments", city=locs[loc].city, state=locs[loc].state, postal_code="500081" if loc == "HYD" else "560038")
            EmployeeBank.objects.create(employee=employee, bank_name="HDFC Bank", account_number=f"50100{code[-5:]}", ifsc="HDFC0001234")
            EmergencyContact.objects.create(employee=employee, name=f"{first}'s contact", relation="Parent", phone="+91 9000001122")
            JobHistory.objects.create(employee=employee, designation=titles[title], department=depts[dept], effective_from=doj, note="Joined")
            assign_salary(employee, structure, group, ctc, doj)
            ShiftAssignment.objects.create(employee=employee, shift=flexi if dept == "DES" else general, weekly_off=weekend, effective_from=doj)
            for leave_code, leave_type in leave_types.items():
                if not leave_type.is_paid:
                    continue
                if leave_type.eligible_gender != "all" and leave_type.eligible_gender != employee.gender:
                    continue
                opening = 0 if leave_code == "comp_off" else leave_type.annual_quota
                LeaveBalance.objects.create(employee=employee, leave_type=leave_type, year=2026, opening=opening)
        for row in roster:
            if row[10]:
                person = employees[row[0]]
                person.manager = employees[row[10]]
                person.save(update_fields=["manager"])
        OnboardingTask.objects.create(employee=employees["TIF002"], title="Last 3 months bank statement", due_on=date(2024, 9, 23), owner=employees["TIF004"])
        OnboardingTask.objects.create(employee=employees["TIF002"], title="Complete your profile", due_on=date(2024, 9, 19), owner=employees["TIF002"])
        OnboardingTask.objects.create(employee=employees["TIF002"], title="PAN card", due_on=date(2024, 9, 23), owner=employees["TIF004"])
        OnboardingTask.objects.create(employee=employees["TIF015"], title="Collect ID proof", due_on=date(2026, 11, 12), owner=employees["TIF004"])
        OnboardingTask.objects.create(employee=employees["TIF015"], title="Issue laptop", due_on=date(2026, 11, 10), owner=employees["TIF004"], is_done=True)
        Resignation.objects.create(employee=employees["TIF016"], submitted_on=date(2026, 10, 20), requested_last_day=date(2026, 12, 15), approved_last_day=date(2026, 12, 15), reason="Moving cities.", status=Resignation.Status.APPROVED, approver=employees["TIF007"])
        Resignation.objects.create(employee=employees["TIF014"], submitted_on=date(2026, 11, 20), requested_last_day=date(2027, 1, 15), reason="Higher studies.", status=Resignation.Status.PENDING, approver=employees["TIF013"])
        ravi_exit = Resignation.objects.create(employee=employees["TIF017"], submitted_on=date(2026, 9, 1), requested_last_day=date(2026, 10, 31), approved_last_day=date(2026, 10, 31), reason="Career break.", status=Resignation.Status.COMPLETED, approver=employees["TIF007"])

        nov_start, nov_end = date(2026, 11, 1), date(2026, 11, 30)
        oct_start, oct_end = date(2026, 10, 1), date(2026, 10, 31)
        nov_holidays = {day for day in holiday_dates if nov_start <= day <= nov_end and not Holiday.objects.get(holiday_date=day).is_optional}
        nov_days = working_days(nov_start, nov_end, nov_holidays)
        oct_days = working_days(oct_start, oct_end, {day for day in holiday_dates if oct_start <= day <= oct_end})
        october = PayrollCycle.objects.create(pay_group=group, year=2026, month=10, start_date=oct_start, end_date=oct_end, working_days=oct_days, status="finalized", current_step="review", finalized_at=timezone.now())
        november = PayrollCycle.objects.create(pay_group=group, year=2026, month=11, start_date=nov_start, end_date=nov_end, working_days=nov_days, status="current", current_step="leave")
        december = PayrollCycle.objects.create(pay_group=group, year=2026, month=12, start_date=date(2026, 12, 1), end_date=date(2026, 12, 31), working_days=23, status="upcoming")

        leave_marks = {(employees["TIF008"].id, date(2026, 11, 16))}
        LeaveRequest.objects.create(employee=employees["TIF008"], leave_type=leave_types["casual"], start_date=date(2026, 11, 16), end_date=date(2026, 11, 16), days=1, reason="Family function", status=LeaveRequest.Status.APPROVED, approver=employees["TIF007"], decided_at=timezone.now())
        kabir_bal = LeaveBalance.objects.get(employee=employees["TIF008"], leave_type=leave_types["casual"], year=2026)
        kabir_bal.used = 1
        kabir_bal.save(update_fields=["used"])
        pending = LeaveRequest.objects.create(employee=employees["TIF011"], leave_type=leave_types["casual"], start_date=date(2026, 11, 30), end_date=date(2026, 12, 1), days=2, reason="Travel home", status=LeaveRequest.Status.PENDING, approver=employees["TIF007"])
        sara_bal = LeaveBalance.objects.get(employee=employees["TIF011"], leave_type=leave_types["casual"], year=2026)
        sara_bal.pending = 2
        sara_bal.save(update_fields=["pending"])
        RemoteWorkRequest.objects.create(employee=employees["TIF012"], kind="wfh", start_date=date(2026, 11, 18), end_date=date(2026, 11, 18), reason="Home repair", status="approved", approver=employees["TIF003"], decided_at=timezone.now())
        RemoteWorkRequest.objects.create(employee=employees["TIF009"], kind="wfh", start_date=date(2026, 11, 27), end_date=date(2026, 11, 27), reason="Bengaluru rain", status="pending", approver=employees["TIF007"])
        RegularizationRequest.objects.create(employee=employees["TIF010"], work_date=date(2026, 11, 12), requested_in=time(9, 40), requested_out=time(18, 45), reason="Forgot to clock out", approver=employees["TIF007"])
        OvertimeRequest.objects.create(employee=employees["TIF010"], work_date=date(2026, 11, 7), minutes=180, reason="Release support", status="approved", approver=employees["TIF007"], amount=Decimal("1800.00"))

        rng = random.Random(7)
        tz = timezone.get_current_timezone()
        day = date(2026, 11, 2)
        while day <= date(2026, 11, 26):
            for employee in employees.values():
                if employee.date_of_joining > day or (employee.date_of_exit and employee.date_of_exit < day):
                    continue
                if day.weekday() >= 5:
                    AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.WEEK_OFF, shift=general)
                    continue
                if day in nov_holidays:
                    AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.HOLIDAY, shift=general)
                    continue
                if (employee.id, day) in leave_marks:
                    AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.LEAVE, note="Casual leave", shift=general)
                    continue
                if employee.employee_code == "TIF012" and day == date(2026, 11, 18):
                    AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.WFH, shift=general)
                    continue
                if employee.employee_code == "TIF011" and day == date(2026, 11, 20):
                    AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.ABSENT, shift=general)
                    continue
                late = rng.randint(0, 18)
                start = datetime.combine(day, time(9, 30), tzinfo=tz) + timedelta(minutes=late)
                end = start + timedelta(hours=9)
                AttendancePunch.objects.create(employee=employee, punched_at=start, direction="in", source="web")
                AttendancePunch.objects.create(employee=employee, punched_at=end, direction="out", source="web")
                AttendanceDay.objects.create(employee=employee, work_date=day, status=AttendanceDay.Status.PRESENT, shift=general, first_in=start, last_out=end, worked_minutes=8 * 60, late_minutes=max(late - 10, 0))
            day += timedelta(days=1)

        for employee in employees.values():
            if employee.date_of_joining <= oct_end and not (employee.date_of_exit and employee.date_of_exit < oct_start):
                payroll_input = PayrollInput.objects.create(employee=employee, cycle=october, pay_action="process")
                result = compute_pay(employee, october, payroll_input)
                slip = Payslip.objects.create(
                    employee=employee, cycle=october, status="finalized", working_days=result["working_days"],
                    lop_days=result["lop_days"], gross_earnings=result["gross"], total_deductions=result["deductions"],
                    net_pay=result["net"], employer_contributions=result["employer"],
                )
                PayslipLine.objects.bulk_create([
                    PayslipLine(payslip=slip, component=line["component"], name=line["name"], kind=line["kind"], amount=line["amount"], sort_order=line["sort_order"])
                    for line in result["lines"]
                ])
            if employee.employment_status == "exited":
                continue
            lop = Decimal("0")
            note = ""
            if employee.employee_code == "TIF011":
                lop = Decimal("1")
                note = "No attendance on 20 Nov"
            if employee.employee_code == "TIF015":
                before = working_days(nov_start, employee.date_of_joining - timedelta(days=1), nov_holidays)
                lop = Decimal(before)
                note = "Joined 9 Nov"
            PayrollInput.objects.create(
                employee=employee, cycle=november, lop_days=lop, comment=note,
                pay_action="hold_payout" if employee.employee_code == "TIF016" else "process",
            )

        BonusPayout.objects.create(employee=employees["TIF008"], cycle=november, bonus_type="Spot bonus", amount=Decimal("25000"), status="due")
        SalaryRevision.objects.create(employee=employees["TIF009"], cycle=november, old_ctc=1600000, new_ctc=1900000, effective_from=date(2026, 11, 1), status="held", reason="Annual increment")
        SalaryRevision.objects.create(employee=employees["TIF008"], cycle=october, old_ctc=1650000, new_ctc=1800000, effective_from=date(2026, 10, 1), status="released", reason="Role change")
        Loan.objects.create(employee=employees["TIF012"], purpose="Home deposit", principal=120000, emi_amount=10000, tenure_months=12, outstanding=80000, start_date=date(2026, 6, 1))
        AdhocTransaction.objects.create(employee=employees["TIF010"], cycle=november, name="Night shift allowance", kind="earning", amount=2500, comment="7 Nov release")
        PayrollInput.objects.filter(cycle=november, employee=employees["TIF010"]).update(overtime_amount=Decimal("1800"))
        Settlement.objects.create(employee=employees["TIF017"], resignation=ravi_exit, cycle=november, unpaid_salary=0, leave_encashment=18500, other_earnings=0, deductions=0, net=18500, notes="Privilege leave encashment.", status="pending")

        travel = ExpenseCategory.objects.create(name="Travel", code="travel")
        food = ExpenseCategory.objects.create(name="Meals", code="meals")
        ExpensePolicy.objects.create(category=travel, max_amount=15000, receipt_required=True, description="Client travel inside India.")
        ExpensePolicy.objects.create(category=food, max_amount=800, receipt_required=False, description="Team meals.")
        claim = ExpenseClaim.objects.create(employee=employees["TIF008"], title="Client visit to Pune", status="approved", approver=employees["TIF007"], submitted_on=date(2026, 11, 6))
        ExpenseItem.objects.create(claim=claim, category=travel, spent_on=date(2026, 11, 4), merchant="IndiGo", amount=6400, note="Hyderabad to Pune")
        pending_claim = ExpenseClaim.objects.create(employee=employees["TIF011"], title="Team lunch", status="pending", approver=employees["TIF007"], submitted_on=date(2026, 11, 22))
        ExpenseItem.objects.create(claim=pending_claim, category=food, spent_on=date(2026, 11, 21), merchant="Chutneys", amount=720)
        AdvanceRequest.objects.create(employee=employees["TIF013"], amount=20000, reason="Bengaluru client week", outstanding=20000, needed_by=date(2026, 12, 2), status="pending")
        TravelRequest.objects.create(employee=employees["TIF013"], origin="Hyderabad", destination="Bengaluru", depart_on=date(2026, 12, 3), return_on=date(2026, 12, 5), mode="flight", estimate=18000, purpose="Quarterly review with Northwind Retail")

        client = Client.objects.create(name="Northwind Retail", code="NW", contact_name="Lina George", contact_email="lina@northwind.example")
        internal = Client.objects.create(name="TIF Internal", code="INT")
        portal = Project.objects.create(client=internal, name="People portal", code="PPL-1", manager=employees["TIF007"], start_date=date(2026, 10, 1))
        retail = Project.objects.create(client=client, name="Store rollout", code="NW-4", manager=employees["TIF003"], start_date=date(2026, 9, 1))
        for employee, project, role in [(employees["TIF008"], portal, "Engineer"), (employees["TIF007"], portal, "Manager"), (employees["TIF010"], retail, "Engineer")]:
            ProjectMember.objects.create(project=project, employee=employee, role_name=role)
        week = date(2026, 11, 23)
        sheet = Timesheet.objects.create(employee=employees["TIF008"], week_start=week, status="pending", approver=employees["TIF007"])
        TimesheetEntry.objects.create(timesheet=sheet, project=portal, work_date=date(2026, 11, 23), hours=Decimal("8"), note="Payslip screen")
        TimesheetEntry.objects.create(timesheet=sheet, project=portal, work_date=date(2026, 11, 24), hours=Decimal("7.5"), note="Leave balances")

        cats = {name: TicketCategory.objects.create(name=name, sla_hours=hours) for name, hours in [("Payroll", 16), ("IT", 8), ("HR policy", 24)]}
        ticket = Ticket.objects.create(number="TKT-1001", requester=employees["TIF011"], assignee=employees["TIF005"], category=cats["Payroll"], subject="TDS looks higher than last month", description="October TDS jumped. Can someone walk me through the slab?", priority="medium", status="open")
        TicketComment.objects.create(ticket=ticket, author=employees["TIF005"], body="Checking the new-regime estimate on your payslip.", is_internal=False)
        Ticket.objects.create(number="TKT-1002", requester=employees["TIF010"], assignee=employees["TIF004"], category=cats["IT"], subject="Laptop battery under an hour", description="The assigned laptop dies before lunch.", priority="high", status="in_progress")

        laptop = AssetCategory.objects.create(name="Laptop")
        card = AssetCategory.objects.create(name="Access card")
        macbook = AssetType.objects.create(category=laptop, name="MacBook Pro 14", description="Engineering laptops", requestable=True)
        AssetType.objects.create(category=card, name="Office access card")
        machine = Asset.objects.create(tag="AST-1001", name="MacBook Pro 14", category=laptop, asset_type=macbook, serial_number="C02-TIF-1001", status="assigned", condition="good", purchase_date=date(2025, 6, 1), value=185000)
        AssetAssignment.objects.create(asset=machine, employee=employees["TIF008"], assigned_on=date(2025, 6, 2))
        Asset.objects.create(tag="AST-1008", name="ThinkPad spare", category=laptop, asset_type=macbook, serial_number="PF-TIF-1008", status="in_stock", condition="excellent", value=92000)
        AssetRequest.objects.create(employee=employees["TIF015"], category=laptop, reason="Internship laptop", status="pending")
        AssetIdSeries.objects.create(title="TIF IT Hardware", prefix="AST-", digits=4, next_number=1009, is_active=True)
        for name, description in [("Damaged", "The asset cannot be used."), ("Lost", "The asset is lost or misplaced."), ("Sold", "The asset has been sold."), ("Under repair", "The asset is with service.")]:
            AssetUnavailableReason.objects.create(name=name, description=description)
        for name, description in [("Excellent", "Functional, with only minor wear."), ("Good", "Fully functional."), ("Poor", "Not reliable and due for repair or replacement.")]:
            AssetConditionOption.objects.create(name=name, description=description)

        stages = {code: PipelineStage.objects.create(name=name, code=code, sort_order=order, is_terminal=terminal) for order, code, name, terminal in [
            (1, "sourced", "Sourced", False), (2, "screening", "Screening", False), (3, "interview", "Interview", False), (4, "offer", "Offer", False), (5, "hired", "Hired", True), (6, "rejected", "Rejected", True),
        ]}
        backend = JobOpening.objects.create(title="Backend engineer", department=depts["ENG"], location=hyd, hiring_manager=employees["TIF007"], openings=2, description="Django and MySQL. You will build the internal tools the people team actually uses.", status="open")
        hr_job = JobOpening.objects.create(title="HR generalist", department=depts["PPL"], location=hyd, hiring_manager=employees["TIF004"], openings=1, description="Full-cycle hiring plus employee relations for a 20-person company.", status="open")
        c1 = Candidate.objects.create(job=backend, stage=stages["interview"], full_name="Aditi Rao", email="aditi.rao@example.com", phone="+91 9811110001", source="Referral", current_company="Northwind", experience_years=Decimal("4.5"), notice_days=30)
        Candidate.objects.create(job=backend, stage=stages["screening"], full_name="Nikhil Verma", email="nikhil.verma@example.com", source="LinkedIn", experience_years=Decimal("3"), notice_days=60)
        Candidate.objects.create(job=hr_job, stage=stages["offer"], full_name="Sana Iqbal", email="sana.iqbal@example.com", source="Naukri", experience_years=Decimal("6"), notice_days=30)
        Candidate.objects.create(job=None, stage=stages["sourced"], full_name="Omar Farooq", email="omar.farooq@example.com", source="Talent pool", experience_years=Decimal("8"), in_talent_pool=True)
        Interview.objects.create(candidate=c1, interviewer=employees["TIF007"], round_name="Hiring manager", scheduled_at=timezone.make_aware(datetime(2026, 11, 28, 11, 0), tz), mode="video", status="scheduled")
        Offer.objects.create(candidate=Candidate.objects.get(email="sana.iqbal@example.com"), annual_ctc=1500000, joining_date=date(2027, 1, 5), status="pending")

        badges = {name: Badge.objects.create(name=name, description=text) for name, text in [("Ship it", "Delivered something people can use"), ("Kindness", "Made the week easier"), ("Craft", "Raised the quality bar")]}
        Post.objects.create(author=employees["TIF002"], body="Foundation Day is a holiday on 11 November. The Hyderabad office reopens on the 12th.", is_pinned=True)
        note = Post.objects.create(author=employees["TIF007"], body="Release support last Saturday was quiet because Vikram stayed on it. Thank you.")
        PostComment.objects.create(post=note, author=employees["TIF010"], body="Happy to. The rollback notes are in the project.")
        Praise.objects.create(author=employees["TIF007"], recipient=employees["TIF008"], badge=badges["Craft"], message="The payslip screen is the first one finance did not send back.")
        poll = Poll.objects.create(author=employees["TIF002"], question="Team lunch this Friday?", closes_on=date(2026, 11, 28))
        PollOption.objects.create(poll=poll, label="Yes, Hyderabad office", sort_order=1)
        PollOption.objects.create(poll=poll, label="I am remote that day", sort_order=2)
        survey = Survey.objects.create(title="November pulse", description="Five minutes on the month. Scores are 1 to 5.", status="open", closes_on=date(2026, 12, 5))
        SurveyQuestion.objects.create(survey=survey, prompt="I know what is expected of me", sort_order=1)
        SurveyQuestion.objects.create(survey=survey, prompt="I can get help when I am stuck", sort_order=2)

        cycle = ReviewCycle.objects.create(name="H1 FY27", start_date=date(2026, 10, 1), end_date=date(2026, 12, 15), status="active")
        ReviewQuestion.objects.create(cycle=cycle, prompt="What did you ship?", who="self", sort_order=1)
        ReviewQuestion.objects.create(cycle=cycle, prompt="Where should they grow next?", who="manager", sort_order=2)
        Review.objects.create(cycle=cycle, employee=employees["TIF008"], reviewer=employees["TIF007"], status="manager_done", self_rating=Decimal("4.0"), manager_rating=Decimal("4.5"), potential_rating=Decimal("4.0"), self_summary="Shipped payroll worksheets.", manager_summary="Ready for larger product bets.")
        Goal.objects.create(employee=employees["TIF008"], title="Close the payroll worksheet", metric="November payroll finalized without a manual sheet", start_date=date(2026, 11, 1), due_date=date(2026, 11, 30), progress_percent=70, weight=40)
        goal = Goal.objects.create(employee=employees["TIF007"], title="Keep the team unblocked", metric="Open requests older than 5 days", start_date=date(2026, 10, 1), due_date=date(2026, 12, 31), progress_percent=40, weight=30)
        KeyResult.objects.create(goal=goal, title="Inbox cleared twice a week", target_value=8, current_value=5, unit="weeks")
        Feedback.objects.create(author=employees["TIF003"], recipient=employees["TIF007"], body="Your release notes are the reason support stopped guessing.")
        OneOnOne.objects.create(manager=employees["TIF007"], employee=employees["TIF010"], scheduled_at=timezone.make_aware(datetime(2026, 11, 27, 16, 0), tz), agenda="Delivery cadence and the Saturday support rota", status="scheduled")
        plan = PerformancePlan.objects.create(employee=employees["TIF010"], owner=employees["TIF007"], title="Delivery cadence", reason="Two releases slipped in October. This plan is about making the next three predictable.", start_date=date(2026, 11, 1), end_date=date(2027, 1, 31))
        PlanTask.objects.create(plan=plan, title="Publish a Friday status before 4 pm", due_date=date(2026, 12, 4))
        PlanTask.objects.create(plan=plan, title="Pair on the next rollout checklist", due_date=date(2026, 12, 11), is_done=True)
        growth = GrowthPlan.objects.create(employee=employees["TIF009"], title="Staff-level communication", start_date=date(2026, 11, 1), end_date=date(2027, 3, 31))
        GrowthItem.objects.create(plan=growth, title="Lead one design review", due_date=date(2026, 12, 18))
        for name, category in [("Python", "Engineering"), ("Django", "Engineering"), ("MySQL", "Engineering"), ("Recruiting", "People"), ("Payroll", "Finance"), ("Figma", "Design")]:
            Skill.objects.create(name=name, category=category)
        EmployeeSkill.objects.create(employee=employees["TIF008"], skill=Skill.objects.get(name="Django"), level=4, assessed_on=date(2026, 10, 1))
        EmployeeSkill.objects.create(employee=employees["TIF005"], skill=Skill.objects.get(name="Payroll"), level=5, assessed_on=date(2026, 9, 1))
        path = CareerPath.objects.create(name="Engineering", department=depts["ENG"])
        for rank, name in enumerate(["Intern", "Engineer", "Senior engineer", "Engineering manager", "VP Engineering"], start=1):
            CareerLevel.objects.create(path=path, name=name, rank=rank)

        compliance = CourseCategory.objects.create(name="Compliance")
        craft = CourseCategory.objects.create(name="Craft")
        posh = Course.objects.create(category=compliance, title="POSH at TIF", summary="What to do when a colleague raises a concern, and what never to do.", duration_hours=Decimal("1.5"), level="core")
        Course.objects.create(category=craft, title="Writing a useful status", summary="A Friday note that a manager can act on.", duration_hours=Decimal("1.0"), level="intro")
        Enrollment.objects.create(employee=employees["TIF010"], course=posh, status="in_progress", progress_percent=50)
        Enrollment.objects.create(employee=employees["TIF002"], course=posh, status="completed", progress_percent=100, completed_on=date(2026, 4, 12))
        ProfileChangeRequest.objects.create(employee=employees["TIF008"], field=ProfileChangeRequest.Field.PHONE, old_value=employees["TIF008"].phone, new_value="+91 9848012345")
        past = ProfileChangeRequest.objects.create(employee=employees["TIF009"], field=ProfileChangeRequest.Field.BLOOD_GROUP, old_value="O+", new_value="B+", status=ProfileChangeRequest.Status.REJECTED, approver=employees["TIF007"], decision_note="Keep the value already on the personal record.", decided_at=timezone.make_aware(datetime(2026, 11, 18, 11, 30)))
        past.created_at = timezone.make_aware(datetime(2026, 11, 12, 9, 0))
        past.save(update_fields=["created_at"])
        self.stdout.write(f"Company {company.name}: {Employee.objects.count()} people, November working days {nov_days}.")
