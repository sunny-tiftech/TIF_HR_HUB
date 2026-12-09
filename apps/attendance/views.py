from datetime import datetime

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect
from django.urls import reverse
from django.utils import timezone

from apps.attendance.models import (
    AttendanceDay,
    OvertimeRequest,
    PartialDayRequest,
    RegularizationRequest,
    RemoteWorkRequest,
    ShiftAssignment,
)
from apps.attendance.services import record_punch
from apps.core.access import can_act, current_employee, require
from apps.core.http import safe_next
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.organization.models import CaptureSetting, Holiday, OvertimePolicy, PenalizationPolicy, Shift, WeeklyOffPattern


def _guard_time(request):
    require(request, "attendance.manage")


def _finish(request, obj, approved, rejected, message):
    if not can_act(request, obj, "attendance.manage"):
        raise PermissionDenied("You cannot decide this attendance request.")
    action = request.POST.get("action")
    if action == "approve":
        obj.status = approved
        messages.success(request, message)
    elif action == "reject":
        obj.status = rejected
        messages.success(request, "Request rejected.")
    else:
        return redirect(safe_next(request, reverse("portal:inbox")))
    obj.decision_note = request.POST.get("note", "")
    if hasattr(obj, "decided_at"):
        obj.decided_at = timezone.now()
    obj.save()
    _mail_decision(request, obj)
    return redirect(safe_next(request, reverse("portal:inbox")))


def _mail_decision(request, obj):
    if obj.status not in {"approved", "rejected"}:
        return
    from apps.core.notices import send_notice

    approver = current_employee(request.user)
    approver_name = approver.full_name if approver else (request.user.get_full_name() or request.user.email)
    status_title = "Approved" if obj.status == "approved" else "Rejected"
    verb = "approved" if obj.status == "approved" else "rejected"
    note = ""
    if isinstance(obj, RemoteWorkRequest) and obj.kind == RemoteWorkRequest.Kind.WFH:
        code = "remote_work"
        request_type = "Work From Home"
        days = (obj.end_date - obj.start_date).days + 1
        span = "1 day" if days == 1 else f"{days} days"
        when = ("Duration", f"{dmy(obj.start_date)} - {dmy(obj.end_date)} ({span})")
    else:
        code = "attendance_adjustment"
        if isinstance(obj, RegularizationRequest):
            request_type = "Attendance Adjustment"
            when = ("Date", dmy(obj.work_date))
            if obj.status == "approved":
                note = "Any penalization that might have happened due to attendance discrepancies (Tracking Policy) will be cancelled and leave will be credited back."
        elif isinstance(obj, RemoteWorkRequest):
            request_type = obj.get_kind_display()
            days = (obj.end_date - obj.start_date).days + 1
            span = "1 day" if days == 1 else f"{days} days"
            when = ("Duration", f"{dmy(obj.start_date)} - {dmy(obj.end_date)} ({span})")
        elif isinstance(obj, OvertimeRequest):
            request_type = "Overtime"
            when = ("Date", dmy(obj.work_date))
        else:
            request_type = "Partial Day"
            when = ("Date", dmy(obj.work_date))
    send_notice(
        code,
        obj.employee.work_email,
        greeting=obj.employee.full_name,
        employee=obj.employee.full_name,
        status=verb,
        status_title=status_title,
        approver=approver_name,
        request_type=request_type,
        detail_heading="Attendance Request Details",
        note=note,
        lines=[
            when,
            ("Attendance Request Type", request_type),
            ("Status", status_title),
            ("Approved By", approver_name),
            ("Attendance Note", getattr(obj, "reason", "") or "—"),
        ],
    )


@login_required
def overview(request):
    _guard_time(request)
    today = timezone.localdate()
    days = AttendanceDay.objects.filter(work_date=today)
    stats = [
        {"label": "Marked today", "value": days.count()},
        {"label": "Present or WFH", "value": days.filter(status__in=["present", "wfh", "on_duty"]).count()},
        {"label": "On leave", "value": days.filter(status="leave").count()},
        {"label": "Absent", "value": days.filter(status="absent").count()},
    ]
    rows = []
    for day in days.select_related("employee", "employee__department").order_by("employee__employee_code")[:80]:
        rows.append({"cells": [plain(day.employee.full_name, reverse("people:employee", args=[day.employee.employee_code])), plain(day.employee.department.name), status(day.status), plain(day.late_minutes or "—")]})
    return render_module(request, title="Time overview", nav="time", crumbs=["Time", "Overview"], columns=["Employee", "Department", "Today", "Late min"], rows=rows, stats=stats, intro=f"Attendance captured for {dmy(today)}.")


@login_required
def logs(request):
    _guard_time(request)
    qs = AttendanceDay.objects.select_related("employee").order_by("-work_date", "employee__employee_code")
    if request.GET.get("status"):
        qs = qs.filter(status=request.GET["status"])
    rows = []
    for day in qs[:400]:
        clock = "—"
        if day.first_in:
            clock = timezone.localtime(day.first_in).strftime("%H:%M")
            if day.last_out:
                clock += "–" + timezone.localtime(day.last_out).strftime("%H:%M")
        rows.append({"cells": [plain(dmy(day.work_date)), plain(day.employee.full_name, reverse("people:employee", args=[day.employee.employee_code])), status(day.status), plain(clock), plain(day.worked_minutes or "—"), plain(day.late_minutes or "—")]})
    return render_module(
        request,
        title="Attendance logs",
        nav="time",
        crumbs=["Time", "Logs"],
        columns=["Date", "Employee", "Status", "In–out", "Minutes", "Late"],
        rows=rows,
        intro="One row per person per day. Punches roll up into the first in and last out.",
        filters=[{"name": "status", "label": "Status", "selected": request.GET.get("status", ""), "options": list(AttendanceDay.Status.choices)}],
    )


@login_required
def shifts(request):
    _guard_time(request)
    rows = [{"cells": [plain(s.name), plain(s.code), plain(f"{s.start_time:%H:%M}–{s.end_time:%H:%M}"), plain(s.break_minutes), plain(s.grace_minutes)]} for s in Shift.objects.all()]
    return render_module(request, title="Shifts", nav="time", crumbs=["Time", "Shifts"], columns=["Shift", "Code", "Hours", "Break (min)", "Grace (min)"], rows=rows, intro="Shifts drive late marks and expected hours.")


@login_required
def assignments(request):
    _guard_time(request)
    rows = []
    for item in ShiftAssignment.objects.select_related("employee", "shift", "weekly_off"):
        rows.append({"cells": [plain(item.employee.full_name), plain(item.shift.name), plain(item.weekly_off.name), plain(dmy(item.effective_from)), plain(dmy(item.effective_to) if item.effective_to else "Open")]})
    return render_module(request, title="Shift assignments", nav="time", crumbs=["Time", "Shift assignments"], columns=["Employee", "Shift", "Weekly off", "From", "To"], rows=rows, intro="Who is expected on which shift.")


@login_required
def weekly_offs(request):
    _guard_time(request)
    rows = []
    names = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    for pattern in WeeklyOffPattern.objects.prefetch_related("days"):
        days = ", ".join(names[day.weekday] for day in pattern.days.all())
        rows.append({"cells": [plain(pattern.name), plain(days)]})
    return render_module(request, title="Weekly offs", nav="time", crumbs=["Time", "Weekly offs"], columns=["Pattern", "Days"], rows=rows, intro="Weekly off patterns. Weekdays are stored as rows, not a comma-separated list.")


@login_required
def regularization(request):
    _guard_time(request)
    rows = []
    for item in RegularizationRequest.objects.select_related("employee"):
        rows.append({"cells": [plain(item.employee.full_name), plain(dmy(item.work_date)), plain(f"{item.requested_in:%H:%M}–{item.requested_out:%H:%M}"), plain(item.reason), status(item.status)]})
    return render_module(request, title="Regularization", nav="time", crumbs=["Time", "Regularization"], columns=["Employee", "Date", "Requested", "Reason", "Status"], rows=rows, intro="Missed punches waiting for a manager.")


@login_required
def remote(request):
    _guard_time(request)
    rows = []
    for item in RemoteWorkRequest.objects.select_related("employee"):
        rows.append({"cells": [plain(item.employee.full_name), plain(item.get_kind_display()), plain(dmy(item.start_date)), plain(dmy(item.end_date)), plain(item.reason), status(item.status)]})
    return render_module(request, title="WFH and on duty", nav="time", crumbs=["Time", "WFH & on duty"], columns=["Employee", "Type", "From", "To", "Reason", "Status"], rows=rows, intro="Work from home and on-duty requests.")


@login_required
def partial(request):
    _guard_time(request)
    rows = [{"cells": [plain(i.employee.full_name), plain(dmy(i.work_date)), plain(f"{i.from_time:%H:%M}–{i.to_time:%H:%M}"), plain(i.reason), status(i.status)]} for i in PartialDayRequest.objects.select_related("employee")]
    return render_module(request, title="Partial days", nav="time", crumbs=["Time", "Partial days"], columns=["Employee", "Date", "Hours", "Reason", "Status"], rows=rows, intro="Short permissions during a working day.")


@login_required
def overtime(request):
    _guard_time(request)
    rows = [{"cells": [plain(i.employee.full_name), plain(dmy(i.work_date)), plain(i.minutes), plain(inr(i.amount)), plain(i.reason), status(i.status)]} for i in OvertimeRequest.objects.select_related("employee")]
    return render_module(request, title="Overtime", nav="time", crumbs=["Time", "Overtime"], columns=["Employee", "Date", "Minutes", "Amount", "Reason", "Status"], rows=rows, intro="Approved overtime can be pulled into the open payroll cycle.")


@login_required
def penalization(request):
    _guard_time(request)
    rows = [{"cells": [plain(p.name), plain(p.late_grace_minutes), plain(p.late_incidents_before_lop), plain(p.lop_days), status("active" if p.is_default else "draft")]} for p in PenalizationPolicy.objects.all()]
    policies = [{"cells": [plain(p.name), plain(p.multiplier), plain(p.minimum_minutes), status("active" if p.is_default else "draft")]} for p in OvertimePolicy.objects.all()]
    return render_module(request, title="Penalization", nav="time", crumbs=["Time", "Penalization"], columns=["Policy", "Grace min", "Lates before LOP", "LOP days", "Default"], rows=rows, intro="Late-coming rules. Overtime multipliers live on the overtime policy records.")


@login_required
def holidays(request):
    _guard_time(request)
    rows = [{"cells": [plain(h.calendar.name), plain(h.name), plain(dmy(h.holiday_date)), status("optional" if h.is_optional else "closed")]} for h in Holiday.objects.select_related("calendar")]
    return render_module(request, title="Holidays", nav="time", crumbs=["Time", "Holidays"], columns=["Calendar", "Holiday", "Date", "Kind"], rows=rows, intro="Company holiday calendar. Optional holidays are marked separately.")


@login_required
def capture(request):
    _guard_time(request)
    setting = CaptureSetting.objects.first()
    if request.method == "POST" and setting:
        setting.web_clock_enabled = bool(request.POST.get("web_clock_enabled"))
        setting.remote_clock_enabled = bool(request.POST.get("remote_clock_enabled"))
        setting.require_remote_note = bool(request.POST.get("require_remote_note"))
        setting.allow_partial_day = bool(request.POST.get("allow_partial_day"))
        setting.save()
        messages.success(request, "Capture settings saved.")
        return redirect("attendance:capture")
    rows = []
    if setting:
        rows = [{"cells": [plain("Web clock"), status("active" if setting.web_clock_enabled else "closed")], "actions": []}]
    return render_module(
        request,
        title="Capture settings",
        nav="time",
        crumbs=["Time", "Capture"],
        columns=["Control", "State"],
        rows=[
            {"cells": [plain("Web clock-in"), status("active" if setting and setting.web_clock_enabled else "closed")]},
            {"cells": [plain("Remote clock-in"), status("active" if setting and setting.remote_clock_enabled else "closed")]},
            {"cells": [plain("Note required for remote"), status("active" if setting and setting.require_remote_note else "closed")]},
            {"cells": [plain("Partial day requests"), status("active" if setting and setting.allow_partial_day else "closed")]},
        ] if setting else [],
        intro="How people are allowed to record time. Change these from Settings → Attendance as well.",
        empty="Capture settings have not been created.",
    )


@login_required
def clock(request):
    employee = current_employee(request.user)
    if request.method != "POST" or employee is None:
        return redirect("portal:home")
    direction = request.POST.get("direction", "in")
    source = request.POST.get("source", "web")
    note = request.POST.get("note", "")
    record_punch(employee, direction, source=source, note=note)
    messages.success(request, "Clocked in." if direction == "in" else "Clocked out.")
    return redirect(safe_next(request, reverse("me:attendance")))


@login_required
def request_regularization(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        RegularizationRequest.objects.create(
            employee=employee,
            work_date=request.POST.get("work_date"),
            requested_in=request.POST.get("requested_in"),
            requested_out=request.POST.get("requested_out"),
            reason=request.POST.get("reason", ""),
            approver=employee.manager,
        )
        messages.success(request, "Regularization sent to your manager.")
    return redirect(safe_next(request, reverse("me:attendance")))


@login_required
def request_remote(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        reason = (request.POST.get("reason") or "").strip()
        portion = {"full": "Full day", "first": "First half", "second": "Second half"}.get(request.POST.get("portion"), "Full day")
        bits = [portion]
        if request.POST.get("hourly") == "yes":
            bits.append("Hourly on duty")
        if reason:
            bits.append(reason)
        reason = " · ".join(bits)
        upload = request.FILES.get("attachment")
        if upload:
            reason = f"{upload.name}\n{reason}".strip()
        notify = request.POST.get("notify")
        approver = employee.manager
        if notify:
            from apps.people.models import Employee
            approver = Employee.objects.filter(pk=notify).first() or approver
        RemoteWorkRequest.objects.create(
            employee=employee,
            kind=request.POST.get("kind", "wfh"),
            start_date=request.POST.get("start_date"),
            end_date=request.POST.get("end_date") or request.POST.get("start_date"),
            reason=reason,
            approver=approver,
        )
        messages.success(request, "Request sent to your manager.")
    return redirect(safe_next(request, reverse("me:attendance")))


@login_required
def request_partial(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        from datetime import datetime, timedelta
        from apps.people.models import Employee
        leave_at = request.POST.get("leave_at") or request.POST.get("from_time")
        minutes = int(request.POST.get("minutes") or 0)
        if leave_at and minutes and not request.POST.get("to_time"):
            start = None
            for fmt in ("%H:%M", "%H:%M:%S"):
                try:
                    start = datetime.strptime(leave_at, fmt)
                    break
                except ValueError:
                    continue
            if start is None:
                start = datetime.strptime("09:30", "%H:%M")
            from_time = start.strftime("%H:%M")
            to_time = (start + timedelta(minutes=minutes)).strftime("%H:%M")
        else:
            from_time = request.POST.get("from_time") or leave_at
            to_time = request.POST.get("to_time") or from_time
        notify = request.POST.get("notify")
        approver = Employee.objects.filter(pk=notify).first() if notify else employee.manager
        PartialDayRequest.objects.create(
            employee=employee,
            work_date=request.POST.get("work_date"),
            from_time=from_time,
            to_time=to_time,
            reason=request.POST.get("reason", "Intervening time-off"),
            approver=approver or employee.manager,
        )
        messages.success(request, "Partial day request sent.")
    return redirect(safe_next(request, reverse("me:attendance")))


@login_required
def request_overtime(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        OvertimeRequest.objects.create(
            employee=employee,
            work_date=request.POST.get("work_date"),
            minutes=int(request.POST.get("minutes") or 0),
            reason=request.POST.get("reason", ""),
            approver=employee.manager,
        )
        messages.success(request, "Overtime request sent.")
    return redirect(f"{reverse('me:attendance')}?tab=log")


@login_required
def decide_regularization(request, pk):
    item = get_object_or_404(RegularizationRequest, pk=pk)
    response = _finish(request, item, "approved", "rejected", "Regularization approved.")
    if item.status == "approved":
        stamp_in = datetime.combine(item.work_date, item.requested_in)
        stamp_out = datetime.combine(item.work_date, item.requested_out)
        stamp_in = timezone.make_aware(stamp_in, timezone.get_current_timezone())
        stamp_out = timezone.make_aware(stamp_out, timezone.get_current_timezone())
        day, _ = AttendanceDay.objects.get_or_create(employee=item.employee, work_date=item.work_date, defaults={"status": "present"})
        day.first_in = stamp_in
        day.last_out = stamp_out
        day.status = AttendanceDay.Status.PRESENT
        day.worked_minutes = max(int((stamp_out - stamp_in).total_seconds() // 60) - 60, 0)
        day.note = "Regularized"
        day.save()
    return response


@login_required
def decide_remote(request, pk):
    item = get_object_or_404(RemoteWorkRequest, pk=pk)
    return _finish(request, item, "approved", "rejected", "Remote work approved.")


@login_required
def decide_partial(request, pk):
    item = get_object_or_404(PartialDayRequest, pk=pk)
    return _finish(request, item, "approved", "rejected", "Partial day approved.")


@login_required
def decide_overtime(request, pk):
    item = get_object_or_404(OvertimeRequest, pk=pk)
    response = _finish(request, item, "approved", "rejected", "Overtime approved.")
    if item.status == "approved" and not item.amount:
        from apps.payroll.models import EmployeeSalaryLine

        basic = EmployeeSalaryLine.objects.filter(salary__employee=item.employee, salary__is_current=True, component__code="basic").first()
        if basic:
            hourly = (basic.monthly_amount / 22) / 8
            item.amount = (hourly * (item.minutes / 60) * 1.5).quantize(basic.monthly_amount)
            item.save(update_fields=["amount"])
    return response
