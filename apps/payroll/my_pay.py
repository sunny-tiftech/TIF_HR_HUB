import calendar
from datetime import date
from decimal import Decimal

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.shortcuts import redirect, render
from django.urls import reverse

from apps.core.access import current_employee, has_perm
from apps.core.money import inr, money
from apps.organization.models import Company
from apps.payroll.declarations import DECLARATION_TABS, GROUP_LIMIT, ITEM_BY_CODE, items_for
from apps.payroll.models import (
    ComponentClaim,
    EmployeeSalary,
    Form16Release,
    HouseResidence,
    OtherSourceIncome,
    PayrollCycle,
    Payslip,
    PreviousIncome,
    SalaryRevision,
    SlipRelease,
    TaxDeclaration,
)
from apps.payroll.services import SALARY_BREAKDOWN, _statutory, tax_computation
from apps.people.models import Employee, EmployeeAddress, EmployeePersonal

SECTIONS = [
    ("80c", "1.5 Lac Deductions"),
    ("other", "Other Deductions"),
    ("allowance", "Tax Saving Allowances"),
    ("house", "House Property"),
    ("other_income", "Income from Other Sources"),
]
PAY_TABS = [
    ("salary", "My Salary"),
    ("payslips", "Payslips"),
    ("income-tax", "Income Tax"),
    ("claims", "Component Claim"),
]
TAX_TABS = [
    ("declaration", "Declaration"),
    ("previous", "Previous Income"),
    ("forms", "Forms"),
]
INCOME_FIELDS = ["gross", "basic", "hra", "employee_pf", "esi", "professional_tax", "income_tax"]
EARNING_BREAKDOWN = tuple((name, percent) for _code, name, percent in SALARY_BREAKDOWN)


def fiscal_label(day):
    year = day.year if day.month >= 4 else day.year - 1
    return f"{year}-{str(year + 1)[-2:]}"


def fiscal_years(today):
    start = int(fiscal_label(today)[:4])
    return [f"{year}-{str(year + 1)[-2:]}" for year in range(start, start - 3, -1)]


def previous_fiscal(today):
    start = int(fiscal_label(today)[:4]) - 1
    return f"{start}-{str(start + 1)[-2:]}"


def fy_months(label):
    start = int(label[:4])
    rows = []
    for offset in range(12):
        month = ((3 + offset) % 12) + 1
        year = start if month >= 4 else start + 1
        rows.append({"year": year, "month": month, "label": f"{calendar.month_name[month]} {year}"})
    return rows


def _plain(value):
    text = inr(value)
    return text[1:] if text.startswith("₹") else text


def _words(amount):
    ones = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"]
    tens = ["", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"]

    def two(number):
        if number < 20:
            return ones[number]
        ten, rest = divmod(number, 10)
        return tens[ten] if not rest else f"{tens[ten]}-{ones[rest].lower()}"

    def under_thousand(number):
        hundred, rest = divmod(number, 100)
        parts = []
        if hundred:
            parts.append(f"{ones[hundred]} Hundred")
        if rest:
            parts.append(two(rest))
        return " ".join(parts)

    number = int(money(amount))
    if number == 0:
        return "Zero Rupees only"
    chunks = []
    crore, number = divmod(number, 10000000)
    lakh, number = divmod(number, 100000)
    thousand, number = divmod(number, 1000)
    if crore:
        chunks.append(f"{under_thousand(crore)} {'Crore' if crore == 1 else 'Crores'}")
    if lakh:
        chunks.append(f"{under_thousand(lakh)} {'Lakh' if lakh == 1 else 'Lakhs'}")
    if thousand:
        chunks.append(f"{under_thousand(thousand)} Thousand")
    if number:
        chunks.append(under_thousand(number))
    return f"{' '.join(chunks)} Rupees only"


def _day_text(value, whole=False):
    number = Decimal(value or 0)
    if whole and number == number.to_integral():
        return str(int(number))
    return f"{number:.1f}"


def _final_release(employee, year, month):
    release = SlipRelease.objects.filter(employee=employee, year=year, month=month).first()
    if release and (release.file or release.approved_from_mock):
        return release
    return None


def mock_ready(year, month, today):
    if month == 12:
        opened = date(year + 1, 1, 1)
    else:
        opened = date(year, month + 1, 1)
    return today >= opened


def form16_ready(label, today):
    return today >= date(int(label[:4]) + 1, 5, 1)


def _person(request):
    panel = has_perm(request.user, "payroll.run") or request.user.is_superuser
    code = (request.POST.get("employee") or request.GET.get("employee") or "").strip()
    if panel and code:
        chosen = Employee.objects.filter(employee_code=code).select_related("department", "designation", "location").first()
        if chosen:
            return chosen, True
    return current_employee(request.user), panel


def _keep(request, person):
    if has_perm(request.user, "payroll.run") or request.user.is_superuser:
        me = current_employee(request.user)
        if me is None or me.pk != person.pk:
            return f"&employee={person.employee_code}"
    return ""


def _breakdown(annual):
    annual = money(annual)
    rows = []
    allocated = Decimal("0.00")
    for index, (name, percent) in enumerate(EARNING_BREAKDOWN):
        if index == len(EARNING_BREAKDOWN) - 1:
            year_amount = money(annual - allocated)
        else:
            year_amount = money(annual * percent / Decimal("100"))
            allocated += year_amount
        rows.append({
            "name": name,
            "monthly": money(year_amount / Decimal("12")),
            "annual": year_amount,
        })
    gross = money(sum((row["monthly"] for row in rows), Decimal("0.00")))
    if annual:
        rows.append({"name": "Total Earnings", "monthly": gross, "annual": annual, "total": True})
    else:
        rows = []
        gross = Decimal("0.00")
    return rows, gross


def _salary_rows(employee):
    from apps.payroll.services import sync_released_salary

    sync_released_salary(employee)
    salary = EmployeeSalary.objects.filter(employee=employee, is_current=True).first()
    rows, gross = _breakdown(salary.annual_ctc if salary else 0)
    return salary, rows, gross


def _timeline(employee):
    items = []
    for salary in EmployeeSalary.objects.filter(employee=employee).order_by("-effective_from"):
        rows, monthly = _breakdown(salary.annual_ctc)
        items.append({
            "key": f"s{salary.pk}",
            "effective": salary.effective_from,
            "current": salary.is_current,
            "amount": salary.annual_ctc,
            "rows": rows,
        })
    known = {item["effective"] for item in items}
    for revision in SalaryRevision.objects.filter(employee=employee).exclude(effective_from__in=known).order_by("-effective_from"):
        rows, _monthly = _breakdown(revision.new_ctc)
        items.append({
            "key": f"r{revision.pk}",
            "effective": revision.effective_from,
            "current": False,
            "amount": revision.new_ctc,
            "rows": rows,
        })
    items.sort(key=lambda item: item["effective"], reverse=True)
    return items


def _month_figures(employee, year, month):
    cycle = PayrollCycle.objects.filter(year=year, month=month).first()
    slip = None
    if cycle:
        slip = Payslip.objects.filter(employee=employee, cycle=cycle, status="finalized").prefetch_related("lines").first()
    if slip:
        earnings = [{"name": line.name, "amount": line.amount} for line in slip.lines.all() if line.kind == "earning"]
        deductions = [{"name": line.name, "amount": line.amount} for line in slip.lines.all() if line.kind == "deduction"]
        return {
            "earnings": earnings,
            "deductions": deductions,
            "gross": slip.gross_earnings,
            "deduction_total": slip.total_deductions,
            "net": slip.net_pay,
            "working_days": slip.working_days,
            "lop": slip.lop_days,
            "from_payroll": True,
        }
    salary, rows, gross = _salary_rows(employee)
    earnings = [{"name": row["name"], "amount": row["monthly"]} for row in rows if not row.get("total")]
    return {
        "earnings": earnings,
        "deductions": [],
        "gross": gross,
        "deduction_total": Decimal("0"),
        "net": gross,
        "working_days": 0,
        "lop": Decimal("0"),
        "from_payroll": False,
        "annual": salary.annual_ctc if salary else Decimal("0"),
    }


def _line_figures(item, saved):
    row = saved.get(item["code"])
    if item["auto"]:
        amount = Decimal("0")
    else:
        amount = row.amount_declared if row else Decimal("0")
    if item["limit"] is not None:
        accepted = min(amount, item["limit"])
    else:
        accepted = amount
    return {
        **item,
        "amount": amount,
        "accepted": accepted,
        "proofs": row.proof_submitted if row else 0,
        "rejected": row.amount_rejected if row else Decimal("0"),
        "declared": bool(row),
    }


def _group_rollups(employee, fiscal):
    saved = {row.section: row for row in TaxDeclaration.objects.filter(employee=employee, fiscal_year=fiscal)}
    houses = list(HouseResidence.objects.filter(employee=employee, fiscal_year=fiscal))
    incomes = list(OtherSourceIncome.objects.filter(employee=employee, fiscal_year=fiscal))
    sections = []
    accepted = Decimal("0")
    for key, label in DECLARATION_TABS:
        if key == "summary":
            continue
        if key in {"80c", "other"}:
            lines = [_line_figures(item, saved) for item in items_for(key)]
            declared = sum((line["amount"] for line in lines), Decimal("0"))
            line_accepted = sum((line["accepted"] for line in lines), Decimal("0"))
            cap = GROUP_LIMIT.get(key)
            group_accepted = min(line_accepted, cap) if cap is not None else line_accepted
            count = sum(1 for line in lines if line["amount"])
            proofs = sum(line["proofs"] for line in lines)
            rejected = sum((line["rejected"] for line in lines), Decimal("0"))
        elif key == "house":
            declared = sum((row.annual_amount for row in houses), Decimal("0"))
            group_accepted = sum((row.annual_amount for row in houses if row.kind == HouseResidence.Kind.OWNED), Decimal("0"))
            count = len(houses)
            proofs = 0
            rejected = Decimal("0")
            lines = []
        elif key == "income":
            declared = sum((row.amount for row in incomes), Decimal("0"))
            group_accepted = Decimal("0")
            count = len(incomes)
            proofs = 0
            rejected = Decimal("0")
            lines = []
        else:
            declared = Decimal("0")
            group_accepted = Decimal("0")
            count = 0
            proofs = 0
            rejected = Decimal("0")
            lines = []
        accepted += group_accepted
        sections.append({
            "key": key,
            "label": label,
            "count": count,
            "declared": declared,
            "proofs": proofs,
            "rejected": rejected,
            "accepted": group_accepted,
            "lines": lines,
        })
    extra_income = sum((row.amount for row in incomes), Decimal("0"))
    return sections, accepted, extra_income, houses, incomes


def _tax_snapshot(employee, fiscal, today):
    _, _, gross = _salary_rows(employee)
    annual_gross = money(gross * 12)
    config_deduction = _statutory().standard_deduction
    sections, accepted, extra_income, _houses, _incomes = _group_rollups(employee, fiscal)
    annual_gross = money(annual_gross + extra_income)
    # The company runs the new regime. Chapter VI-A investments such as 80C are not deducted.
    # Employer NPS under 80CCD(2) still reduces taxable salary.
    employer_nps = Decimal("0")
    for section in sections:
        if section["key"] != "other":
            continue
        employer_nps = sum(
            (line["accepted"] for line in section["lines"] if line["section"] == "80CCD(2)"),
            Decimal("0"),
        )
    taxable = money(max(Decimal("0"), annual_gross - config_deduction - employer_nps))
    computation = tax_computation(taxable, fiscal)
    tax = computation["total"]
    monthly = money(tax / Decimal("12")) if tax else Decimal("0")
    salary_rows, _monthly_gross = _breakdown(
        EmployeeSalary.objects.filter(employee=employee, is_current=True).values_list("annual_ctc", flat=True).first() or 0
    )
    earnings = _earnings_grid(employee, fiscal, today, salary_rows)
    months = []
    paid = Decimal("0")
    for slot in fy_months(fiscal):
        stamp = date(slot["year"], slot["month"], 1)
        due = stamp <= date(today.year, today.month, 1) and stamp <= date(int(fiscal[:4]) + 1, 3, 1)
        amount = monthly if due else None
        if amount:
            paid += amount
        months.append({**slot, "amount": amount})
    return {
        "gross": annual_gross,
        "taxable": taxable,
        "tax": tax,
        "paid": money(paid),
        "remaining": money(max(Decimal("0"), tax - paid)),
        "monthly": monthly,
        "sections": sections,
        "months": months,
        "standard_deduction": config_deduction,
        "declared_deduction": money(employer_nps),
        "computation": computation,
        "earnings": earnings,
        "salary_received": money(annual_gross - extra_income),
        "other_income": extra_income,
        "salary_taxable": money(max(Decimal("0"), annual_gross - extra_income - config_deduction - employer_nps)),
    }


def _earnings_grid(employee, fiscal, today, salary_rows):
    saved = {row.month: row for row in PreviousIncome.objects.filter(employee=employee, fiscal_year=fiscal)}
    current = {row["name"]: row["monthly"] for row in salary_rows if not row.get("total")}
    names = [name for name, _percent in EARNING_BREAKDOWN] + ["Arrears"]
    slots = fy_months(fiscal)
    rows = []
    for name in names:
        cells = []
        for slot in slots:
            previous = saved.get(slot["month"])
            stamp = date(slot["year"], slot["month"], 1)
            if previous and previous.gross:
                kind = "previous"
                if name == "Basic":
                    amount = previous.basic
                elif name == "HRA":
                    amount = previous.hra
                elif name == "Special Allowance":
                    amount = max(Decimal("0"), previous.gross - previous.basic - previous.hra)
                else:
                    amount = Decimal("0")
            else:
                kind = "current" if stamp <= date(today.year, today.month, 1) else "projected"
                amount = Decimal("0") if name == "Arrears" else current.get(name, Decimal("0"))
            cells.append({"amount": amount, "kind": kind})
        rows.append({"name": name, "cells": cells, "total": money(sum((cell["amount"] for cell in cells), Decimal("0")))})
    total_cells = []
    for index, slot in enumerate(slots):
        amount = money(sum((row["cells"][index]["amount"] for row in rows), Decimal("0")))
        total_cells.append({"amount": amount, "kind": rows[0]["cells"][index]["kind"] if rows else "current"})
    rows.append({
        "name": "Total earnings",
        "cells": total_cells,
        "total": money(sum((cell["amount"] for cell in total_cells), Decimal("0"))),
        "total_row": True,
    })
    return {"months": slots, "rows": rows}


def _amount(raw):
    try:
        return money(raw or "0")
    except Exception:
        return None


@login_required
def summary(request):
    person, panel = _person(request)
    if person is None:
        return render(request, "payroll/self.html", {"page_title": "Payroll", "missing": True})
    slip = (
        Payslip.objects.filter(employee=person, status="finalized")
        .select_related("cycle")
        .order_by("-cycle__year", "-cycle__month")
        .first()
    )
    bank = person.bank_accounts.order_by("-is_primary").first()
    personal = EmployeePersonal.objects.filter(employee=person).first()
    documents = person.documents.select_related("document_type")
    return render(request, "payroll/summary.html", {
        "page_title": "Summary",
        "person": person,
        "panel": panel,
        "people": Employee.objects.order_by("first_name") if panel else [],
        "slip": slip,
        "bank": bank,
        "personal": personal,
        "documents": documents,
        "keep": _keep(request, person),
    })


@login_required
def my_pay(request):
    person, panel = _person(request)
    if person is None:
        return render(request, "payroll/self.html", {"page_title": "My Pay", "missing": True})
    tab = request.GET.get("tab") or "salary"
    if tab not in {key for key, _ in PAY_TABS}:
        tab = "salary"
    today = date.today()
    fiscal = request.GET.get("fy") or fiscal_label(today)
    if request.method == "POST" and request.POST.get("op") == "claim":
        name = (request.POST.get("name") or "").strip()
        amount = _amount(request.POST.get("amount"))
        if name and amount is not None:
            ComponentClaim.objects.create(
                employee=person,
                fiscal_year=fiscal,
                name=name[:80],
                component_type=(request.POST.get("component_type") or "Reimbursement")[:80],
                annual_amount=amount,
                accrued=amount,
                claimed=_amount(request.POST.get("claimed")) or Decimal("0"),
                note=(request.POST.get("note") or "")[:240],
                claimed_on=today,
            )
            messages.success(request, f"{name} submitted.")
        return redirect(f"{reverse('payroll:my_pay')}?tab=claims&fy={fiscal}{_keep(request, person)}")
    if request.method == "POST" and panel and request.POST.get("op") == "approve-slip":
        year = int(request.POST.get("year") or 0)
        month = int(request.POST.get("month") or 0)
        if mock_ready(year, month, today):
            SlipRelease.objects.update_or_create(
                employee=person, year=year, month=month,
                defaults={"approved_from_mock": True, "uploaded_by": request.user},
            )
            messages.success(request, "Mock slip approved as the original.")
        return redirect(f"{reverse('payroll:my_pay')}?tab=payslips&year={year}&month={month}{_keep(request, person)}")
    if request.method == "POST" and panel and request.POST.get("op") == "upload-slip":
        year = int(request.POST.get("year") or 0)
        month = int(request.POST.get("month") or 0)
        upload = request.FILES.get("file")
        if upload:
            release, _ = SlipRelease.objects.get_or_create(employee=person, year=year, month=month)
            release.file = upload
            release.uploaded_by = request.user
            release.save()
            messages.success(request, "Original salary slip uploaded.")
        return redirect(f"{reverse('payroll:my_pay')}?tab=payslips&year={year}&month={month}{_keep(request, person)}")

    salary, rows, gross = _salary_rows(person)
    timeline = _timeline(person)
    year = int(request.GET.get("year") or today.year)
    month = int(request.GET.get("month") or 0)
    months = []
    for number in range(12, 0, -1):
        release = _final_release(person, year, number)
        ready = mock_ready(year, number, today)
        months.append({
            "number": number,
            "label": f"{calendar.month_name[number]} {year}",
            "mock": ready and release is None,
            "original": release is not None,
            "file": release.file.url if release and release.file else "",
        })
    if not month:
        month = next((item["number"] for item in months if item["original"]), 0) or next((item["number"] for item in months if item["mock"]), today.month)
    selected = next((item for item in months if item["number"] == month), months[0])
    claims = ComponentClaim.objects.filter(employee=person, fiscal_year=fiscal)
    tax = _tax_snapshot(person, fiscal_label(today), today)
    return render(request, "payroll/my_pay.html", {
        "page_title": "My Pay",
        "pay_tabs": [{"key": key, "label": label, "href": f"?tab={key}{_keep(request, person)}", "active": tab == key} for key, label in PAY_TABS],
        "tab": tab,
        "person": person,
        "panel": panel,
        "people": Employee.objects.order_by("first_name") if panel else [],
        "keep": _keep(request, person),
        "salary": salary,
        "rows": rows,
        "gross": gross,
        "timeline": timeline,
        "year": year,
        "years": [today.year, today.year - 1],
        "months": months,
        "selected": selected,
        "fiscal_years": fiscal_years(today),
        "fiscal": fiscal,
        "pending_claims": claims.filter(status=ComponentClaim.Status.PENDING),
        "past_claims": claims.filter(status=ComponentClaim.Status.PAST),
        "tax": tax,
    })


@login_required
def manage_tax(request):
    person, panel = _person(request)
    if person is None:
        return render(request, "payroll/self.html", {"page_title": "Manage Tax", "missing": True})
    today = date.today()
    tab = request.GET.get("tab") or "declaration"
    if tab not in {key for key, _ in TAX_TABS}:
        tab = "declaration"
    fiscal = request.GET.get("fy") or (previous_fiscal(today) if tab == "previous" else fiscal_label(today))
    if fiscal not in fiscal_years(today) and tab != "forms":
        fiscal = fiscal_label(today)
    group = request.GET.get("group") or request.POST.get("group") or "summary"
    if group not in {key for key, _ in DECLARATION_TABS}:
        group = "summary"
    end_year = int(fiscal[:4]) + 1 if fiscal[:4].isdigit() else today.year + 1
    investment_open = today <= date(end_year, 1, 22) and today.day <= 22
    proof_open = today <= date(end_year, 1, 22)
    back_decl = f"{reverse('payroll:manage_tax')}?tab=declaration&group={group}&fy={fiscal}{_keep(request, person)}"
    if request.method == "POST" and request.POST.get("op") == "declare" and investment_open:
        code = request.POST.get("section")
        item = ITEM_BY_CODE.get(code)
        amount = _amount(request.POST.get("amount"))
        if item and not item["auto"] and amount is not None:
            accepted = min(amount, item["limit"]) if item["limit"] is not None else amount
            TaxDeclaration.objects.update_or_create(
                employee=person, fiscal_year=fiscal, section=code,
                defaults={
                    "amount_declared": amount,
                    "amount_accepted": accepted,
                    "proof_submitted": 1 if request.POST.get("proof") == "yes" else 0,
                },
            )
            messages.success(request, "Declaration saved.")
        return redirect(back_decl)
    if request.method == "POST" and request.POST.get("op") == "house" and investment_open:
        kind = request.POST.get("kind")
        address = (request.POST.get("address") or "").strip()
        amount = _amount(request.POST.get("amount"))
        if kind in {HouseResidence.Kind.RENTED, HouseResidence.Kind.OWNED} and address and amount is not None:
            HouseResidence.objects.create(
                employee=person, fiscal_year=fiscal, kind=kind, address_line=address,
                city=(request.POST.get("city") or "").strip(), annual_amount=amount,
                holder_name=(request.POST.get("holder") or "").strip(),
            )
            messages.success(request, "Residence saved.")
        return redirect(back_decl)
    if request.method == "POST" and request.POST.get("op") == "house-delete":
        HouseResidence.objects.filter(employee=person, fiscal_year=fiscal, pk=request.POST.get("pk")).delete()
        return redirect(back_decl)
    if request.method == "POST" and request.POST.get("op") == "income" and investment_open:
        particulars = (request.POST.get("particulars") or "").strip()
        amount = _amount(request.POST.get("amount"))
        tds = _amount(request.POST.get("tds")) or Decimal("0")
        if particulars and amount is not None:
            OtherSourceIncome.objects.create(
                employee=person, fiscal_year=fiscal, particulars=particulars, amount=amount, tds_amount=tds,
            )
            messages.success(request, "Other income saved.")
        return redirect(back_decl)
    if request.method == "POST" and request.POST.get("op") == "income-delete":
        OtherSourceIncome.objects.filter(employee=person, fiscal_year=fiscal, pk=request.POST.get("pk")).delete()
        return redirect(back_decl)
    if request.method == "POST" and request.POST.get("op") == "previous":
        fiscal = request.POST.get("fy") or fiscal
        for slot in fy_months(fiscal):
            values = {}
            for field in INCOME_FIELDS:
                amount = _amount(request.POST.get(f"{field}-{slot['month']}"))
                values[field] = amount if amount is not None else Decimal("0")
            PreviousIncome.objects.update_or_create(
                employee=person, fiscal_year=fiscal, month=slot["month"], defaults=values,
            )
        messages.success(request, "Previous employment details saved.")
        return redirect(f"{reverse('payroll:manage_tax')}?tab=previous&fy={fiscal}{_keep(request, person)}")
    if request.method == "POST" and panel and request.POST.get("op") == "upload-form16":
        fiscal = request.POST.get("fy") or fiscal
        upload = request.FILES.get("file")
        if upload:
            row, _ = Form16Release.objects.get_or_create(employee=person, fiscal_year=fiscal)
            row.file = upload
            row.uploaded_by = request.user
            row.save()
            messages.success(request, "Original Form 16 uploaded.")
        return redirect(f"{reverse('payroll:manage_tax')}?tab=forms&fy={fiscal}{_keep(request, person)}")

    tax = _tax_snapshot(person, fiscal if tab == "declaration" else fiscal_label(today), today)
    saved_income = {row.month: row for row in PreviousIncome.objects.filter(employee=person, fiscal_year=fiscal)}
    income_rows = []
    for slot in fy_months(fiscal):
        row = saved_income.get(slot["month"])
        income_rows.append({"slot": slot, "row": row})
    form_years = fiscal_years(today)
    forms = []
    for label in form_years:
        release = Form16Release.objects.filter(employee=person, fiscal_year=label).first()
        forms.append({
            "label": label,
            "mock": form16_ready(label, today),
            "file": release.file.url if release and release.file else "",
        })
    query = (request.GET.get("q") or "").strip().lower()
    status = request.GET.get("status") or ""
    lines = []
    if group in {"80c", "other"}:
        saved_lines = next((section["lines"] for section in tax["sections"] if section["key"] == group), [])
        for line in saved_lines:
            if query and query not in line["name"].lower() and query not in line["section"].lower():
                continue
            if status == "declared" and not line["amount"]:
                continue
            if status == "pending" and (line["amount"] or line["auto"]):
                continue
            lines.append(line)
    active_section = next((section for section in tax["sections"] if section["key"] == group), None)
    return render(request, "payroll/manage_tax.html", {
        "page_title": "Manage Tax",
        "tax_tabs": [{"key": key, "label": label, "href": f"?tab={key}&fy={fiscal}{_keep(request, person)}", "active": tab == key} for key, label in TAX_TABS],
        "tab": tab,
        "person": person,
        "panel": panel,
        "people": Employee.objects.order_by("first_name") if panel else [],
        "keep": _keep(request, person),
        "fiscal": fiscal,
        "fiscal_years": fiscal_years(today),
        "tax": tax,
        "sections": SECTIONS,
        "group": group,
        "decl_tabs": [{"key": key, "label": label, "href": f"?tab=declaration&group={key}&fy={fiscal}{_keep(request, person)}", "active": group == key} for key, label in DECLARATION_TABS],
        "decl_lines": lines,
        "active_section": active_section,
        "houses": HouseResidence.objects.filter(employee=person, fiscal_year=fiscal),
        "rented_homes": HouseResidence.objects.filter(employee=person, fiscal_year=fiscal, kind=HouseResidence.Kind.RENTED),
        "owned_homes": HouseResidence.objects.filter(employee=person, fiscal_year=fiscal, kind=HouseResidence.Kind.OWNED),
        "incomes": OtherSourceIncome.objects.filter(employee=person, fiscal_year=fiscal),
        "group_limit": GROUP_LIMIT.get(group),
        "status": status,
        "query": request.GET.get("q") or "",
        "income_rows": income_rows,
        "forms": forms,
        "investment_open": investment_open,
        "proof_open": proof_open,
        "investment_until": date(end_year, 1, 22),
        "proof_until": date(end_year, 1, 22),
    })


@login_required
def slip_sheet(request, year, month):
    person, panel = _person(request)
    if person is None or not 1 <= month <= 12:
        return redirect("payroll:my_pay")
    today = date.today()
    release = _final_release(person, year, month)
    back = f"{reverse('payroll:my_pay')}?tab=payslips&year={year}&month={month}{_keep(request, person)}"
    if release and release.file:
        return redirect(release.file.url)
    if release is None and not mock_ready(year, month, today) and not panel:
        return redirect(back)
    edition = "original" if release else "mock"
    return render(request, "payroll/slip.html", {
        "page_title": "Salary slip" if edition == "original" else "Mock salary slip",
        "person": person,
        "company": Company.objects.first(),
        "bank": person.bank_accounts.order_by("-is_primary").first(),
        "personal": EmployeePersonal.objects.filter(employee=person).first(),
        "year": year,
        "month": month,
        "month_name": calendar.month_abbr[month],
        "edition": edition,
        "slip": _slip_document(person, year, month),
        "back": back,
    })


def _slip_document(employee, year, month):
    rows, _gross = _breakdown(EmployeeSalary.objects.filter(employee=employee, is_current=True).values_list("annual_ctc", flat=True).first() or 0)
    labels = {
        "Basic": "Basic",
        "HRA": "HRA",
        "Medical Allowance": "Medical Allowance",
        "Conveyance Allowance": "Conveyance Allowance",
        "Other Allowance": "Other Allowance",
    }
    earnings = [{"name": labels.get(row["name"], row["name"]), "amount": _plain(row["monthly"])} for row in rows if not row.get("total")]
    total = next((row["monthly"] for row in rows if row.get("total")), Decimal("0"))
    fiscal = fiscal_label(date(year, month, 1))
    tax = _tax_snapshot(employee, fiscal, date(year, month, 1))["monthly"]
    net = money(total - tax)
    cycle = PayrollCycle.objects.filter(year=year, month=month).first()
    payslip = Payslip.objects.filter(employee=employee, cycle=cycle).prefetch_related("lines").first() if cycle else None
    if payslip and payslip.lines.exists():
        earnings = [{"name": line.name, "amount": _plain(line.amount)} for line in payslip.lines.all() if line.kind == "earning"]
        deductions = [{"name": line.name, "amount": _plain(line.amount)} for line in payslip.lines.all() if line.kind == "deduction"]
        ded_total = payslip.total_deductions
        total = payslip.gross_earnings
        net = payslip.net_pay
        working = payslip.working_days
        lop = payslip.lop_days
        payable = Decimal(working) - Decimal(lop)
        return {
            "earnings": earnings,
            "deductions": deductions,
            "total": _plain(total),
            "deductions_total": _plain(ded_total),
            "tax": _plain(next((line.amount for line in payslip.lines.all() if "tax" in line.name.lower()), Decimal("0"))),
            "net": _plain(net),
            "words": _words(net),
            "actual": _day_text(payable),
            "working": _day_text(working),
            "lop": _day_text(lop),
            "payable": _day_text(payable, whole=True),
        }
    if payslip:
        working = payslip.working_days
        lop = payslip.lop_days
    elif cycle:
        working = cycle.working_days
        lop = Decimal("0")
    else:
        working = calendar.monthrange(year, month)[1]
        lop = Decimal("0")
    payable = Decimal(working) - Decimal(lop)
    from apps.payroll.services import _statutory, professional_tax

    config = _statutory()
    basic = next((row["monthly"] for row in rows if row["name"] == "Basic"), Decimal("0"))
    pf = money(min(money(basic), money(config.pf_wage_ceiling)) * Decimal(config.pf_employee_percent) / Decimal("100")) if basic else Decimal("0")
    state = ""
    salary = EmployeeSalary.objects.filter(employee=employee, is_current=True).select_related("pay_group").first()
    if salary:
        state = salary.pay_group.state_for_pt
    pt = professional_tax(state, total) if total else Decimal("0")
    deductions = [
        {"name": "Provident fund (employee)", "amount": _plain(pf)},
        {"name": "Professional tax", "amount": _plain(pt)},
        {"name": "Tax deducted at source", "amount": _plain(tax)},
    ]
    ded_total = money(pf + pt + tax)
    net = money(total - ded_total)
    return {
        "earnings": earnings,
        "deductions": deductions,
        "total": _plain(total),
        "deductions_total": _plain(ded_total),
        "tax": _plain(tax),
        "net": _plain(net),
        "words": _words(net),
        "actual": _day_text(payable),
        "working": _day_text(working),
        "lop": _day_text(lop),
        "payable": _day_text(payable, whole=True),
    }


def _sum_section(sections, code):
    total = Decimal("0")
    for section in sections:
        for line in section["lines"]:
            if line["section"] == code:
                total += line["accepted"]
    return money(total)


def _form16_document(person, fiscal, tax, company):
    start = int(fiscal[:4])
    end = start + 1
    period_from = date(start, 4, 1)
    period_to = date(end, 3, 31)
    if person.date_of_joining and person.date_of_joining > period_from:
        period_from = person.date_of_joining
    if person.date_of_exit and person.date_of_exit < period_to:
        period_to = person.date_of_exit
    total_cells = tax["earnings"]["rows"][-1]["cells"] if tax["earnings"]["rows"] else []
    quarters = []
    for index, name in enumerate(("Q1", "Q2", "Q3", "Q4")):
        paid = money(sum((cell["amount"] for cell in total_cells[index * 3:(index + 1) * 3]), Decimal("0")))
        deducted = money(sum(((month["amount"] or Decimal("0")) for month in tax["months"][index * 3:(index + 1) * 3]), Decimal("0")))
        quarters.append({"name": name, "paid": paid, "deducted": deducted})
    challans = []
    for index, month in enumerate(tax["months"]):
        amount = month["amount"] or Decimal("0")
        if not amount:
            continue
        year, month_no = month["year"], month["month"]
        deposit = date(year + 1, 1, 7) if month_no == 12 else date(year, month_no + 1, 7)
        challans.append({
            "sl": len(challans) + 1,
            "month": month["label"],
            "amount": amount,
            "date": deposit,
            "ref": f"TIF{start}{index + 1:02d}",
        })
    house = money(next((section["accepted"] for section in tax["sections"] if section["key"] == "house"), Decimal("0")))
    via = {
        "80c": money(0),
        "80ccd1b": money(0),
        "80d": money(0),
        "80e": money(0),
        "80g": money(0),
        "80tta": money(0),
    }
    via["other"] = money(tax["declared_deduction"])
    via["total"] = money(tax["declared_deduction"])
    salary_income = money(max(Decimal("0"), tax["salary_received"] - tax["standard_deduction"]))
    gross_total = money(salary_income + tax["other_income"] - house)
    signatory = (
        Employee.objects.filter(designation__name__icontains="chief executive")
        .select_related("designation")
        .order_by("employee_code")
        .first()
    )
    return {
        "assessment_year": f"{end}-{str(end + 1)[-2:]}",
        "certificate_no": f"TIF-{person.employee_code}-{fiscal}",
        "period_from": period_from,
        "period_to": period_to,
        "issued_on": date(end, 5, 1),
        "place": company.city if company and company.city else "Chandigarh",
        "quarters": quarters,
        "quarter_paid": money(sum((row["paid"] for row in quarters), Decimal("0"))),
        "quarter_tax": money(sum((row["deducted"] for row in quarters), Decimal("0"))),
        "challans": challans,
        "salary_income": salary_income,
        "house": house,
        "gross_total": gross_total,
        "via": via,
        "signatory_name": signatory.full_name if signatory else "Authorised signatory",
        "signatory_title": signatory.designation.name if signatory else "Director",
        "words": _words(tax["tax"]),
    }


@login_required
def form16_sheet(request, fiscal):
    person, _panel = _person(request)
    if person is None:
        return redirect("payroll:manage_tax")
    today = date.today()
    if not form16_ready(fiscal, today):
        messages.info(request, "The mock Form 16 for that year opens on 1 May.")
        return redirect(f"{reverse('payroll:manage_tax')}?tab=forms&fy={fiscal}{_keep(request, person)}")
    tax = _tax_snapshot(person, fiscal, date(int(fiscal[:4]) + 1, 3, 31))
    company = Company.objects.first()
    return render(request, "payroll/form16.html", {
        "page_title": f"Form 16 {fiscal}",
        "person": person,
        "company": company,
        "address": EmployeeAddress.objects.filter(employee=person, kind=EmployeeAddress.Kind.CURRENT).first(),
        "personal": EmployeePersonal.objects.filter(employee=person).first(),
        "fiscal": fiscal,
        "tax": tax,
        "sheet": _form16_document(person, fiscal, tax, company),
        "back": f"{reverse('payroll:manage_tax')}?tab=forms&fy={fiscal}{_keep(request, person)}",
    })

