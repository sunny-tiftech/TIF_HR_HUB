from datetime import timedelta
from decimal import Decimal

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import can_act, current_employee, require
from apps.core.http import safe_next
from apps.core.money import dmy
from apps.core.present import plain, render_module, status
from apps.leave.forms import LeaveApplyForm
from apps.leave.models import CompOffCredit, LeaveBalance, LeaveRequest, LeaveType
from apps.leave.services import apply_leave, decide_leave


@login_required
def types(request):
    require(request, "attendance.manage")
    rows = [{"cells": [plain(item.name), plain(item.code), plain(item.annual_quota), status("paid" if item.is_paid else "unpaid"), status("active" if item.allow_half_day else "closed")]} for item in LeaveType.objects.all()]
    return render_module(request, title="Leave types", nav="time", crumbs=["Time", "Leave types"], columns=["Type", "Code", "Annual quota", "Paid", "Half day"], rows=rows, intro="Leave types and the yearly quota credited to balances. Add or change a type from Settings.", actions=[{"label": "Define leave types", "href": reverse("settings:leave")}])


@login_required
def balances(request):
    require(request, "attendance.manage")
    year = timezone.localdate().year
    rows = []
    for bal in LeaveBalance.objects.filter(year=year).select_related("employee", "leave_type"):
        rows.append({"cells": [plain(bal.employee.full_name), plain(bal.leave_type.name), plain(bal.opening), plain(bal.accrued), plain(bal.used), plain(bal.pending), plain(bal.available)]})
    return render_module(request, title="Leave balances", nav="time", crumbs=["Time", "Leave balances"], columns=["Employee", "Type", "Opening", "Accrued", "Used", "Pending", "Available"], rows=rows, intro=f"Balances for {year}. Available is opening + accrued − used − pending.", actions=[{"label": "Set leave counts", "href": reverse("settings:leave") + "?tab=counts"}, {"label": "Grant comp-off", "href": reverse("leave:grant")}])


@login_required
def requests(request):
    require(request, "attendance.manage")
    rows = []
    for item in LeaveRequest.objects.select_related("employee", "leave_type"):
        rows.append({"cells": [plain(item.employee.full_name), plain(item.leave_type.name), plain(dmy(item.start_date)), plain(dmy(item.end_date)), plain(item.days), plain(item.reason), status(item.status)]})
    return render_module(request, title="Leave requests", nav="time", crumbs=["Time", "Leave requests"], columns=["Employee", "Type", "From", "To", "Days", "Reason", "Status"], rows=rows, intro="Every leave request, including ones still with the manager.")


@login_required
def apply(request):
    employee = current_employee(request.user)
    form = LeaveApplyForm(request.POST or None, employee=employee)
    if request.method == "POST" and form.is_valid() and employee:
        try:
            apply_leave(employee=employee, leave_type=form.cleaned_data["leave_type"], start=form.cleaned_data["start_date"], end=form.cleaned_data["end_date"], session=form.cleaned_data["session"], reason=form.cleaned_data["reason"])
        except (ValueError, LeaveBalance.DoesNotExist) as exc:
            form.add_error(None, str(exc) if str(exc) else "No balance is open for that leave type.")
        else:
            messages.success(request, "Leave request sent to your manager.")
            return redirect("me:leave")
    return render(request, "ui/form.html", {"form": form, "page_title": "Apply leave", "crumbs": ["Me", "Leave", "Apply"], "submit_label": "Submit request", "cancel_href": reverse("me:leave"), "intro": "The end date cannot be before the start date. Maternity leave is for women and paternity leave is for men. Comp-off uses days granted by HR. Read the policy from Me → Leave → Policy."})


@login_required
def decide(request, pk):
    item = get_object_or_404(LeaveRequest, pk=pk)
    if not can_act(request, item, "leave.manage"):
        raise PermissionDenied("You cannot decide this leave.")
    if request.method == "POST":
        try:
            decide_leave(item, action=request.POST.get("action"), note=request.POST.get("note", ""))
            from apps.core.notices import send_notice

            send_notice(
                "leave",
                item.employee.work_email,
                employee=item.employee.full_name,
                leave_type=item.leave_type.name,
                start=item.start_date,
                end=item.end_date,
                status=item.status,
            )
            messages.success(request, "Leave updated.")
        except ValueError as exc:
            messages.error(request, str(exc))
    return redirect(safe_next(request, reverse("portal:inbox")))


@login_required
def grant(request):
    require(request, "leave.manage")
    if request.method == "POST":
        from apps.people.models import Employee

        employee = get_object_or_404(Employee, pk=request.POST.get("employee"))
        days = Decimal(request.POST.get("days") or "1")
        worked = timezone.localdate()
        CompOffCredit.objects.create(employee=employee, worked_date=worked, days=days, expires_on=worked + timedelta(days=90), reason=request.POST.get("reason", "Weekend support"))
        leave_type = LeaveType.objects.filter(code="comp_off").first()
        if leave_type:
            balance, _ = LeaveBalance.objects.get_or_create(employee=employee, leave_type=leave_type, year=worked.year, defaults={"opening": 0})
            balance.accrued += days
            balance.save(update_fields=["accrued", "updated_at"])
        messages.success(request, f"Comp-off granted to {employee.full_name}.")
        return redirect("leave:balances")
    from apps.people.models import Employee

    return render(request, "ui/form.html", {"page_title": "Grant comp-off", "crumbs": ["Time", "Comp-off"], "submit_label": "Grant", "cancel_href": reverse("leave:balances"), "manual": True, "fields": [
        {"name": "employee", "label": "Employee", "options": [(e.pk, e.full_name) for e in Employee.objects.exclude(employment_status="exited")]},
        {"name": "days", "label": "Days", "value": "1"},
        {"name": "reason", "label": "Reason"},
    ]})
