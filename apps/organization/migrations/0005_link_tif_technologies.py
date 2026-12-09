from django.contrib.auth.hashers import make_password
from django.db import migrations
from django.utils import timezone

PLATFORM_EMAIL = "platform@hrms.local"
PLATFORM_PASSWORD = "Platform@123"

COMPANY_MODELS = [
    ("organization", "BusinessUnit"),
    ("organization", "CaptureSetting"),
    ("organization", "CompanyDocument"),
    ("organization", "CostCenter"),
    ("organization", "Department"),
    ("organization", "Designation"),
    ("organization", "EmailTemplate"),
    ("organization", "HolidayCalendar"),
    ("organization", "Location"),
    ("organization", "OvertimePolicy"),
    ("organization", "PenalizationPolicy"),
    ("organization", "Shift"),
    ("organization", "WeeklyOffPattern"),
    ("people", "Employee"),
    ("leave", "LeaveType"),
    ("payroll", "IncomeTaxSlab"),
    ("payroll", "PayGroup"),
    ("payroll", "ProfessionalTaxSlab"),
    ("payroll", "SalaryComponent"),
    ("payroll", "SalaryStructure"),
    ("payroll", "StatutoryConfig"),
    ("expenses", "ExpenseCategory"),
    ("helpdesk", "TicketCategory"),
    ("hiring", "Candidate"),
    ("hiring", "JobOpening"),
    ("assets", "AssetCategory"),
    ("learn", "CourseCategory"),
    ("psa", "Client"),
    ("engage", "Survey"),
    ("performance", "ReviewCycle"),
    ("performance", "Skill"),
    ("chat", "Conversation"),
]


def link_existing_rows(apps, schema_editor):
    Company = apps.get_model("organization", "Company")
    company = Company.objects.order_by("id").first()
    if company is None:
        return
    if not company.code:
        company.code = "tif-technologies"
        company.name = company.name or "TIF Technologies"
        company.save(update_fields=["code", "name"])
    for app_label, model_name in COMPANY_MODELS:
        Model = apps.get_model(app_label, model_name)
        Model.objects.filter(company__isnull=True).update(company_id=company.id)
    User = apps.get_model("accounts", "User")
    User.objects.exclude(email=PLATFORM_EMAIL).filter(company__isnull=True).update(company_id=company.id)
    if not User.objects.filter(email=PLATFORM_EMAIL).exists():
        User.objects.create(
            username=PLATFORM_EMAIL,
            email=PLATFORM_EMAIL,
            password=make_password(PLATFORM_PASSWORD),
            first_name="Platform",
            last_name="Admin",
            is_staff=True,
            is_superuser=True,
            is_active=True,
            date_joined=timezone.now(),
        )


def unlink(apps, schema_editor):
    User = apps.get_model("accounts", "User")
    User.objects.filter(email=PLATFORM_EMAIL, company__isnull=True).delete()


class Migration(migrations.Migration):
    dependencies = [
        ("organization", "0004_company_scope"),
        ("accounts", "0002_company_scope"),
        ("people", "0010_company_scope"),
        ("leave", "0005_company_scope"),
        ("payroll", "0004_company_scope"),
        ("expenses", "0003_company_scope"),
        ("helpdesk", "0003_company_scope"),
        ("hiring", "0003_company_scope"),
        ("assets", "0004_company_scope"),
        ("learn", "0002_company_scope"),
        ("psa", "0002_company_scope"),
        ("engage", "0003_company_scope"),
        ("performance", "0005_company_scope"),
        ("chat", "0002_company_scope"),
    ]

    operations = [
        migrations.RunPython(link_existing_rows, unlink),
    ]
