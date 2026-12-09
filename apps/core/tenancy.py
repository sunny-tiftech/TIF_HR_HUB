"""One database, one company per login.

Management commands run with tenancy off, so seeds and migrations see every row.
A signed-in company admin sees only that company's rows. A platform super admin
has no company and uses the organization screen only.
"""

from contextlib import contextmanager
from contextvars import ContextVar

from django.db import models

_mode = ContextVar("tenant_mode", default="off")
_company_id = ContextVar("tenant_company_id", default=None)

PATHS = {
    "organization.BusinessUnit": "company",
    "organization.Department": "company",
    "organization.Designation": "company",
    "organization.Location": "company",
    "organization.CostCenter": "company",
    "organization.HolidayCalendar": "company",
    "organization.Holiday": "calendar__company",
    "organization.EmailTemplate": "company",
    "organization.EmailLog": "template__company",
    "organization.Shift": "company",
    "organization.WeeklyOffPattern": "company",
    "organization.WeeklyOffDay": "pattern__company",
    "organization.PenalizationPolicy": "company",
    "organization.OvertimePolicy": "company",
    "organization.CaptureSetting": "company",
    "organization.CompanyDocument": "company",
    "people.Employee": "company",
    "people.EmployeePersonal": "employee__company",
    "people.EmployeeEducation": "employee__company",
    "people.EmployeeExperience": "employee__company",
    "people.EmployeeAddress": "employee__company",
    "people.EmployeeBank": "employee__company",
    "people.EmergencyContact": "employee__company",
    "people.EmployeeDocument": "employee__company",
    "people.JobHistory": "employee__company",
    "people.Resignation": "employee__company",
    "people.ExitTask": "resignation__employee__company",
    "people.WelcomeAnswer": "employee__company",
    "people.ProfileChangeRequest": "employee__company",
    "people.OnboardingTask": "employee__company",
    "leave.LeaveType": "company",
    "leave.LeaveBalance": "employee__company",
    "leave.LeaveRequest": "employee__company",
    "leave.LeaveNotify": "leave_request__employee__company",
    "leave.LeaveEncashment": "employee__company",
    "leave.CompOffCredit": "employee__company",
    "attendance.ShiftAssignment": "employee__company",
    "attendance.AttendanceDay": "employee__company",
    "attendance.AttendancePunch": "employee__company",
    "attendance.RegularizationRequest": "employee__company",
    "attendance.RemoteWorkRequest": "employee__company",
    "attendance.PartialDayRequest": "employee__company",
    "attendance.OvertimeRequest": "employee__company",
    "payroll.SalaryComponent": "company",
    "payroll.SalaryStructure": "company",
    "payroll.SalaryStructureLine": "structure__company",
    "payroll.PayGroup": "company",
    "payroll.ProfessionalTaxSlab": "company",
    "payroll.IncomeTaxSlab": "company",
    "payroll.StatutoryConfig": "company",
    "payroll.EmployeeSalary": "employee__company",
    "payroll.EmployeeSalaryLine": "salary__employee__company",
    "payroll.PayrollCycle": "pay_group__company",
    "payroll.PayrollInput": "cycle__pay_group__company",
    "payroll.BonusPayout": "employee__company",
    "payroll.SalaryRevision": "employee__company",
    "payroll.Loan": "employee__company",
    "payroll.LoanInstallment": "loan__employee__company",
    "payroll.AdhocTransaction": "employee__company",
    "payroll.Payslip": "employee__company",
    "payroll.PayslipLine": "payslip__employee__company",
    "payroll.Settlement": "employee__company",
    "payroll.SlipRelease": "employee__company",
    "payroll.Form16Release": "employee__company",
    "payroll.TaxDeclaration": "employee__company",
    "payroll.PreviousIncome": "employee__company",
    "payroll.ComponentClaim": "employee__company",
    "payroll.HouseResidence": "employee__company",
    "payroll.OtherSourceIncome": "employee__company",
    "expenses.ExpenseCategory": "company",
    "expenses.ExpensePolicy": "category__company",
    "expenses.ExpenseClaim": "employee__company",
    "expenses.ExpenseItem": "claim__employee__company",
    "expenses.AdvanceRequest": "employee__company",
    "expenses.TravelRequest": "employee__company",
    "helpdesk.TicketCategory": "company",
    "helpdesk.Ticket": "requester__company",
    "helpdesk.TicketComment": "ticket__requester__company",
    "hiring.JobOpening": "company",
    "hiring.Candidate": "company",
    "hiring.Interview": "candidate__company",
    "hiring.Offer": "candidate__company",
    "assets.AssetCategory": "company",
    "assets.AssetType": "category__company",
    "assets.Asset": "category__company",
    "assets.AssetAssignment": "asset__category__company",
    "assets.AssetDamageCharge": "asset__category__company",
    "assets.AssetRequest": "employee__company",
    "learn.CourseCategory": "company",
    "learn.Course": "category__company",
    "learn.Enrollment": "employee__company",
    "psa.Client": "company",
    "psa.Project": "client__company",
    "psa.ProjectMember": "project__client__company",
    "psa.Timesheet": "employee__company",
    "psa.TimesheetEntry": "timesheet__employee__company",
    "engage.Post": "author__company",
    "engage.PostComment": "author__company",
    "engage.PostReaction": "employee__company",
    "engage.Praise": "author__company",
    "engage.Poll": "author__company",
    "engage.PollOption": "poll__author__company",
    "engage.PollVote": "employee__company",
    "engage.Survey": "company",
    "engage.SurveyQuestion": "survey__company",
    "engage.SurveyResponse": "employee__company",
    "engage.SurveyAnswer": "response__employee__company",
    "performance.Goal": "employee__company",
    "performance.KeyResult": "goal__employee__company",
    "performance.CareerPath": "department__company",
    "performance.CareerLevel": "path__department__company",
    "performance.ReviewCycle": "company",
    "performance.ReviewQuestion": "cycle__company",
    "performance.Review": "employee__company",
    "performance.ReviewAnswer": "review__employee__company",
    "performance.Feedback": "recipient__company",
    "performance.OneOnOne": "employee__company",
    "performance.MeetingAction": "employee__company",
    "performance.PerformancePlan": "employee__company",
    "performance.PlanTask": "plan__employee__company",
    "performance.Skill": "company",
    "performance.CompetencyRequest": "employee__company",
    "performance.EmployeeSkill": "employee__company",
    "performance.GrowthPlan": "employee__company",
    "performance.GrowthItem": "plan__employee__company",
    "chat.Conversation": "company",
    "chat.ConversationMember": "employee__company",
    "chat.Message": "sender__company",
    "accounts.User": "company",
}


def activate(company_id):
    _mode.set("company")
    _company_id.set(company_id)


def activate_platform():
    _mode.set("platform")
    _company_id.set(None)


def deactivate():
    _mode.set("off")
    _company_id.set(None)


@contextmanager
def bypass_tenant():
    mode_token = _mode.set("off")
    company_token = _company_id.set(None)
    try:
        yield
    finally:
        _mode.reset(mode_token)
        _company_id.reset(company_token)


def current_company_id():
    if _mode.get() != "company":
        return None
    return _company_id.get()


def is_platform_mode():
    return _mode.get() == "platform"


class TenantQuerySet(models.QuerySet):
    def _scoped(self):
        return scope_queryset(self.model, self)


class TenantManager(models.Manager):
    def get_queryset(self):
        return scope_queryset(self.model, super().get_queryset())


def scope_queryset(model, qs):
    mode = _mode.get()
    if mode == "off":
        return qs
    if model._meta.label == "organization.Company":
        if mode == "platform":
            return qs
        cid = _company_id.get()
        return qs.filter(pk=cid) if cid else qs.none()
    if mode == "platform":
        return qs.none()
    path = PATHS.get(model._meta.label)
    cid = _company_id.get()
    if not path or not cid:
        return qs.none() if path else qs
    return qs.filter(**{path: cid})


def stamp_company(sender, instance, **kwargs):
    if not hasattr(instance, "company_id") or instance.company_id:
        return
    cid = current_company_id()
    if cid:
        instance.company_id = cid


_managers_installed = False


def install_managers():
    """Filter querysets in place.

    Django keeps the first manager named objects, so a second manager added
    after the model class exists is never the one views call. The default
    manager's get_queryset is wrapped instead.
    """
    global _managers_installed
    from django.apps import apps
    from django.db.models.manager import Manager
    from django.db.models.signals import pre_save

    if not _managers_installed:
        original = Manager.get_queryset

        def get_queryset(self):
            queryset = original(self)
            if self.model is None:
                return queryset
            return scope_queryset(self.model, queryset)

        Manager.get_queryset = get_queryset
        _managers_installed = True
    for model in apps.get_models():
        if any(field.name == "company" for field in model._meta.fields):
            pre_save.connect(
                stamp_company,
                sender=model,
                dispatch_uid=f"stamp-company-{model._meta.label}",
            )
