from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import can_act, current_employee, has_perm, require
from apps.core.http import safe_next
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.expenses.models import AdvanceRequest, ExpenseCategory, ExpenseClaim, ExpenseItem, ExpensePolicy, TravelRequest


def _rows(claims):
    rows = []
    for claim in claims:
        rows.append({"cells": [
            plain(claim.title, reverse("expenses:claim", args=[claim.pk])),
            plain(claim.employee.full_name),
            plain(dmy(claim.submitted_on)),
            plain(inr(claim.total_amount)),
            status(claim.status),
        ]})
    return rows


@login_required
def mine(request):
    employee = current_employee(request.user)
    claims = ExpenseClaim.objects.filter(employee=employee).prefetch_related("items") if employee else ExpenseClaim.objects.none()
    return render_module(request, title="My claims", nav="expenses", crumbs=["Expenses", "My claims"], columns=["Claim", "Employee", "Submitted", "Amount", "Status"], rows=_rows(claims), intro="Claims you have submitted.", actions=[{"label": "New claim", "href": reverse("expenses:new")}])


@login_required
def new(request):
    employee = current_employee(request.user)
    categories = ExpenseCategory.objects.all()
    if request.method == "POST" and employee:
        claim = ExpenseClaim.objects.create(employee=employee, title=request.POST.get("title") or "Expense", submitted_on=timezone.localdate(), approver=employee.manager, status=ExpenseClaim.Status.PENDING)
        ExpenseItem.objects.create(
            claim=claim,
            category_id=request.POST.get("category"),
            spent_on=request.POST.get("spent_on"),
            merchant=request.POST.get("merchant", ""),
            amount=request.POST.get("amount") or 0,
            note=request.POST.get("note", ""),
            receipt=request.FILES.get("receipt"),
        )
        messages.success(request, "Claim submitted to your manager.")
        return redirect("expenses:mine")
    return render(request, "ui/form.html", {"page_title": "New claim", "crumbs": ["Expenses", "New"], "submit_label": "Submit claim", "cancel_href": reverse("expenses:mine"), "multipart": True, "manual": True, "fields": [
        {"name": "title", "label": "Title"},
        {"name": "category", "label": "Category", "options": [(c.pk, c.name) for c in categories]},
        {"name": "spent_on", "label": "Spent on", "type": "date"},
        {"name": "merchant", "label": "Merchant"},
        {"name": "amount", "label": "Amount", "type": "number"},
        {"name": "note", "label": "Note"},
        {"name": "receipt", "label": "Receipt", "type": "file"},
    ]})


@login_required
def approvals(request):
    if not (has_perm(request.user, "expenses.approve") or has_perm(request.user, "expenses.view")):
        raise PermissionDenied("Expense approvals are limited to managers and finance.")
    me = current_employee(request.user)
    qs = ExpenseClaim.objects.filter(status=ExpenseClaim.Status.PENDING).select_related("employee").prefetch_related("items")
    if not has_perm(request.user, "expenses.view") and not has_perm(request.user, "people.manage"):
        qs = qs.filter(approver=me)
    return render_module(request, title="Expense approvals", nav="expenses", crumbs=["Expenses", "Approvals"], columns=["Claim", "Employee", "Submitted", "Amount", "Status"], rows=_rows(qs), intro="Pending claims waiting for a decision.")


@login_required
def claim(request, pk):
    item = get_object_or_404(ExpenseClaim.objects.select_related("employee").prefetch_related("items__category"), pk=pk)
    me = current_employee(request.user)
    if not (me and me.id == item.employee_id) and not has_perm(request.user, "expenses.view") and not (me and item.approver_id == me.id):
        require(request, "expenses.view")
    return render(request, "expenses/claim.html", {"page_title": item.title, "claim": item, "crumbs": ["Expenses", item.title]})


@login_required
def decide(request, pk):
    item = get_object_or_404(ExpenseClaim, pk=pk)
    if not can_act(request, item, "expenses.view", "people.manage"):
        if not (current_employee(request.user) and item.approver_id == current_employee(request.user).id):
            raise PermissionDenied("You cannot decide this claim.")
    if request.method == "POST" and item.status == ExpenseClaim.Status.PENDING:
        action = request.POST.get("action")
        item.decision_note = request.POST.get("note", "")
        if action == "approve":
            item.status = ExpenseClaim.Status.APPROVED
            messages.success(request, "Claim approved. Queue it into payroll when you run the month.")
        elif action == "reject":
            item.status = ExpenseClaim.Status.REJECTED
            messages.success(request, "Claim rejected.")
        item.save()
    return redirect(safe_next(request, reverse("expenses:approvals")))


@login_required
def advances(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        AdvanceRequest.objects.create(employee=employee, amount=request.POST.get("amount") or 0, reason=request.POST.get("reason", ""), needed_by=request.POST.get("needed_by"), outstanding=request.POST.get("amount") or 0)
        messages.success(request, "Advance requested.")
        return redirect("expenses:advances")
    qs = AdvanceRequest.objects.all() if has_perm(request.user, "expenses.view") else AdvanceRequest.objects.filter(employee=employee)
    rows = [{"cells": [plain(a.employee.full_name), plain(inr(a.amount)), plain(inr(a.outstanding)), plain(dmy(a.needed_by)), plain(a.reason), status(a.status)]} for a in qs.select_related("employee")]
    return render_module(request, title="Advances", nav="expenses", crumbs=["Expenses", "Advances"], columns=["Employee", "Amount", "Outstanding", "Needed by", "Reason", "Status"], rows=rows, intro="Cash advances and what is still outstanding.", actions=[{"label": "Request advance", "href": reverse("expenses:advance_new")}])


@login_required
def advance_new(request):
    return render(request, "ui/form.html", {"page_title": "Request advance", "crumbs": ["Expenses", "Advances"], "submit_label": "Request", "cancel_href": reverse("expenses:advances"), "post_to": reverse("expenses:advances"), "manual": True, "fields": [
        {"name": "amount", "label": "Amount", "type": "number"},
        {"name": "needed_by", "label": "Needed by", "type": "date"},
        {"name": "reason", "label": "Reason", "textarea": True},
    ]})


@login_required
def travel(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        TravelRequest.objects.create(
            employee=employee,
            origin=request.POST.get("origin", ""),
            destination=request.POST.get("destination", ""),
            depart_on=request.POST.get("depart_on"),
            return_on=request.POST.get("return_on"),
            mode=request.POST.get("mode", "flight"),
            estimate=request.POST.get("estimate") or 0,
            purpose=request.POST.get("purpose", ""),
        )
        messages.success(request, "Travel request submitted.")
        return redirect("expenses:travel")
    qs = TravelRequest.objects.all() if has_perm(request.user, "expenses.view") else TravelRequest.objects.filter(employee=employee)
    rows = [{"cells": [plain(t.employee.full_name), plain(f"{t.origin} → {t.destination}"), plain(t.get_mode_display()), plain(dmy(t.depart_on)), plain(inr(t.estimate)), status(t.status)]} for t in qs.select_related("employee")]
    return render_module(request, title="Travel", nav="expenses", crumbs=["Expenses", "Travel"], columns=["Employee", "Route", "Mode", "Departs", "Estimate", "Status"], rows=rows, intro="Travel requests before the expense is incurred.", actions=[{"label": "Request travel", "href": reverse("expenses:travel_new")}])


@login_required
def travel_new(request):
    return render(request, "ui/form.html", {"page_title": "Request travel", "crumbs": ["Expenses", "Travel"], "submit_label": "Submit", "cancel_href": reverse("expenses:travel"), "post_to": reverse("expenses:travel"), "manual": True, "fields": [
        {"name": "origin", "label": "From"},
        {"name": "destination", "label": "To"},
        {"name": "depart_on", "label": "Depart", "type": "date"},
        {"name": "return_on", "label": "Return", "type": "date"},
        {"name": "mode", "label": "Mode", "options": list(TravelRequest.Mode.choices)},
        {"name": "estimate", "label": "Estimate", "type": "number"},
        {"name": "purpose", "label": "Purpose", "textarea": True},
    ]})


@login_required
def categories(request):
    require(request, "expenses.view")
    rows = [{"cells": [plain(c.name), plain(c.code)]} for c in ExpenseCategory.objects.all()]
    return render_module(request, title="Expense categories", nav="expenses", crumbs=["Expenses", "Categories"], columns=["Category", "Code"], rows=rows, intro="Categories used on every expense line.")


@login_required
def policies(request):
    require(request, "expenses.view")
    rows = [{"cells": [plain(p.category.name), plain(inr(p.max_amount)), status("required" if p.receipt_required else "optional"), plain(p.description)]} for p in ExpensePolicy.objects.select_related("category")]
    return render_module(request, title="Expense policies", nav="expenses", crumbs=["Expenses", "Policies"], columns=["Category", "Max amount", "Receipt", "Rule"], rows=rows, intro="Limits and receipt rules per category.")
