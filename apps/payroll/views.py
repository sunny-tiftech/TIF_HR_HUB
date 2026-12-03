import calendar
from datetime import date

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db.models import Q
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.views.decorators.http import require_POST

from apps.core.access import require
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.expenses.models import ExpenseClaim
from apps.payroll.models import (
    AdhocTransaction,
    BonusPayout,
    EmployeeSalary,
    IncomeTaxSlab,
    Loan,
    PayGroup,
    PayrollCycle,
    PayrollInput,
    Payslip,
    ProfessionalTaxSlab,
    SalaryComponent,
    SalaryRevision,
    SalaryStructure,
    SalaryStructureLine,
    Settlement,
    StatutoryConfig,
)
from apps.organization.models import Company
from apps.payroll.my_pay import _slip_document
from apps.payroll.services import assign_salary, finalize_cycle
from apps.people.models import Employee, EmployeePersonal, Resignation

STEPS = [
    ("leave", "Leave & attendance"),
    ("movements", "Joinees & exits"),
    ("bonuses", "Bonus, revisions & OT"),
    ("reimbursements", "Reimbursements"),
    ("holds", "Holds"),
    ("review", "Review & finalize"),
]


def _money_row(employee, *cells):
    return {"cells": [plain(employee.full_name, reverse("people:employee", args=[employee.employee_code])), *cells]}


@login_required
def run(request):
    require(request, "payroll.view")
    rows = []
    for cycle in PayrollCycle.objects.select_related("pay_group"):
        rows.append({"cells": [
            plain(cycle.label, reverse("payroll:cycle", args=[cycle.pk])),
            plain(cycle.pay_group.name),
            plain(cycle.working_days),
            plain(dmy(cycle.start_date)),
            plain(dmy(cycle.end_date)),
            status(cycle.status),
        ]})
    return render_module(request, title="Run payroll", nav="payroll", crumbs=["Payroll", "Run payroll"], columns=["Month", "Pay group", "Working days", "From", "To", "Status"], rows=rows, intro="Months in the financial year. Open the current month to walk the payroll steps.")


@login_required
def cycle(request, pk):
    require(request, "payroll.view")
    cycle = get_object_or_404(PayrollCycle.objects.select_related("pay_group"), pk=pk)
    step = request.GET.get("step", cycle.current_step or "leave")
    section = request.GET.get("section", "applied")
    if step not in dict(STEPS):
        step = "leave"
    inputs = cycle.inputs.select_related("employee", "employee__department")
    context = {
        "page_title": cycle.label,
        "cycle": cycle,
        "steps": STEPS,
        "step": step,
        "section": section,
        "inputs": inputs,
        "crumbs": ["Payroll", "Run payroll", cycle.label],
        "can_run": request.user.is_superuser or __import__("apps.core.access", fromlist=["has_perm"]).has_perm(request.user, "payroll.run"),
    }
    if step == "leave":
        context["leaves"] = __import__("apps.leave.models", fromlist=["LeaveRequest"]).LeaveRequest.objects.filter(
            start_date__lte=cycle.end_date, end_date__gte=cycle.start_date
        ).select_related("employee", "leave_type")
        context["missing"] = inputs.filter(employee__attendance_days__work_date__gte=cycle.start_date, employee__attendance_days__work_date__lte=cycle.end_date, employee__attendance_days__status="absent").distinct()
    elif step == "movements":
        context["joinees"] = Employee.objects.filter(date_of_joining__gte=cycle.start_date, date_of_joining__lte=cycle.end_date)
        context["exits"] = Resignation.objects.filter(Q(requested_last_day__range=(cycle.start_date, cycle.end_date)) | Q(status="approved"))
        context["settlements"] = cycle.settlements.select_related("employee")
    elif step == "bonuses":
        context["bonuses"] = cycle.bonuses.select_related("employee") | BonusPayout.objects.filter(cycle__isnull=True, status=BonusPayout.Status.DUE).select_related("employee")
        context["revisions"] = SalaryRevision.objects.filter(Q(cycle=cycle) | Q(effective_from__range=(cycle.start_date, cycle.end_date))).select_related("employee").distinct()
        context["overtime"] = __import__("apps.attendance.models", fromlist=["OvertimeRequest"]).OvertimeRequest.objects.filter(work_date__range=(cycle.start_date, cycle.end_date), status="approved").select_related("employee")
    elif step == "reimbursements":
        context["claims"] = ExpenseClaim.objects.filter(status__in=["approved", "pending", "paid"], submitted_on__lte=cycle.end_date).select_related("employee")
        context["adhoc"] = cycle.adhoc_transactions.select_related("employee")
    elif step == "review":
        context["preview"] = inputs
    return render(request, "payroll/cycle.html", context)


@login_required
@require_POST
def cycle_action(request, pk):
    require(request, "payroll.run")
    cycle = get_object_or_404(PayrollCycle, pk=pk)
    op = request.POST.get("op")
    if cycle.status == "finalized" and op != "noop":
        messages.error(request, "This month is already finalized.")
        return redirect("payroll:cycle", pk=pk)
    if op == "input":
        item = get_object_or_404(PayrollInput, pk=request.POST.get("input"), cycle=cycle)
        if "lop_days" in request.POST:
            item.lop_days = request.POST.get("lop_days") or 0
        if "lop_reversal_days" in request.POST:
            item.lop_reversal_days = request.POST.get("lop_reversal_days") or 0
        if "pay_action" in request.POST:
            item.pay_action = request.POST.get("pay_action")
        if "comment" in request.POST:
            item.comment = request.POST.get("comment", "")
        if "overtime_amount" in request.POST:
            item.overtime_amount = request.POST.get("overtime_amount") or 0
        item.save()
        messages.success(request, f"Updated {item.employee.full_name}.")
    elif op == "bonus":
        bonus = get_object_or_404(BonusPayout, pk=request.POST.get("bonus"))
        bonus.status = request.POST.get("status", bonus.status)
        bonus.cycle = cycle
        bonus.comment = request.POST.get("comment", bonus.comment)
        bonus.save()
        messages.success(request, "Bonus updated.")
    elif op == "revision":
        revision = get_object_or_404(SalaryRevision, pk=request.POST.get("revision"))
        if request.POST.get("status") == "released" and revision.status != SalaryRevision.Status.RELEASED:
            current = revision.employee.salaries.filter(is_current=True).first()
            if current:
                assign_salary(revision.employee, current.structure, current.pay_group, revision.new_ctc, revision.effective_from)
            revision.status = SalaryRevision.Status.RELEASED
        else:
            revision.status = SalaryRevision.Status.HELD
        revision.comment = request.POST.get("comment", "")
        revision.save()
        messages.success(request, "Revision updated.")
    elif op == "claim":
        claim = get_object_or_404(ExpenseClaim, pk=request.POST.get("claim"))
        if claim.status == ExpenseClaim.Status.APPROVED:
            claim.pay_cycle = cycle
            claim.save(update_fields=["pay_cycle", "updated_at"])
            messages.success(request, "Claim queued into this payroll.")
    elif op == "finalize":
        try:
            finalize_cycle(cycle, request.user)
            messages.success(request, f"{cycle.label} payroll is finalized. Payslips are visible to employees.")
        except ValueError as exc:
            messages.error(request, str(exc))
        return redirect("payroll:cycle", pk=pk)
    elif op == "step":
        cycle.current_step = request.POST.get("step", cycle.current_step)
        cycle.save(update_fields=["current_step", "updated_at"])
    step = request.POST.get("step", "leave")
    section = request.POST.get("section", "")
    url = reverse("payroll:cycle", args=[pk]) + f"?step={step}"
    if section:
        url += f"&section={section}"
    return redirect(url)


@login_required
def groups(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(g.name), plain(g.state_for_pt), plain(g.fixed_working_days or "Calendar"), status("active" if g.is_default else "draft")]} for g in PayGroup.objects.all()]
    return render_module(request, title="Pay groups", nav="payroll", crumbs=["Payroll", "Pay groups"], columns=["Group", "PT state", "Working days", "Default"], rows=rows, intro="Pay groups decide the professional-tax state and the default day count.")


@login_required
def components(request):
    require(request, "payroll.view")
    shares = {
        line.component_id: line.percent_of_ctc
        for line in SalaryStructureLine.objects.filter(percent_of_ctc__isnull=False)
    }
    rows = []
    for component in SalaryComponent.objects.all():
        share = shares.get(component.pk)
        rows.append({"cells": [
            plain(component.name),
            plain(component.code),
            plain(component.get_kind_display()),
            plain(f"{share}%" if share is not None else "—"),
            status("taxable" if component.is_taxable else "exempt"),
        ]})
    return render_module(
        request,
        title="Salary components",
        nav="payroll",
        crumbs=["Payroll", "Components"],
        columns=["Component", "Code", "Kind", "Share of salary", "Tax"],
        rows=rows,
        intro="The same earnings as the salary breakup and payslip. Income tax is the only deduction.",
    )


@login_required
def structures(request):
    require(request, "payroll.view")
    rows = []
    for item in SalaryStructure.objects.prefetch_related("lines__component"):
        parts = ", ".join(
            f"{line.component.name} {line.percent_of_ctc}%" if line.percent_of_ctc is not None else line.component.name
            for line in item.lines.all()
        ) or "Amount split at assignment"
        rows.append({"cells": [plain(item.name), plain(item.description), plain(parts), status("active" if item.is_active else "closed")]})
    return render_module(request, title="Salary structures", nav="payroll", crumbs=["Payroll", "Structures"], columns=["Structure", "Description", "Components", "Status"], rows=rows, intro="Standard CTC uses the same earnings split as the salary breakup and the payslip.")


@login_required
def salaries(request):
    require(request, "payroll.view")
    rows = []
    for salary in EmployeeSalary.objects.filter(is_current=True).select_related("employee", "structure", "pay_group").prefetch_related("lines"):
        gross = sum((line.monthly_amount for line in salary.lines.all() if line.component.kind == "earning"), 0)
        rows.append({"cells": [plain(salary.employee.full_name, reverse("people:employee", args=[salary.employee.employee_code])), plain(salary.structure.name), plain(inr(salary.annual_ctc)), plain(inr(gross)), plain(dmy(salary.effective_from))]})
    return render_module(request, title="Employee salaries", nav="payroll", crumbs=["Payroll", "Salaries"], columns=["Employee", "Structure", "Annual CTC", "Monthly gross", "Effective"], rows=rows, intro="Current salary assignment for each employee.")


@login_required
def bonuses(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(b.employee.full_name), plain(b.bonus_type), plain(inr(b.amount)), plain(b.cycle.label if b.cycle else "Unassigned"), status(b.status)]} for b in BonusPayout.objects.select_related("employee", "cycle")]
    return render_module(request, title="Bonuses", nav="payroll", crumbs=["Payroll", "Bonuses"], columns=["Employee", "Type", "Amount", "Cycle", "Status"], rows=rows, intro="Bonus payouts that can be paid, held, or voided inside a payroll run.")


@login_required
def revisions(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(r.employee.full_name), plain(inr(r.old_ctc)), plain(inr(r.new_ctc)), plain(f"{r.change_percent:.1f}%"), plain(dmy(r.effective_from)), status(r.status), plain(r.reason)]} for r in SalaryRevision.objects.select_related("employee")]
    return render_module(request, title="Salary revisions", nav="payroll", crumbs=["Payroll", "Revisions"], columns=["Employee", "Old CTC", "New CTC", "Change", "Effective", "Status", "Reason"], rows=rows, intro="Held revisions are not in the salary lines until payroll releases them.")


@login_required
def loans(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(l.employee.full_name), plain(l.purpose), plain(inr(l.principal)), plain(inr(l.emi_amount)), plain(inr(l.outstanding)), plain(l.tenure_months), status(l.status)]} for l in Loan.objects.select_related("employee")]
    return render_module(request, title="Loans and advances", nav="payroll", crumbs=["Payroll", "Loans"], columns=["Employee", "Purpose", "Principal", "EMI", "Outstanding", "Tenure", "Status"], rows=rows, intro="Active loans deduct an EMI when payroll is finalized, and the outstanding balance drops.")


@login_required
def adhoc(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(a.employee.full_name), plain(a.cycle.label), plain(a.name), plain(a.get_kind_display()), plain(inr(a.amount)), plain(a.comment)]} for a in AdhocTransaction.objects.select_related("employee", "cycle")]
    return render_module(request, title="Adhoc payments", nav="payroll", crumbs=["Payroll", "Adhoc"], columns=["Employee", "Cycle", "Name", "Kind", "Amount", "Comment"], rows=rows, intro="One-off earnings and deductions attached to a single pay cycle.")


@login_required
def payslips(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(p.employee.full_name), plain(p.cycle.label, reverse("payroll:payslip", args=[p.pk])), plain(p.get_kind_display()), plain(inr(p.gross_earnings)), plain(inr(p.total_deductions)), plain(inr(p.net_pay)), status(p.status)]} for p in Payslip.objects.select_related("employee", "cycle")]
    return render_module(request, title="Payslips", nav="payroll", crumbs=["Payroll", "Payslips"], columns=["Employee", "Month", "Kind", "Gross", "Deductions", "Net", "Status"], rows=rows, intro="Finalized payslips. Employees see their own under Me → Finances.")


@login_required
def payslip_detail(request, pk):
    from apps.core.access import current_employee, has_perm

    record = get_object_or_404(Payslip.objects.select_related("employee", "cycle"), pk=pk)
    me = current_employee(request.user)
    if not (has_perm(request.user, "payroll.view") or (me and me.id == record.employee_id)):
        require(request, "payroll.view")
    person = record.employee
    year, month = record.cycle.year, record.cycle.month
    back = reverse("payroll:payslips") if has_perm(request.user, "payroll.view") else f"{reverse('me:finances')}?tab=payslips"
    return render(request, "payroll/slip.html", {
        "page_title": f"Payslip {calendar.month_abbr[month]} {year}",
        "person": person,
        "company": Company.objects.first(),
        "bank": person.bank_accounts.order_by("-is_primary").first(),
        "personal": EmployeePersonal.objects.filter(employee=person).first(),
        "year": year,
        "month": month,
        "month_name": calendar.month_abbr[month],
        "edition": "original" if record.status == "finalized" else "mock",
        "slip": _slip_document(person, year, month),
        "back": back,
        "crumbs": ["Payroll", "Payslip"],
    })


@login_required
def settlements(request):
    require(request, "payroll.view")
    rows = [{"cells": [plain(s.employee.full_name), plain(s.cycle.label if s.cycle else "—"), plain(inr(s.unpaid_salary)), plain(inr(s.leave_encashment)), plain(inr(s.deductions)), plain(inr(s.net)), status(s.status)]} for s in Settlement.objects.select_related("employee", "cycle")]
    return render_module(request, title="Full and final", nav="payroll", crumbs=["Payroll", "Full & final"], columns=["Employee", "Cycle", "Unpaid salary", "Leave encashment", "Deductions", "Net", "Status"], rows=rows, intro="Settlements for people who have exited. Finalizing the linked payroll month closes them.")


@login_required
def statutory(request):
    require(request, "payroll.view")
    config = StatutoryConfig.objects.first()
    slabs = ProfessionalTaxSlab.objects.all()
    tax = IncomeTaxSlab.objects.all()
    return render(request, "payroll/statutory.html", {"page_title": "Statutory", "config": config, "slabs": slabs, "tax_slabs": tax, "crumbs": ["Payroll", "Statutory"]})
