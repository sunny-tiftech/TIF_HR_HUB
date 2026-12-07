from decimal import Decimal

from django.db import transaction
from django.utils import timezone

from apps.core.money import money
from apps.expenses.models import ExpenseClaim
from apps.payroll.models import (
    AdhocTransaction,
    BonusPayout,
    EmployeeSalary,
    EmployeeSalaryLine,
    IncomeTaxSlab,
    Loan,
    LoanInstallment,
    PayrollInput,
    Payslip,
    SalaryRevision,
    PayslipLine,
    ProfessionalTaxSlab,
    SalaryComponent,
    StatutoryConfig,
)


SALARY_BREAKDOWN = (
    ("basic", "Basic", Decimal("50.00")),
    ("hra", "HRA", Decimal("25.00")),
    ("medical", "Medical Allowance", Decimal("4.80")),
    ("conveyance", "Conveyance Allowance", Decimal("3.20")),
    ("special", "Other Allowance", Decimal("17.00")),
)


def split_ctc(annual_ctc):
    """Split annual CTC into the monthly earnings shown on the payslip."""
    monthly = money(Decimal(annual_ctc) / Decimal(12))
    parts = {"monthly_ctc": monthly, "gross": monthly}
    allocated = Decimal("0.00")
    items = list(SALARY_BREAKDOWN)
    for index, (code, _name, percent) in enumerate(items):
        if index == len(items) - 1:
            amount = money(monthly - allocated)
        else:
            amount = money(monthly * percent / Decimal("100"))
            allocated += amount
        parts[code] = amount
    return parts


def _statutory():
    config = StatutoryConfig.objects.order_by("-id").first()
    if config:
        return config
    return StatutoryConfig(
        pf_employee_percent=Decimal("12"),
        pf_wage_ceiling=Decimal("15000"),
        esi_employee_percent=Decimal("0.75"),
        esi_employer_percent=Decimal("3.25"),
        esi_wage_ceiling=Decimal("21000"),
        tax_cess_percent=Decimal("4"),
        standard_deduction=Decimal("75000"),
        fiscal_year="2026-27",
    )


def professional_tax(state, gross):
    slab = (
        ProfessionalTaxSlab.objects.filter(state=state, min_gross__lte=gross, max_gross__gte=gross)
        .order_by("min_gross")
        .first()
    )
    if slab:
        return money(slab.monthly_tax)
    if gross <= 15000:
        return Decimal("0.00")
    if gross <= 20000:
        return Decimal("150.00")
    return Decimal("200.00")


def tax_computation(taxable_annual, fiscal_year):
    slabs = list(IncomeTaxSlab.objects.filter(fiscal_year=fiscal_year, regime="new").order_by("sort_order", "upto_amount"))
    if not slabs:
        slabs_data = [
            (Decimal("400000"), Decimal("0")),
            (Decimal("800000"), Decimal("5")),
            (Decimal("1200000"), Decimal("10")),
            (Decimal("1600000"), Decimal("15")),
            (Decimal("2000000"), Decimal("20")),
            (Decimal("2400000"), Decimal("25")),
            (Decimal("999999999"), Decimal("30")),
        ]
    else:
        slabs_data = [(s.upto_amount, s.rate_percent) for s in slabs]
    tax = Decimal("0")
    previous = Decimal("0")
    remaining = max(Decimal(taxable_annual), Decimal("0"))
    bands = []
    for cap, rate in slabs_data:
        band = min(remaining, cap - previous)
        if band > 0:
            amount = band * rate / Decimal("100")
            tax += amount
            start = previous
            end = previous + band
            if rate == 0:
                label = f"0% tax on income up to {money(end)}"
            else:
                label = f"{rate}% tax on income from {money(start + 1)} to {money(end)}"
            bands.append({"label": label, "amount": money(amount)})
            remaining -= band
        previous = cap
        if remaining <= 0:
            break
    config = _statutory()
    cess = tax * config.tax_cess_percent / Decimal("100")
    return {
        "bands": bands,
        "gross_tax": money(tax),
        "cess_rate": config.tax_cess_percent,
        "cess": money(cess),
        "total": money(tax + cess),
    }


def annual_income_tax(taxable_annual, fiscal_year):
    return tax_computation(taxable_annual, fiscal_year)["total"]


def compute_pay(employee, cycle, payroll_input, salary=None):
    salary = salary or (
        EmployeeSalary.objects.filter(employee=employee, is_current=True)
        .prefetch_related("lines__component")
        .first()
    )
    config = _statutory()
    lines = []
    if salary is None:
        return {
            "lines": [],
            "gross": Decimal("0.00"),
            "deductions": Decimal("0.00"),
            "employer": Decimal("0.00"),
            "net": Decimal("0.00"),
            "working_days": cycle.working_days,
            "lop_days": payroll_input.lop_days,
        }
    working = Decimal(cycle.working_days or 0)
    lop = Decimal(payroll_input.lop_days or 0) - Decimal(payroll_input.lop_reversal_days or 0)
    if lop < 0:
        lop = Decimal("0")
    factor = Decimal("0")
    if working:
        factor = (working - lop) / working
    if factor < 0:
        factor = Decimal("0")
    if factor > 1:
        factor = Decimal("1")

    earned = {}
    gross = Decimal("0.00")
    for line in salary.lines.all():
        if line.component.kind != SalaryComponent.Kind.EARNING:
            continue
        amount = money(Decimal(line.monthly_amount) * factor)
        earned[line.component.code] = amount
        gross += amount
        lines.append(
            {
                "component": line.component,
                "name": line.component.name,
                "kind": line.component.kind,
                "amount": amount,
                "sort_order": line.sort_order,
            }
        )

    basic = earned.get("basic", Decimal("0.00"))
    pf_base = min(money(basic), money(config.pf_wage_ceiling))
    pf_ee = money(pf_base * Decimal(config.pf_employee_percent) / Decimal("100")) if pf_base else Decimal("0.00")
    pf_er = pf_ee
    esi_ee = Decimal("0.00")
    esi_er = Decimal("0.00")
    full_gross = sum(
        (
            money(line.monthly_amount)
            for line in salary.lines.all()
            if line.component.kind == SalaryComponent.Kind.EARNING
        ),
        Decimal("0"),
    )
    if full_gross <= config.esi_wage_ceiling and gross:
        esi_ee = money(gross * Decimal(config.esi_employee_percent) / Decimal("100"))
        esi_er = money(gross * Decimal(config.esi_employer_percent) / Decimal("100"))
    state = salary.pay_group.state_for_pt
    pt = professional_tax(state, gross) if gross else Decimal("0.00")

    monthly_taxable = gross - pt
    annual_taxable = money(monthly_taxable * 12) - Decimal(config.standard_deduction)
    if annual_taxable < 0:
        annual_taxable = Decimal("0")
    tds = money(annual_income_tax(annual_taxable, config.fiscal_year) / Decimal(12))

    bonus = money(
        sum(
            (
                b.amount
                for b in BonusPayout.objects.filter(
                    employee=employee, cycle=cycle, status=BonusPayout.Status.PAY
                )
            ),
            Decimal("0"),
        )
    )
    if bonus:
        lines.append({"component": _component("bonus"), "name": "Bonus", "kind": "earning", "amount": bonus, "sort_order": 40})
    overtime = money(payroll_input.overtime_amount or 0)
    if overtime:
        lines.append(
            {"component": _component("overtime"), "name": "Overtime", "kind": "earning", "amount": overtime, "sort_order": 41}
        )
    reimbursements = money(
        sum(
            (
                claim.total_amount
                for claim in ExpenseClaim.objects.filter(
                    employee=employee, pay_cycle=cycle, status=ExpenseClaim.Status.APPROVED
                )
            ),
            Decimal("0"),
        )
    )
    if reimbursements:
        lines.append(
            {
                "component": _component("reimburse"),
                "name": "Reimbursements",
                "kind": "reimbursement",
                "amount": reimbursements,
                "sort_order": 42,
            }
        )
    adhoc_earn = Decimal("0")
    adhoc_ded = Decimal("0")
    for item in AdhocTransaction.objects.filter(employee=employee, cycle=cycle):
        if item.kind == AdhocTransaction.Kind.EARNING:
            adhoc_earn += item.amount
            lines.append({"component": None, "name": item.name, "kind": "earning", "amount": money(item.amount), "sort_order": 50})
        else:
            adhoc_ded += item.amount
            lines.append({"component": None, "name": item.name, "kind": "deduction", "amount": money(item.amount), "sort_order": 80})

    loan_emi = Decimal("0")
    for loan in Loan.objects.filter(employee=employee, status=Loan.Status.ACTIVE, outstanding__gt=0):
        installment = min(money(loan.emi_amount), money(loan.outstanding))
        loan_emi += installment
    if loan_emi:
        lines.append({"component": _component("loan"), "name": "Loan EMI", "kind": "deduction", "amount": money(loan_emi), "sort_order": 81})

    def add_ded(code, name, amount, order):
        if amount:
            lines.append({"component": _component(code), "name": name, "kind": "deduction", "amount": money(amount), "sort_order": order})

    def add_er(code, name, amount, order):
        if amount:
            lines.append(
                {"component": _component(code), "name": name, "kind": "employer", "amount": money(amount), "sort_order": order}
            )

    add_ded("pf_ee", "Provident fund (employee)", pf_ee, 70)
    add_ded("esi_ee", "ESI (employee)", esi_ee, 71)
    add_ded("pt", "Professional tax", pt, 72)
    add_ded("tds", "Tax deducted at source", tds, 73)
    add_er("pf_er", "Provident fund (employer)", pf_er, 90)
    add_er("esi_er", "ESI (employer)", esi_er, 91)

    earnings = gross + bonus + overtime + reimbursements + money(adhoc_earn)
    deductions = money(pf_ee + esi_ee + pt + tds + loan_emi + adhoc_ded)
    employer = money(pf_er + esi_er)
    net = money(earnings - deductions)
    return {
        "lines": lines,
        "gross": money(earnings),
        "deductions": deductions,
        "employer": employer,
        "net": net,
        "working_days": cycle.working_days,
        "lop_days": lop,
    }


def _component(code):
    return SalaryComponent.objects.filter(code=code).first()


@transaction.atomic
def finalize_cycle(cycle, user):
    if cycle.status == "finalized":
        raise ValueError("This payroll cycle is already finalized.")
    from apps.payroll.models import Settlement

    for payroll_input in cycle.inputs.select_related("employee"):
        employee = payroll_input.employee
        status = Payslip.Status.FINALIZED
        if payroll_input.pay_action == PayrollInput.PayAction.HOLD_PROCESSING:
            status = Payslip.Status.HOLD_PROCESSING
        elif payroll_input.pay_action == PayrollInput.PayAction.VOID:
            status = Payslip.Status.VOID
        elif payroll_input.pay_action == PayrollInput.PayAction.HOLD_PAYOUT:
            status = Payslip.Status.HOLD_PAYOUT
        elif payroll_input.pay_action == PayrollInput.PayAction.ALREADY_PAID:
            status = Payslip.Status.ALREADY_PAID
        if status in (Payslip.Status.HOLD_PROCESSING, Payslip.Status.VOID):
            result = {
                "lines": [],
                "gross": Decimal("0"),
                "deductions": Decimal("0"),
                "employer": Decimal("0"),
                "net": Decimal("0"),
                "working_days": cycle.working_days,
                "lop_days": payroll_input.lop_days,
            }
        else:
            result = compute_pay(employee, cycle, payroll_input)
        payslip, _ = Payslip.objects.update_or_create(
            employee=employee,
            cycle=cycle,
            kind=Payslip.Kind.SALARY,
            defaults={
                "status": status,
                "working_days": result["working_days"],
                "lop_days": result["lop_days"],
                "gross_earnings": result["gross"],
                "total_deductions": result["deductions"],
                "net_pay": result["net"],
                "employer_contributions": result["employer"],
            },
        )
        payslip.lines.all().delete()
        PayslipLine.objects.bulk_create(
            [
                PayslipLine(
                    payslip=payslip,
                    component=line["component"],
                    name=line["name"],
                    kind=line["kind"],
                    amount=line["amount"],
                    sort_order=line["sort_order"],
                )
                for line in result["lines"]
            ]
        )
        if status == Payslip.Status.FINALIZED:
            for loan in Loan.objects.filter(employee=employee, status=Loan.Status.ACTIVE, outstanding__gt=0):
                installment = min(money(loan.emi_amount), money(loan.outstanding))
                if not installment:
                    continue
                loan.outstanding = money(loan.outstanding - installment)
                if loan.outstanding <= 0:
                    loan.outstanding = Decimal("0")
                    loan.status = Loan.Status.CLOSED
                loan.save(update_fields=["outstanding", "status", "updated_at"])
                LoanInstallment.objects.get_or_create(
                    loan=loan,
                    cycle=cycle,
                    defaults={"amount": installment, "paid_on": cycle.end_date},
                )
    ExpenseClaim.objects.filter(pay_cycle=cycle, status=ExpenseClaim.Status.APPROVED).update(
        status=ExpenseClaim.Status.PAID
    )
    BonusPayout.objects.filter(cycle=cycle, status=BonusPayout.Status.PAY).update(status=BonusPayout.Status.PAY)
    for settlement in Settlement.objects.filter(cycle=cycle, status="pending"):
        settlement.status = "finalized"
        settlement.net = money(
            settlement.unpaid_salary + settlement.leave_encashment + settlement.other_earnings - settlement.deductions
        )
        settlement.save(update_fields=["status", "net", "updated_at"])
    cycle.status = "finalized"
    cycle.finalized_at = timezone.now()
    cycle.finalized_by = user
    cycle.save(update_fields=["status", "finalized_at", "finalized_by", "updated_at"])
    return cycle


def sync_released_salary(employee):
    """A released revision should be the salary people see, from its own effective date."""
    revision = (
        SalaryRevision.objects.filter(employee=employee, status=SalaryRevision.Status.RELEASED)
        .order_by("-effective_from", "-id")
        .first()
    )
    if revision is None:
        return None
    current = EmployeeSalary.objects.filter(employee=employee, is_current=True).first()
    if current is None:
        return None
    if current.annual_ctc == revision.new_ctc and current.effective_from == revision.effective_from:
        return current
    return assign_salary(employee, current.structure, current.pay_group, revision.new_ctc, revision.effective_from)


def assign_salary(employee, structure, pay_group, annual_ctc, effective_from):
    parts = split_ctc(annual_ctc)
    current = EmployeeSalary.objects.filter(employee=employee, is_current=True).first()
    if current:
        current.is_current = False
        current.effective_to = effective_from
        current.save(update_fields=["is_current", "effective_to", "updated_at"])
    salary = EmployeeSalary.objects.create(
        employee=employee,
        structure=structure,
        pay_group=pay_group,
        annual_ctc=money(annual_ctc),
        effective_from=effective_from,
        is_current=True,
    )
    codes = [(code, parts[code], order) for order, (code, _name, _percent) in enumerate(SALARY_BREAKDOWN, start=1)]
    for code, amount, order in codes:
        component = SalaryComponent.objects.get(code=code)
        EmployeeSalaryLine.objects.create(salary=salary, component=component, monthly_amount=amount, sort_order=order)
    return salary
