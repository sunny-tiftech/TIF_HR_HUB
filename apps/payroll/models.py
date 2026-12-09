from django.conf import settings
from django.db import models

from apps.core.models import TimeStamped


class SalaryComponent(TimeStamped):
    class Kind(models.TextChoices):
        EARNING = "earning", "Earning"
        DEDUCTION = "deduction", "Deduction"
        EMPLOYER = "employer", "Employer contribution"
        REIMBURSEMENT = "reimbursement", "Reimbursement"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    code = models.SlugField(max_length=30)
    name = models.CharField(max_length=80)
    kind = models.CharField(max_length=20, choices=Kind.choices)
    is_taxable = models.BooleanField(default=True)
    display_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["display_order", "name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_salary_component_code")]

    def __str__(self):
        return self.name


class SalaryStructure(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    description = models.TextField(blank=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_salary_structure_name")]

    def __str__(self):
        return self.name


class SalaryStructureLine(models.Model):
    structure = models.ForeignKey(SalaryStructure, on_delete=models.CASCADE, related_name="lines")
    component = models.ForeignKey(SalaryComponent, on_delete=models.PROTECT, related_name="structure_lines")
    percent_of_ctc = models.DecimalField(max_digits=6, decimal_places=2, null=True, blank=True)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["structure", "component"], name="uniq_structure_component")
        ]
        ordering = ["sort_order"]


class PayGroup(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    state_for_pt = models.CharField(max_length=80, default="Telangana")
    fixed_working_days = models.PositiveSmallIntegerField(null=True, blank=True)
    is_default = models.BooleanField(default=False)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_pay_group_name")]

    def __str__(self):
        return self.name


class ProfessionalTaxSlab(models.Model):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    state = models.CharField(max_length=80)
    min_gross = models.DecimalField(max_digits=12, decimal_places=2)
    max_gross = models.DecimalField(max_digits=12, decimal_places=2)
    monthly_tax = models.DecimalField(max_digits=8, decimal_places=2)

    class Meta:
        ordering = ["state", "min_gross"]


class IncomeTaxSlab(models.Model):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    regime = models.CharField(max_length=20, default="new")
    fiscal_year = models.CharField(max_length=9)
    upto_amount = models.DecimalField(max_digits=14, decimal_places=2)
    rate_percent = models.DecimalField(max_digits=5, decimal_places=2)
    sort_order = models.PositiveSmallIntegerField()

    class Meta:
        ordering = ["fiscal_year", "sort_order"]


class StatutoryConfig(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    pf_employee_percent = models.DecimalField(max_digits=5, decimal_places=2, default=12)
    pf_wage_ceiling = models.DecimalField(max_digits=12, decimal_places=2, default=15000)
    esi_employee_percent = models.DecimalField(max_digits=5, decimal_places=2, default=0.75)
    esi_employer_percent = models.DecimalField(max_digits=5, decimal_places=2, default=3.25)
    esi_wage_ceiling = models.DecimalField(max_digits=12, decimal_places=2, default=21000)
    tax_cess_percent = models.DecimalField(max_digits=5, decimal_places=2, default=4)
    standard_deduction = models.DecimalField(max_digits=12, decimal_places=2, default=75000)
    fiscal_year = models.CharField(max_length=9, default="2026-27")


class EmployeeSalary(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="salaries")
    structure = models.ForeignKey(SalaryStructure, on_delete=models.PROTECT, related_name="assignments")
    pay_group = models.ForeignKey(PayGroup, on_delete=models.PROTECT, related_name="salaries")
    annual_ctc = models.DecimalField(max_digits=12, decimal_places=2)
    effective_from = models.DateField()
    effective_to = models.DateField(null=True, blank=True)
    is_current = models.BooleanField(default=True)

    class Meta:
        ordering = ["-effective_from"]
        indexes = [models.Index(fields=["employee", "is_current"], name="idx_salary_current")]


class EmployeeSalaryLine(models.Model):
    salary = models.ForeignKey(EmployeeSalary, on_delete=models.CASCADE, related_name="lines")
    component = models.ForeignKey(SalaryComponent, on_delete=models.PROTECT)
    monthly_amount = models.DecimalField(max_digits=12, decimal_places=2)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["salary", "component"], name="uniq_salary_component")
        ]
        ordering = ["sort_order"]


class PayrollCycle(TimeStamped):
    class Status(models.TextChoices):
        UPCOMING = "upcoming", "Upcoming"
        CURRENT = "current", "Current"
        FINALIZED = "finalized", "Finalized"

    pay_group = models.ForeignKey(PayGroup, on_delete=models.PROTECT, related_name="cycles")
    year = models.PositiveSmallIntegerField()
    month = models.PositiveSmallIntegerField()
    start_date = models.DateField()
    end_date = models.DateField()
    working_days = models.PositiveSmallIntegerField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.UPCOMING)
    current_step = models.CharField(max_length=30, default="leave")
    finalized_at = models.DateTimeField(null=True, blank=True)
    finalized_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="finalized_cycles"
    )

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["pay_group", "year", "month"], name="uniq_pay_cycle")
        ]
        ordering = ["-year", "-month"]

    @property
    def label(self):
        import calendar

        return f"{calendar.month_name[self.month]} {self.year}"


class PayrollInput(TimeStamped):
    class PayAction(models.TextChoices):
        PROCESS = "process", "Process as salary"
        HOLD_PROCESSING = "hold_processing", "Hold salary processing"
        VOID = "void", "Void salary"
        HOLD_PAYOUT = "hold_payout", "Hold salary payout"
        ALREADY_PAID = "already_paid", "Already paid outside"

    cycle = models.ForeignKey(PayrollCycle, on_delete=models.CASCADE, related_name="inputs")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="payroll_inputs")
    pay_action = models.CharField(max_length=24, choices=PayAction.choices, default=PayAction.PROCESS)
    lop_days = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    lop_reversal_days = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    overtime_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    payable_units = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    comment = models.CharField(max_length=240, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["cycle", "employee"], name="uniq_payroll_input")
        ]


class BonusPayout(TimeStamped):
    class Status(models.TextChoices):
        DUE = "due", "Due"
        PAY = "pay", "Pay"
        HOLD = "hold", "On hold"
        VOID = "void", "Void"
        PAID_OUTSIDE = "paid_outside", "Paid outside payroll"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="bonuses")
    cycle = models.ForeignKey(PayrollCycle, null=True, blank=True, on_delete=models.SET_NULL, related_name="bonuses")
    bonus_type = models.CharField(max_length=80)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DUE)
    comment = models.CharField(max_length=240, blank=True)


class SalaryRevision(TimeStamped):
    class Status(models.TextChoices):
        HELD = "held", "Held"
        RELEASED = "released", "Released"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="revisions")
    cycle = models.ForeignKey(
        PayrollCycle, null=True, blank=True, on_delete=models.SET_NULL, related_name="revisions"
    )
    old_ctc = models.DecimalField(max_digits=12, decimal_places=2)
    new_ctc = models.DecimalField(max_digits=12, decimal_places=2)
    effective_from = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.HELD)
    reason = models.CharField(max_length=200, blank=True)
    comment = models.CharField(max_length=240, blank=True)

    @property
    def change_percent(self):
        if not self.old_ctc:
            return 0
        return ((self.new_ctc - self.old_ctc) / self.old_ctc) * 100


class Loan(TimeStamped):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        CLOSED = "closed", "Closed"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="loans")
    purpose = models.CharField(max_length=120)
    principal = models.DecimalField(max_digits=12, decimal_places=2)
    interest_rate = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    emi_amount = models.DecimalField(max_digits=12, decimal_places=2)
    tenure_months = models.PositiveSmallIntegerField()
    outstanding = models.DecimalField(max_digits=12, decimal_places=2)
    start_date = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)


class LoanInstallment(TimeStamped):
    loan = models.ForeignKey(Loan, on_delete=models.CASCADE, related_name="installments")
    cycle = models.ForeignKey(PayrollCycle, on_delete=models.PROTECT, related_name="loan_installments")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    paid_on = models.DateField(null=True, blank=True)


class AdhocTransaction(TimeStamped):
    class Kind(models.TextChoices):
        EARNING = "earning", "Earning"
        DEDUCTION = "deduction", "Deduction"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="adhoc_transactions")
    cycle = models.ForeignKey(PayrollCycle, on_delete=models.CASCADE, related_name="adhoc_transactions")
    name = models.CharField(max_length=80)
    kind = models.CharField(max_length=20, choices=Kind.choices)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    comment = models.CharField(max_length=240, blank=True)


class Payslip(TimeStamped):
    class Kind(models.TextChoices):
        SALARY = "salary", "Salary"
        SETTLEMENT = "settlement", "Full and final"

    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        FINALIZED = "finalized", "Finalized"
        HOLD_PAYOUT = "hold_payout", "Payout on hold"
        ALREADY_PAID = "already_paid", "Paid outside"
        VOID = "void", "Void"
        HOLD_PROCESSING = "hold_processing", "Processing on hold"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="payslips")
    cycle = models.ForeignKey(PayrollCycle, on_delete=models.CASCADE, related_name="payslips")
    kind = models.CharField(max_length=20, choices=Kind.choices, default=Kind.SALARY)
    status = models.CharField(max_length=24, choices=Status.choices, default=Status.FINALIZED)
    working_days = models.PositiveSmallIntegerField(default=0)
    lop_days = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    gross_earnings = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    total_deductions = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    net_pay = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    employer_contributions = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["employee", "cycle", "kind"], name="uniq_payslip")
        ]
        ordering = ["-cycle__year", "-cycle__month"]


class PayslipLine(models.Model):
    payslip = models.ForeignKey(Payslip, on_delete=models.CASCADE, related_name="lines")
    component = models.ForeignKey(SalaryComponent, null=True, blank=True, on_delete=models.PROTECT)
    name = models.CharField(max_length=80)
    kind = models.CharField(max_length=20)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order", "id"]


class Settlement(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        FINALIZED = "finalized", "Finalized"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="settlements")
    resignation = models.ForeignKey(
        "people.Resignation", null=True, blank=True, on_delete=models.SET_NULL, related_name="settlements"
    )
    cycle = models.ForeignKey(PayrollCycle, null=True, blank=True, on_delete=models.SET_NULL, related_name="settlements")
    unpaid_salary = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    leave_encashment = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    other_earnings = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    deductions = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    net = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    notes = models.TextField(blank=True)


class SlipRelease(TimeStamped):
    """Original salary slip created by approving the mock or by a payroll upload."""

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="slip_releases")
    year = models.PositiveSmallIntegerField()
    month = models.PositiveSmallIntegerField()
    approved_from_mock = models.BooleanField(default=False)
    file = models.FileField(upload_to="payslips/", blank=True)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="uploaded_slips"
    )

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "year", "month"], name="uniq_slip_release")]
        ordering = ["-year", "-month"]


class Form16Release(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="form16_releases")
    fiscal_year = models.CharField(max_length=9)
    file = models.FileField(upload_to="form16/", blank=True)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="uploaded_form16"
    )

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "fiscal_year"], name="uniq_form16_release")]
        ordering = ["-fiscal_year"]


class TaxDeclaration(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="tax_declarations")
    fiscal_year = models.CharField(max_length=9)
    section = models.CharField(max_length=40)
    amount_declared = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    proof_submitted = models.PositiveSmallIntegerField(default=0)
    amount_rejected = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    amount_accepted = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "fiscal_year", "section"], name="uniq_tax_declaration")]
        ordering = ["section"]


class PreviousIncome(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="previous_incomes")
    fiscal_year = models.CharField(max_length=9)
    month = models.PositiveSmallIntegerField()
    gross = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    basic = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    hra = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    employee_pf = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    esi = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    professional_tax = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    income_tax = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "fiscal_year", "month"], name="uniq_previous_income")]
        ordering = ["month"]


class ComponentClaim(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        PAST = "past", "Past"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="component_claims")
    fiscal_year = models.CharField(max_length=9)
    name = models.CharField(max_length=80)
    component_type = models.CharField(max_length=80)
    annual_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    accrued = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    claimed = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    note = models.CharField(max_length=240, blank=True)
    claimed_on = models.DateField(null=True, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)

    class Meta:
        ordering = ["-claimed_on", "-id"]

    @property
    def remaining(self):
        return self.annual_amount - self.claimed


class HouseResidence(TimeStamped):
    class Kind(models.TextChoices):
        RENTED = "rented", "Rented"
        OWNED = "owned", "Owned"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="house_residences")
    fiscal_year = models.CharField(max_length=9)
    kind = models.CharField(max_length=20, choices=Kind.choices)
    address_line = models.CharField(max_length=160)
    city = models.CharField(max_length=80, blank=True)
    annual_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    holder_name = models.CharField(max_length=80, blank=True)

    class Meta:
        ordering = ["kind", "id"]


class OtherSourceIncome(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="other_source_incomes")
    fiscal_year = models.CharField(max_length=9)
    particulars = models.CharField(max_length=120)
    amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    tds_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    class Meta:
        ordering = ["id"]
