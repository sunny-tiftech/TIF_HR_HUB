import calendar
import csv
import io
from datetime import datetime, timedelta
from decimal import Decimal, InvalidOperation

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.http import HttpResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.attendance.models import AttendanceDay, AttendancePunch, PartialDayRequest, RegularizationRequest, RemoteWorkRequest, ShiftAssignment
from apps.attendance.services import assignment_on, punches_on
from apps.core.access import current_employee, has_perm
from apps.engage.models import Post
from apps.organization.models import Company, Holiday, HolidayCalendar, OvertimePolicy
from apps.people.models import Employee
from apps.core.money import dmy, inr
from apps.core.present import plain, qtabs, render_module, status
from apps.expenses.models import AdvanceRequest, ExpenseCategory, ExpenseClaim, ExpenseItem, ExpensePolicy, TravelRequest
from apps.leave.models import LeaveBalance, LeaveRequest, LeaveType
from apps.payroll.models import EmployeeSalary, Loan, Payslip, SalaryRevision
from apps.people.models import (
    EmergencyContact,
    EmployeeAddress,
    EmployeeBank,
    EmployeeEducation,
    EmployeeExperience,
    EmployeePersonal,
    ProfileChangeRequest,
    WelcomeAnswer,
)
from apps.performance.models import AgendaTemplate, EmployeeSkill, Feedback, Goal, KeyResult, OneOnOne, PerformancePlan, Review, Skill
from apps.psa.models import Project, Timesheet, TimesheetEntry


def _need(request):
    employee = current_employee(request.user)
    return employee


def _hm(minutes):
    minutes = minutes or 0
    return f"{minutes // 60}h {minutes % 60:02d}m"


def _month_shift(year, month, delta):
    month += delta
    while month < 1:
        month += 12
        year -= 1
    while month > 12:
        month -= 12
        year += 1
    return year, month


def _attendance_board(employee, request, today):
    stats_span = request.GET.get("stats", "week")
    if stats_span == "month":
        stats_start, stats_end = today - timedelta(days=29), today
    else:
        this_monday = today - timedelta(days=today.weekday())
        stats_start, stats_end = this_monday - timedelta(days=7), this_monday - timedelta(days=1)
    team = list(employee.direct_reports.exclude(employment_status="exited"))
    if not team and employee.department_id:
        team = list(Employee.objects.filter(department=employee.department).exclude(pk=employee.pk).exclude(employment_status="exited")[:12])
    me_stats = _span_stats([employee], stats_start, stats_end)
    team_stats = _span_stats(team or [employee], stats_start, stats_end)
    view = request.GET.get("view", "log")
    year = int(request.GET.get("year", today.year))
    month = int(request.GET.get("month", today.month))
    period = request.GET.get("period", "30")
    if period == "30":
        start, end = today - timedelta(days=29), today
    else:
        year_s, month_s = (int(part) for part in period.split("-"))
        start = datetime(year_s, month_s, 1).date()
        end = datetime(year_s, month_s, calendar.monthrange(year_s, month_s)[1]).date()
        if end > today:
            end = today
    marks = {row.work_date: row for row in AttendanceDay.objects.filter(employee=employee, work_date__gte=start, work_date__lte=end)}
    holidays = set(Holiday.objects.filter(holiday_date__gte=start, holiday_date__lte=end).values_list("holiday_date", flat=True))
    rows = []
    cursor = end
    while cursor >= start:
        mark = marks.get(cursor)
        if cursor in holidays:
            kind, label = "holiday", "Holiday"
        elif cursor.weekday() >= 5:
            kind, label = "week_off", "Full day Weekly-off"
        elif mark is None:
            kind, label = "empty", "No Time Entries Logged"
        else:
            kind, label = mark.status, mark.get_status_display()
        late = ""
        if kind in {"week_off", "holiday"}:
            late = "Comp-off / overtime" if mark and mark.first_in else ""
        elif mark and mark.late_minutes:
            late = f"{mark.late_minutes} min late"
        elif mark and mark.first_in:
            late = "On time"
        rows.append({
            "date": cursor,
            "kind": kind,
            "label": label,
            "effective": _hm(mark.worked_minutes) if mark and mark.worked_minutes else "0h 0m",
            "gross": _hm(mark.worked_minutes) if mark and mark.worked_minutes else "0h 0m",
            "late": late,
            "has_log": bool(mark and mark.first_in),
        })
        cursor -= timedelta(days=1)
    months = []
    for back in range(0, 7):
        y, m = _month_shift(today.year, today.month, -back)
        months.append({"key": f"{y}-{m:02d}", "label": f"{calendar.month_abbr[m].upper()} {y}", "on": period == f"{y}-{m:02d}"})
    prev_y, prev_m = _month_shift(year, month, -1)
    next_y, next_m = _month_shift(year, month, 1)
    weeks = calendar.Calendar(firstweekday=0).monthdatescalendar(year, month)
    cal_marks = {row.work_date: row for row in AttendanceDay.objects.filter(employee=employee, work_date__year=year, work_date__month=month)}
    cal_holidays = set(Holiday.objects.filter(holiday_date__year=year, holiday_date__month=month).values_list("holiday_date", flat=True))
    punches = list(punches_on(employee, today))
    assignment = assignment_on(employee, today)
    worked = 0
    today_mark = AttendanceDay.objects.filter(employee=employee, work_date=today).first()
    if today_mark and today_mark.worked_minutes:
        worked = today_mark.worked_minutes
    return {
        "stats_span": stats_span,
        "me_stats": me_stats,
        "team_stats": team_stats,
        "view": view,
        "rows": rows,
        "period": period,
        "months": months,
        "weeks": weeks,
        "cal_marks": cal_marks,
        "cal_holidays": cal_holidays,
        "year": year,
        "month": month,
        "month_name": calendar.month_name[month],
        "prev_year": prev_y,
        "prev_month": prev_m,
        "next_year": next_y,
        "next_month": next_m,
        "next_direction": "out" if punches and punches[-1].direction == "in" else "in",
        "assignment": assignment,
        "worked_label": _hm(worked),
        "colleagues": Employee.objects.exclude(pk=employee.pk).exclude(employment_status="exited").order_by("first_name"),
        "today": today,
        "weekdays": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
        "reg_left": _reg_left(employee, today),
        "wfh_left": _wfh_left(employee, today),
        "leave_types": _leave_choices(employee),
    }


def _reg_left(employee, today):
    used = RegularizationRequest.objects.filter(employee=employee, work_date__year=today.year, work_date__month=today.month).exclude(status="rejected").count()
    return max(0, 5 - used)


def _wfh_left(employee, today):
    used = 0
    for item in RemoteWorkRequest.objects.filter(employee=employee, kind="wfh", start_date__year=today.year).exclude(status="rejected"):
        used += (item.end_date - item.start_date).days + 1
    return max(0, 12 - used)


def _leave_choices(employee):
    from apps.leave.services import is_eligible, sync_statutory_leave

    sync_statutory_leave()
    codes = ["casual", "paid", "sick", "unpaid", "comp_off", "maternity", "paternity"]
    types = list(LeaveType.objects.filter(code__in=codes).order_by("name"))
    return [item for item in types if employee is None or is_eligible(employee, item)]


def _span_stats(people, start, end):
    if not people:
        return {"hours": "0h 00m", "ontime": 0}
    rows = AttendanceDay.objects.filter(employee__in=people, work_date__gte=start, work_date__lte=end)
    minutes = sum(row.worked_minutes or 0 for row in rows)
    present = [row for row in rows if row.status in {"present", "wfh", "on_duty", "half_day"}]
    on_time = [row for row in present if not row.late_minutes]
    days = max((end - start).days + 1, 1)
    per_person = minutes / max(len(people), 1) / days
    percent = int(len(on_time) * 100 / len(present)) if present else 0
    return {"hours": _hm(int(per_person)), "ontime": percent}


@login_required
def attendance(request):
    employee = _need(request)
    if request.method == "POST" and employee and request.POST.get("op") == "leave":
        return _apply_log_leave(request, employee)
    tabs, current = qtabs(request, "me:attendance", [
        ("log", "Log"), ("calendar", "Calendar"), ("regularization", "Regularization"), ("shift", "Shift"), ("remote", "WFH & on duty"), ("partial", "Partial day"), ("policy", "Policy"),
    ], "log")
    today = timezone.localdate()
    context = {"page_title": "My attendance", "tabs": tabs, "current": current, "crumbs": ["Me", "Attendance"], "employee": employee, "today": today}
    if employee and current == "log":
        context.update(_attendance_board(employee, request, today))
    elif employee and current == "calendar":
        year = int(request.GET.get("year", today.year))
        month = int(request.GET.get("month", today.month))
        marks = {day.work_date: day for day in AttendanceDay.objects.filter(employee=employee, work_date__year=year, work_date__month=month)}
        weeks = calendar.Calendar(firstweekday=0).monthdatescalendar(year, month)
        prev_y, prev_m = _month_shift(year, month, -1)
        next_y, next_m = _month_shift(year, month, 1)
        context.update({"weeks": weeks, "marks": marks, "year": year, "month": month, "month_name": calendar.month_name[month], "prev_year": prev_y, "prev_month": prev_m, "next_year": next_y, "next_month": next_m, "view": "calendar"})
    elif employee and current == "regularization":
        context["items"] = RegularizationRequest.objects.filter(employee=employee)
    elif employee and current == "shift":
        context["assignment"] = assignment_on(employee, today)
        context["history"] = ShiftAssignment.objects.filter(employee=employee).select_related("shift", "weekly_off")
    elif employee and current == "remote":
        context["items"] = RemoteWorkRequest.objects.filter(employee=employee)
    elif employee and current == "partial":
        context["items"] = PartialDayRequest.objects.filter(employee=employee)
    return render(request, "portal/me_attendance.html", context)


def _apply_log_leave(request, employee):
    start_raw = request.POST.get("start_date") or ""
    end_raw = request.POST.get("end_date") or ""
    try:
        start = datetime.strptime(start_raw, "%Y-%m-%d").date()
        end = datetime.strptime(end_raw, "%Y-%m-%d").date()
    except ValueError:
        messages.error(request, "Choose a start and end date.")
        return redirect("me:attendance")
    leave_type = LeaveType.objects.filter(pk=request.POST.get("leave_type")).first()
    reason = (request.POST.get("reason") or "").strip()
    if leave_type is None or sum(char.isalnum() for char in reason) < 3:
        messages.error(request, "Choose a leave type and write a short note.")
        return redirect("me:attendance")
    from apps.leave.services import apply_leave

    try:
        apply_leave(employee=employee, leave_type=leave_type, start=start, end=end, session=request.POST.get("session") or "full", reason=reason)
    except (ValueError, LeaveBalance.DoesNotExist) as exc:
        messages.error(request, str(exc) or "No balance is open for that leave type.")
    else:
        messages.success(request, "Leave request sent to your manager.")
    return redirect("me:attendance")


from apps.leave.policy_copy import LEAVE_POLICY, LEGEND


def _leave_board(employee, year):
    from apps.leave.services import is_eligible, sync_statutory_leave

    sync_statutory_leave()
    balances = list(LeaveBalance.objects.filter(employee=employee, year=year).select_related("leave_type"))
    by_code = {row.leave_type.code: row for row in balances}
    requests = list(LeaveRequest.objects.filter(employee=employee, start_date__year=year).select_related("leave_type", "approver"))
    pending = [item for item in requests if item.status == "pending"]
    approved = [item for item in requests if item.status == "approved"]
    week = [0] * 7
    months = [0] * 12
    for item in approved:
        cursor = item.start_date
        while cursor <= item.end_date and cursor.year == year:
            week[cursor.weekday()] += 1
            months[cursor.month - 1] += 1
            cursor += timedelta(days=1)
    cards = []
    for code in ("casual", "paid", "sick", "unpaid", "maternity", "paternity", "comp_off"):
        row = by_code.get(code)
        leave_type = row.leave_type if row else None
        if leave_type is None:
            leave_type = LeaveType.objects.filter(code=code).first()
        if leave_type is None or not is_eligible(employee, leave_type):
            continue
        quota = leave_type.annual_quota or 0
        available = row.available if row else 0
        used = row.used if row else 0
        accrued = row.accrued if row else 0
        opening = row.opening if row else 0
        percent = int(available * 100 / quota) if quota else 0
        cards.append({
            "type": leave_type,
            "available": available,
            "used": used,
            "accrued": accrued,
            "opening": opening,
            "quota": quota,
            "percent": max(0, min(100, percent)),
            "has_balance": row is not None,
        })
    shown = {card["type"].code for card in cards}
    others = [row for row in balances if row.leave_type.code not in shown]
    consumed = [{"name": row.leave_type.name, "used": row.used, "color": row.leave_type.color} for row in balances if row.used]
    return {
        "year": year,
        "cards": cards,
        "others": others,
        "pending": pending,
        "requests": requests,
        "week_bars": [{"label": label, "count": count} for label, count in zip(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], week)],
        "week_max": max(week) or 1,
        "month_bars": [{"label": calendar.month_abbr[index + 1], "count": count} for index, count in enumerate(months)],
        "month_max": max(months) or 1,
        "consumed": consumed,
        "policy_types": [(item.code, item.name) for item in LeaveType.objects.all()],
    }


def _policy_view(code, year, employee):
    leave_type = LeaveType.objects.filter(code=code).first()
    if leave_type is None:
        return "casual", dict(LEAVE_POLICY["casual"])
    balance = None
    if leave_type and employee:
        balance = LeaveBalance.objects.filter(employee=employee, leave_type=leave_type, year=year).first()
    if code in LEAVE_POLICY:
        policy = dict(LEAVE_POLICY[code])
        if leave_type and leave_type.policy_summary:
            policy["summary"] = leave_type.policy_summary
        if balance:
            quota = leave_type.annual_quota or balance.opening or 0
            policy["available"] = balance.available
            policy["quota_line"] = (
                f"You are allocated a total of {quota} days of leave in a year beginning Jan {year} till Dec {year}. "
                f"Used {balance.used}, pending {balance.pending}, available {balance.available}."
            )
            running = balance.opening + balance.accrued
            rows = [(f"01 Jan {year}", str(running), str(running))]
            requests = LeaveRequest.objects.filter(
                employee=employee, leave_type=leave_type, status="approved", start_date__year=year
            ).order_by("start_date")
            for item in requests:
                running -= item.days
                rows.append((item.start_date.strftime("%d %b %Y"), f"-{item.days}", str(running)))
            policy["rows"] = list(reversed(rows))
        return code, policy
    quota = leave_type.annual_quota if leave_type else 0
    summary = leave_type.policy_summary if leave_type and leave_type.policy_summary else f"{leave_type.name} follows the yearly count set by the company."
    return leave_type.code, {
        "name": leave_type.name,
        "color": leave_type.color,
        "summary": summary,
        "available": balance.available if balance else 0,
        "quota_line": f"You are allocated a total of {quota} days of leave in a year beginning Jan {year} till Dec {year}.",
        "apply_intro": f"{leave_type.name} can be applied by you or by your manager.",
        "apply_note": "Half day is allowed." if leave_type.allow_half_day else "Full days only.",
        "restrictions": ["This leave requires approval before it is deducted."] if leave_type.requires_approval else ["This leave does not require approval."],
        "after_joining": "You can consume this leave after your joining date.",
    }


@login_required
def leave(request):
    employee = _need(request)
    tabs, current = qtabs(request, "me:leave", [("balances", "Summary"), ("policy", "Policy"), ("history", "History"), ("team", "Team calendar")], "balances")
    today = timezone.localdate()
    year = int(request.GET.get("year", today.year))
    context = {"page_title": "My leave", "tabs": tabs, "current": current, "crumbs": ["Me", "Leave"], "employee": employee, "today": today, "year": year}
    if not employee:
        return render(request, "portal/me_leave.html", context)
    if current in {"balances", "policy", "history"}:
        context.update(_leave_board(employee, year))
    if current == "policy":
        code, policy = _policy_view(request.GET.get("type", "casual"), year, employee)
        context["policy_code"] = code
        context["policy"] = policy
        context["legend"] = LEGEND
    elif current == "history":
        items = LeaveRequest.objects.filter(employee=employee, start_date__year=year).select_related("leave_type", "approver")
        chosen = request.GET.get("leave_type")
        status = request.GET.get("status")
        if chosen:
            items = items.filter(leave_type__code=chosen)
        if status:
            items = items.filter(status=status)
        context["items"] = items
        context["chosen_type"] = chosen or ""
        context["chosen_status"] = status or ""
    elif current == "team":
        report_ids = list(employee.direct_reports.values_list("id", flat=True))
        ids = report_ids + [employee.id]
        if employee.manager_id:
            ids.append(employee.manager_id)
            ids += list(Employee_siblings(employee))
        context["items"] = LeaveRequest.objects.filter(employee_id__in=ids, status__in=["pending", "approved"], start_date__gte=today - timedelta(days=7)).select_related("employee", "leave_type")
    return render(request, "portal/me_leave.html", context)


def Employee_siblings(employee):
    if not employee.manager_id:
        return []
    return employee.manager.direct_reports.exclude(pk=employee.pk).values_list("id", flat=True)


@login_required
def timesheet(request):
    employee = _need(request)
    pairs = [("week", "This week"), ("history", "Earlier weeks"), ("add", "Add timesheet")]
    tabs, current = qtabs(request, "me:timesheet", pairs, "week")
    if current not in {key for key, _ in pairs}:
        current = "week"
        tabs = [{**tab, "active": tab["key"] == "week"} for tab in tabs]
    today = timezone.localdate()
    week = today - timedelta(days=today.weekday())
    sheet = None
    if employee:
        sheet, _ = Timesheet.objects.get_or_create(employee=employee, week_start=week, defaults={"approver": employee.manager, "status": Timesheet.Status.DRAFT})
    editable = bool(sheet and sheet.status in (Timesheet.Status.DRAFT, Timesheet.Status.REJECTED))
    if request.method == "POST" and editable:
        if request.POST.get("op") == "add":
            try:
                hours = Decimal(request.POST.get("hours") or "0")
                work_date = datetime.strptime(request.POST.get("work_date") or "", "%Y-%m-%d").date()
            except (InvalidOperation, ValueError):
                messages.error(request, "Enter a date in this week and the hours worked.")
                return redirect(f"{reverse('me:timesheet')}?tab=add")
            if work_date < sheet.week_start or work_date > sheet.week_start + timedelta(days=6):
                messages.error(request, "The date has to fall in the current week.")
                return redirect(f"{reverse('me:timesheet')}?tab=add")
            project = get_object_or_404(Project, pk=request.POST.get("project"), status="active")
            TimesheetEntry.objects.update_or_create(
                timesheet=sheet,
                project=project,
                work_date=work_date,
                defaults={"hours": hours, "note": (request.POST.get("note") or "")[:200]},
            )
            messages.success(request, "Time entry saved.")
            return redirect(f"{reverse('me:timesheet')}?tab=week")
        if request.POST.get("op") == "delete":
            TimesheetEntry.objects.filter(pk=request.POST.get("entry"), timesheet=sheet).delete()
            messages.success(request, "Time entry removed.")
            return redirect(f"{reverse('me:timesheet')}?tab=week")
        if request.POST.get("op") == "submit":
            if not sheet.entries.exists():
                messages.error(request, "Add at least one time entry before submitting the week.")
                return redirect(f"{reverse('me:timesheet')}?tab=week")
            sheet.status = Timesheet.Status.PENDING
            sheet.approver = employee.manager
            sheet.save(update_fields=["status", "approver", "updated_at"])
            messages.success(request, "Timesheet submitted.")
            return redirect(f"{reverse('me:timesheet')}?tab=week")
    history = []
    if employee:
        history = list(Timesheet.objects.filter(employee=employee).exclude(week_start=week).prefetch_related("entries__project__client"))
    entries = list(sheet.entries.select_related("project__client").order_by("work_date", "project__name")) if sheet else []
    return render(request, "portal/me_timesheet.html", {
        "page_title": "Timesheet",
        "tabs": tabs,
        "current": current,
        "crumbs": ["Me", "Timesheet"],
        "sheet": sheet,
        "editable": editable,
        "entries": entries,
        "history": history,
        "projects": Project.objects.filter(status="active").select_related("client"),
        "week_end": sheet.week_start + timedelta(days=6) if sheet else None,
        "employee": employee,
    })


@login_required
def finances(request):
    employee = _need(request)
    tabs, current = qtabs(request, "me:finances", [("salary", "Salary"), ("payslips", "Payslips"), ("tax", "Tax"), ("loans", "Loans"), ("reimbursements", "Reimbursements")], "salary")
    context = {"page_title": "My finances", "tabs": tabs, "current": current, "crumbs": ["Me", "Finances"], "employee": employee}
    if not employee:
        return render(request, "portal/me_finances.html", context)
    context["salary"] = EmployeeSalary.objects.filter(employee=employee, is_current=True).prefetch_related("lines__component").first()
    context["payslips"] = employee.payslips.select_related("cycle")
    context["loans"] = employee.loans.all()
    context["claims"] = ExpenseClaim.objects.filter(employee=employee).prefetch_related("items")
    context["latest"] = context["payslips"].first()
    return render(request, "portal/me_finances.html", context)


def _kra_date(value, fallback):
    text = str(value or "").strip()
    if not text:
        return fallback
    for fmt in ("%Y-%m-%d", "%d %b %Y", "%d/%m/%Y", "%d-%m-%Y"):
        try:
            return datetime.strptime(text, fmt).date()
        except ValueError:
            continue
    return fallback


def _cell(row, *names):
    lookup = {str(key or "").strip().lower(): value for key, value in row.items()}
    for name in names:
        if name in lookup and lookup[name] not in (None, ""):
            return lookup[name]
    return ""


def _sheet_rows(upload):
    name = (upload.name or "").lower()
    if name.endswith(".csv"):
        text = upload.read().decode("utf-8-sig")
        return list(csv.DictReader(io.StringIO(text)))
    book = __import__("openpyxl").load_workbook(upload, data_only=True)
    sheet = book.active
    rows = list(sheet.iter_rows(values_only=True))
    if not rows:
        return []
    headers = [str(cell or "").strip() for cell in rows[0]]
    parsed = []
    for row in rows[1:]:
        if not any(row):
            continue
        parsed.append(dict(zip(headers, row)))
    return parsed


def _save_kra(employee, data, kpis=None, status=None):
    parent = None
    parent_id = data.get("parent")
    if parent_id:
        parent = Goal.objects.filter(pk=parent_id, is_private=False).exclude(employee=employee).first()
        if parent is None and Goal.objects.filter(pk=parent_id, is_private=True).exists():
            raise ValueError("Cannot align parent objectives to a private (only managers) kra.")
    kind = str(data.get("kra_type") or Goal.Kind.INDIVIDUAL).strip().lower()
    if kind not in Goal.Kind.values:
        kind = Goal.Kind.INDIVIDUAL
    progress = str(data.get("progress_type") or Goal.Progress.PERCENTAGE).strip().lower()
    if progress not in Goal.Progress.values:
        progress = Goal.Progress.PERCENTAGE
    direction = str(data.get("direction") or Goal.Direction.INCREASE).strip().lower()
    if direction not in Goal.Direction.values:
        direction = Goal.Direction.INCREASE
    year = int(data.get("timeframe_year") or timezone.localdate().year)
    start = _kra_date(data.get("start_date"), datetime(year, 1, 1).date())
    end = _kra_date(data.get("end_date"), datetime(year, 12, 31).date())
    goal = Goal.objects.create(
        employee=employee,
        parent=parent,
        title=(str(data.get("title") or "KRA")).strip()[:160],
        description=(str(data.get("description") or "")).strip(),
        metric=(str(data.get("metric") or "")).strip()[:120],
        start_date=start,
        due_date=end,
        kra_type=kind,
        timeframe_year=year,
        include_in_reviews=str(data.get("include_in_reviews") or "") in {"1", "yes", "on", "true", "True"},
        progress_type=progress,
        start_value=data.get("start_value") or 0,
        end_value=data.get("end_value") or 100,
        direction=direction,
        auto_update=str(data.get("auto_update") or "") in {"1", "yes", "on", "true", "True"},
        tags=(str(data.get("tags") or "")).strip()[:200],
        is_private=str(data.get("is_private") or "") in {"1", "yes", "on", "true", "True"},
        status=status or Goal.Status.ACTIVE,
    )
    for kpi in kpis or []:
        title = (kpi.get("title") or "").strip()
        if title:
            KeyResult.objects.create(goal=goal, title=title[:160], current_value=kpi.get("start") or goal.start_value, target_value=kpi.get("target") or goal.end_value, unit="%" if goal.progress_type == "percentage" else "")
    return goal


def _perf_back(tab, view=""):
    url = f"{reverse('me:performance')}?tab={tab}"
    if view:
        url += f"&view={view}"
    return url


@login_required
def performance(request):
    employee = _need(request)
    tabs, current = qtabs(
        request,
        "me:performance",
        [("kras", "KRAs"), ("meetings", "1:1 Meetings"), ("feedback", "Feedback"), ("pip", "PIP"), ("reviews", "Reviews"), ("competencies", "Competencies")],
        "kras",
    )
    view = request.GET.get("view") or {
        "meetings": "mine",
        "feedback": "praise_in",
        "pip": "open",
        "reviews": "mine",
    }.get(current, "")
    context = {
        "page_title": "My performance",
        "tabs": tabs,
        "current": current,
        "view": view,
        "crumbs": ["Me", "Performance"],
        "employee": employee,
        "show_form": request.GET.get("form") == "1",
        "tab_menu": current in {"meetings", "feedback", "pip", "reviews"},
    }
    if not employee:
        return render(request, "portal/me_performance.html", context)
    if request.GET.get("download") == "kra":
        response = HttpResponse(content_type="text/csv")
        response["Content-Disposition"] = 'attachment; filename="kra-import.csv"'
        writer = csv.writer(response)
        writer.writerow(["Title", "Description", "Type", "Year", "Start", "End", "Metric", "Start value", "End value", "Direction", "KPI", "Tags", "Include in reviews", "Private"])
        writer.writerow(["Improve customer satisfaction", "Raise the score for delivery and support.", "individual", timezone.localdate().year, f"{timezone.localdate().year}-01-01", f"{timezone.localdate().year}-12-31", "CSAT", "0", "100", "increase", "CSAT above 90", "", "yes", "no"])
        return response
    if request.method == "POST":
        op = request.POST.get("op")
        if op == "kra":
            titles = request.POST.getlist("kpi_title")
            starts = request.POST.getlist("kpi_start")
            targets = request.POST.getlist("kpi_target")
            kpis = [{"title": title, "start": starts[index] if index < len(starts) else 0, "target": targets[index] if index < len(targets) else 100} for index, title in enumerate(titles)]
            try:
                draft = request.POST.get("save") == "draft"
                if not (request.POST.get("title") or "").strip():
                    raise ValueError("Add what you want to achieve.")
                if not draft and not any(item["title"].strip() for item in kpis):
                    raise ValueError("Add at least one KPI.")
                _save_kra(employee, request.POST, kpis, status=Goal.Status.DRAFT if draft else Goal.Status.ACTIVE)
            except ValueError as exc:
                messages.error(request, str(exc))
                return redirect(f"{reverse('me:performance')}?tab=kras&form=1")
            messages.success(request, "KRA added.")
        elif op == "import":
            upload = request.FILES.get("file")
            if not upload:
                messages.error(request, "Choose an Excel or CSV file.")
                return redirect(f"{reverse('me:performance')}?tab=kras&import=1")
            try:
                rows = _sheet_rows(upload)
            except Exception:
                messages.error(request, "That file could not be read. Use the sample columns, as .xlsx or .csv.")
                return redirect(f"{reverse('me:performance')}?tab=kras&import=1")
            saved = 0
            for row in rows:
                title = _cell(row, "title", "what do you want to achieve", "kra")
                if not str(title).strip():
                    continue
                include = _cell(row, "include in reviews", "include_in_reviews") or "yes"
                private = _cell(row, "private", "is_private") or "no"
                goal = _save_kra(employee, {
                    "title": title,
                    "description": _cell(row, "description"),
                    "kra_type": str(_cell(row, "type", "kra type") or "individual").strip().lower(),
                    "timeframe_year": _cell(row, "year", "timeframe") or timezone.localdate().year,
                    "start_date": _cell(row, "start", "start date"),
                    "end_date": _cell(row, "end", "end date"),
                    "metric": _cell(row, "metric", "metric name"),
                    "start_value": _cell(row, "start value") or 0,
                    "end_value": _cell(row, "end value") or 100,
                    "direction": str(_cell(row, "direction") or "increase").strip().lower(),
                    "tags": _cell(row, "tags"),
                    "include_in_reviews": include,
                    "is_private": private,
                    "progress_type": "percentage",
                }, [{"title": str(_cell(row, "kpi") or title), "start": _cell(row, "start value") or 0, "target": _cell(row, "end value") or 100}])
                if goal:
                    saved += 1
            messages.success(request, f"{saved} KRA{'s' if saved != 1 else ''} imported.")
            return redirect(f"{reverse('me:performance')}?tab=kras")
        elif op == "meeting":
            other = get_object_or_404(Employee, pk=request.POST.get("with"))
            when = datetime.fromisoformat(request.POST.get("scheduled_at"))
            if timezone.is_naive(when):
                when = timezone.make_aware(when)
            if employee.manager_id == other.id:
                manager, person = other, employee
            else:
                manager, person = employee, other
            OneOnOne.objects.create(manager=manager, employee=person, scheduled_at=when, agenda=(request.POST.get("agenda") or "").strip())
            messages.success(request, "1:1 meeting scheduled.")
        elif op == "template":
            AgendaTemplate.objects.create(owner=employee, title=(request.POST.get("title") or "Agenda").strip(), body=(request.POST.get("body") or "").strip())
            messages.success(request, "Agenda template saved.")
            return redirect(_perf_back("meetings", "templates"))
        elif op == "note":
            kind = request.POST.get("kind") or Feedback.Kind.FEEDBACK
            is_note = kind == "note"
            Feedback.objects.create(
                author=employee,
                recipient_id=request.POST.get("recipient") or employee.id,
                body=(request.POST.get("body") or "").strip(),
                kind=Feedback.Kind.FEEDBACK if is_note else kind,
                is_internal_note=is_note,
            )
            messages.success(request, "Saved.")
            return redirect(_perf_back("feedback", view))
        return redirect(_perf_back(current, view))
    today = timezone.localdate()
    context["colleagues"] = Employee.objects.exclude(pk=employee.pk).exclude(employment_status=Employee.Status.EXITED).order_by("first_name", "last_name")
    context["goals"] = employee.goals.prefetch_related("key_results")
    context["parent_goals"] = Goal.objects.filter(is_private=False).exclude(employee=employee).select_related("employee")
    context["kra_year"] = today.year
    context["open_panel"] = "import" if request.GET.get("import") == "1" else ("kra" if context["show_form"] else "")
    start = request.GET.get("from") or (today - timedelta(days=15)).isoformat()
    end = request.GET.get("to") or (today + timedelta(days=15)).isoformat()
    context["date_from"] = start
    context["date_to"] = end
    meetings = OneOnOne.objects.filter(models_q(employee)).select_related("manager", "employee")
    try:
        start_dt = timezone.make_aware(datetime.fromisoformat(start))
        end_dt = timezone.make_aware(datetime.fromisoformat(end)) + timedelta(days=1)
        meetings = meetings.filter(scheduled_at__gte=start_dt, scheduled_at__lt=end_dt)
    except ValueError:
        pass
    now = timezone.now()
    context["upcoming"] = [item for item in meetings if item.status == OneOnOne.Status.SCHEDULED and item.scheduled_at >= now]
    context["pending_meetings"] = [item for item in meetings if item.status == OneOnOne.Status.SCHEDULED and item.scheduled_at < now]
    context["completed_meetings"] = [item for item in meetings if item.status == OneOnOne.Status.DONE]
    context["templates"] = AgendaTemplate.objects.filter(owner=employee)
    notes = Feedback.objects.select_related("author", "recipient")
    context["praise_in"] = notes.filter(recipient=employee, kind=Feedback.Kind.PRAISE, is_internal_note=False)
    context["feedback_in"] = notes.filter(recipient=employee, kind=Feedback.Kind.FEEDBACK, is_internal_note=False)
    context["praise_out"] = notes.filter(author=employee, kind=Feedback.Kind.PRAISE, is_internal_note=False)
    context["feedback_out"] = notes.filter(author=employee, kind=Feedback.Kind.FEEDBACK, is_internal_note=False)
    context["internal_notes"] = notes.filter(author=employee, is_internal_note=True)
    plans = employee.performance_plans.all()
    context["plans_open"] = plans.exclude(status=PerformancePlan.Status.COMPLETED)
    context["plans_done"] = plans.filter(status=PerformancePlan.Status.COMPLETED)
    mine = Review.objects.filter(employee=employee).select_related("cycle", "reviewer")
    given = Review.objects.filter(reviewer=employee).select_related("cycle", "employee")
    context["reviews_active"] = [item for item in mine if item.status != Review.Status.RELEASED and item.cycle.status not in ("closed", "released")]
    context["reviews_done"] = [item for item in mine if item not in context["reviews_active"]]
    context["reviews_given"] = given
    skills = EmployeeSkill.objects.filter(employee=employee).select_related("skill")
    context["skills"] = skills
    context["skill_count"] = skills.count()
    context["category_count"] = skills.values("skill__category").distinct().count()
    return render(request, "portal/me_performance.html", context)


def models_q(employee):
    from django.db.models import Q

    return Q(employee=employee) | Q(manager=employee)


def _expense_tabs(request):
    pairs = [("claims", "My claims"), ("new", "New claim"), ("advances", "Advances"), ("travel", "Travel")]
    if has_perm(request.user, "expenses.approve") or has_perm(request.user, "expenses.view"):
        pairs.insert(2, ("approvals", "Approvals"))
    if has_perm(request.user, "expenses.view"):
        pairs.extend([("categories", "Categories"), ("policies", "Policies")])
    return qtabs(request, "me:expenses", pairs, "claims")


def _claim_rows(claims):
    rows = []
    for claim in claims:
        rows.append({"cells": [
            plain(claim.title, f"{reverse('me:expenses')}?tab=claim&pk={claim.pk}"),
            plain(claim.employee.full_name),
            plain(dmy(claim.submitted_on)),
            plain(inr(claim.total_amount)),
            status(claim.status),
        ]})
    return rows


@login_required
def expenses(request):
    employee = _need(request)
    tabs, current = _expense_tabs(request)
    base = {"tabs": tabs, "crumbs": ["Me", "Expenses"]}
    if current == "new":
        if request.method == "POST" and employee:
            claim = ExpenseClaim.objects.create(employee=employee, title=request.POST.get("title") or "Expense", submitted_on=timezone.localdate(), approver=employee.manager, status=ExpenseClaim.Status.PENDING)
            ExpenseItem.objects.create(claim=claim, category_id=request.POST.get("category"), spent_on=request.POST.get("spent_on"), merchant=request.POST.get("merchant", ""), amount=request.POST.get("amount") or 0, note=request.POST.get("note", ""), receipt=request.FILES.get("receipt"))
            messages.success(request, "Claim submitted to your manager.")
            return redirect(f"{reverse('me:expenses')}?tab=claims")
        categories = ExpenseCategory.objects.all()
        return render(request, "ui/form.html", {**base, "page_title": "New claim", "submit_label": "Submit claim", "cancel_href": f"{reverse('me:expenses')}?tab=claims", "multipart": True, "manual": True, "fields": [
            {"name": "title", "label": "Title"},
            {"name": "category", "label": "Category", "options": [(c.pk, c.name) for c in categories]},
            {"name": "spent_on", "label": "Spent on", "type": "date"},
            {"name": "merchant", "label": "Merchant"},
            {"name": "amount", "label": "Amount", "type": "number"},
            {"name": "note", "label": "Note"},
            {"name": "receipt", "label": "Receipt", "type": "file"},
        ]})
    if current == "claim":
        item = get_object_or_404(ExpenseClaim.objects.select_related("employee").prefetch_related("items__category"), pk=request.GET.get("pk"))
        return render(request, "expenses/claim.html", {**base, "page_title": item.title, "claim": item})
    if current == "approvals":
        qs = ExpenseClaim.objects.filter(status=ExpenseClaim.Status.PENDING).select_related("employee").prefetch_related("items")
        if not has_perm(request.user, "expenses.view") and not has_perm(request.user, "people.manage") and employee:
            qs = qs.filter(approver=employee)
        return render_module(request, title="Approvals", nav="me", columns=["Claim", "Employee", "Submitted", "Amount", "Status"], rows=_claim_rows(qs), intro="Pending claims waiting for a decision.", **base)
    if current == "advances":
        if request.method == "POST" and employee:
            AdvanceRequest.objects.create(employee=employee, amount=request.POST.get("amount") or 0, reason=request.POST.get("reason", ""), needed_by=request.POST.get("needed_by"), outstanding=request.POST.get("amount") or 0)
            messages.success(request, "Advance requested.")
            return redirect(f"{reverse('me:expenses')}?tab=advances")
        qs = AdvanceRequest.objects.all() if has_perm(request.user, "expenses.view") else AdvanceRequest.objects.filter(employee=employee)
        rows = [{"cells": [plain(a.employee.full_name), plain(inr(a.amount)), plain(inr(a.outstanding)), plain(dmy(a.needed_by)), plain(a.reason), status(a.status)]} for a in qs.select_related("employee")]
        show_form = request.GET.get("form") == "new"
        return render_module(request, title="Advances", nav="me", columns=["Employee", "Amount", "Outstanding", "Needed by", "Reason", "Status"], rows=rows, intro="Cash advances and what is still outstanding.", actions=[{"label": "Request advance", "href": f"{reverse('me:expenses')}?tab=advances&form=new"}], **base) if not show_form else render(request, "ui/form.html", {**base, "page_title": "Request advance", "submit_label": "Request", "cancel_href": f"{reverse('me:expenses')}?tab=advances", "manual": True, "fields": [
            {"name": "amount", "label": "Amount", "type": "number"},
            {"name": "needed_by", "label": "Needed by", "type": "date"},
            {"name": "reason", "label": "Reason", "textarea": True},
        ]})
    if current == "travel":
        if request.method == "POST" and employee:
            TravelRequest.objects.create(employee=employee, origin=request.POST.get("origin", ""), destination=request.POST.get("destination", ""), depart_on=request.POST.get("depart_on"), return_on=request.POST.get("return_on"), mode=request.POST.get("mode", "flight"), estimate=request.POST.get("estimate") or 0, purpose=request.POST.get("purpose", ""))
            messages.success(request, "Travel request submitted.")
            return redirect(f"{reverse('me:expenses')}?tab=travel")
        qs = TravelRequest.objects.all() if has_perm(request.user, "expenses.view") else TravelRequest.objects.filter(employee=employee)
        rows = [{"cells": [plain(t.employee.full_name), plain(f"{t.origin} → {t.destination}"), plain(t.get_mode_display()), plain(dmy(t.depart_on)), plain(inr(t.estimate)), status(t.status)]} for t in qs.select_related("employee")]
        if request.GET.get("form") == "new":
            return render(request, "ui/form.html", {**base, "page_title": "Request travel", "submit_label": "Submit", "cancel_href": f"{reverse('me:expenses')}?tab=travel", "manual": True, "fields": [
                {"name": "origin", "label": "From"},
                {"name": "destination", "label": "To"},
                {"name": "depart_on", "label": "Depart", "type": "date"},
                {"name": "return_on", "label": "Return", "type": "date"},
                {"name": "mode", "label": "Mode", "options": list(TravelRequest.Mode.choices)},
                {"name": "estimate", "label": "Estimate", "type": "number"},
                {"name": "purpose", "label": "Purpose", "textarea": True},
            ]})
        return render_module(request, title="Travel", nav="me", columns=["Employee", "Route", "Mode", "Departs", "Estimate", "Status"], rows=rows, intro="Travel requests before the expense is incurred.", actions=[{"label": "Request travel", "href": f"{reverse('me:expenses')}?tab=travel&form=new"}], **base)
    if current == "categories":
        rows = [{"cells": [plain(c.name), plain(c.code)]} for c in ExpenseCategory.objects.all()]
        return render_module(request, title="Categories", nav="me", columns=["Category", "Code"], rows=rows, intro="Categories used on every expense line.", **base)
    if current == "policies":
        rows = [{"cells": [plain(p.category.name), plain(inr(p.max_amount)), status("required" if p.receipt_required else "optional"), plain(p.description)]} for p in ExpensePolicy.objects.select_related("category")]
        return render_module(request, title="Policies", nav="me", columns=["Category", "Max amount", "Receipt", "Rule"], rows=rows, intro="Limits and receipt rules per category.", **base)
    claims = ExpenseClaim.objects.filter(employee=employee).prefetch_related("items") if employee else ExpenseClaim.objects.none()
    return render_module(request, title="My claims", nav="me", columns=["Claim", "Employee", "Submitted", "Amount", "Status"], rows=_claim_rows(claims), intro="Claims you have submitted.", actions=[{"label": "New claim", "href": f"{reverse('me:expenses')}?tab=new"}], **base)


@login_required
def documents(request):
    from apps.people.models import DocumentType, EmployeeDocument
    from apps.people.services import ensure_document_catalog

    employee = _need(request)
    ensure_document_catalog()
    if request.method == "POST" and employee:
        doc_type = get_object_or_404(DocumentType, pk=request.POST.get("document_type"))
        upload = request.FILES.get("file")
        if not upload:
            messages.error(request, "Choose a file to attach.")
        else:
            EmployeeDocument.objects.create(
                employee=employee,
                document_type=doc_type,
                title=(request.POST.get("title") or doc_type.name)[:160],
                file=upload,
                identifier=(request.POST.get("identifier") or "")[:60],
                issued_on=request.POST.get("issued_on") or None,
                expires_on=request.POST.get("expires_on") or None,
            )
            messages.success(request, f"{doc_type.name} attached.")
        folder = request.POST.get("folder") or "pending"
        return redirect(f"{reverse('me:documents')}?folder={folder}")
    types = list(DocumentType.objects.all())
    uploaded = list(employee.documents.select_related("document_type")) if employee else []
    filed = {row.document_type_id for row in uploaded if row.file}
    query = (request.GET.get("q") or "").strip().lower()
    folder = request.GET.get("folder") or "pending"
    folders = []
    for name in dict.fromkeys(item.folder for item in types):
        slots = [item for item in types if item.folder == name]
        if query and query not in name.lower() and not any(query in item.name.lower() for item in slots):
            continue
        folders.append({"name": name, "count": len(slots), "slots": slots})
    pending = [item for item in types if item.is_mandatory and item.pk not in filed]
    if query:
        pending = [item for item in pending if query in item.name.lower() or query in item.folder.lower()]
    selected = next((item for item in folders if item["name"] == folder), None)
    adding = DocumentType.objects.filter(code=request.GET.get("add") or "").first()
    day_start = timezone.now().replace(hour=0, minute=0, second=0, microsecond=0)
    return render(request, "portal/me_documents.html", {
        "page_title": employee.full_name if employee else "My documents",
        "documents": uploaded,
        "folders": folders,
        "pending": pending,
        "folder": folder,
        "selected": selected,
        "adding": adding,
        "query": request.GET.get("q") or "",
        "crumbs": ["Me", "Documents"],
        "employee": employee,
        "section": "documents",
        "in_today": bool(employee and AttendancePunch.objects.filter(employee=employee, punched_at__gte=day_start, direction="in").exists()),
    })


def _profile_back(request, tab):
    view = request.POST.get("view") or request.GET.get("view") or "summary"
    if view not in {"summary", "timeline", "wall"}:
        view = "summary"
    return redirect(f"{reverse('me:profile')}?tab={tab}&view={view}")


def _posted_date(value):
    value = (value or "").strip()
    if not value:
        return None
    try:
        return datetime.strptime(value, "%Y-%m-%d").date()
    except ValueError:
        return None


def _ordinal(number):
    if 10 <= number % 100 <= 20:
        suffix = "th"
    else:
        suffix = {1: "st", 2: "nd", 3: "rd"}.get(number % 10, "th")
    return f"{number}{suffix}"


def _timeline(employee, today):
    events = [(employee.date_of_joining, "joined", "Joined", employee.business_unit.name)]
    if employee.probation_end:
        if employee.probation_end <= today:
            events.append((employee.probation_end, "done", "Probation Completed", ""))
        events.append((employee.probation_end, "probation", "Probation End Date Changed", employee.probation_end.strftime("%d %b %Y")))
    year = employee.date_of_joining.year + 1
    while year <= today.year:
        try:
            anniversary = employee.date_of_joining.replace(year=year)
        except ValueError:
            anniversary = employee.date_of_joining.replace(year=year, day=28)
        if anniversary <= today:
            count = year - employee.date_of_joining.year
            events.append((anniversary, "anniversary", "Work Anniversary", f"{_ordinal(count)} Work Anniversary"))
        year += 1
    for revision in SalaryRevision.objects.filter(employee=employee, status="released"):
        events.append((revision.effective_from, "salary", "Salary Revised", ""))
    grouped = {}
    for when, kind, title, detail in events:
        grouped.setdefault(when.year, []).append({"date": when, "kind": kind, "title": title, "detail": detail})
    return [{"year": year, "items": sorted(grouped[year], key=lambda item: item["date"], reverse=True)} for year in sorted(grouped, reverse=True)]


def _identity_groups(employee, personal):
    groups = {"Photo ID": [], "Address Proof": [], "Payroll": []}
    for document in employee.documents.select_related("document_type"):
        folder = f"{document.document_type.folder} {document.document_type.name}".lower()
        if "address" in folder:
            key = "Address Proof"
        elif any(word in folder for word in ("payroll", "finance", "uan", "bank", "salary")):
            key = "Payroll"
        else:
            key = "Photo ID"
        groups[key].append(document)
    return [{"title": title, "documents": groups[title]} for title in ("Photo ID", "Address Proof", "Payroll")]


@login_required
def profile(request):
    employee = _need(request)
    section = request.GET.get("tab") or "about"
    if section in {"personal", "bank", "contacts"}:
        section = "profile"
    if section not in {"about", "profile", "job", "assets"}:
        section = "about"
    about_view = request.GET.get("view") or "summary"
    if about_view not in {"summary", "timeline", "wall"}:
        about_view = "summary"
    if request.method == "POST" and employee and request.POST.get("op") == "acknowledge":
        from apps.assets.models import AssetAssignment

        assignment = AssetAssignment.objects.filter(pk=request.POST.get("assignment"), employee=employee, returned_on__isnull=True).first()
        if assignment and assignment.acknowledged_on is None:
            assignment.acknowledged_on = timezone.localdate()
            assignment.save(update_fields=["acknowledged_on", "updated_at"])
            messages.success(request, f"{assignment.asset.name} acknowledged.")
        return redirect(f"{reverse('me:profile')}?tab=assets&asset=assigned")
    if request.method == "POST" and employee and request.POST.get("op") == "change":
        field = request.POST.get("field") or ""
        new_value = (request.POST.get("new_value") or "").strip()[:200]
        allowed = field in ProfileChangeRequest.Field.values
        if field == ProfileChangeRequest.Field.GENDER:
            allowed = allowed and new_value in Employee.Gender.values
        elif field == ProfileChangeRequest.Field.MARITAL_STATUS:
            allowed = allowed and new_value in EmployeePersonal.Marital.values
        elif field == ProfileChangeRequest.Field.PERSONAL_EMAIL:
            allowed = allowed and "@" in new_value and "." in new_value.split("@")[-1]
        elif not new_value:
            allowed = False
        if not allowed:
            messages.error(request, "Choose a profile field and a valid new value.")
        elif ProfileChangeRequest.objects.filter(employee=employee, field=field, status=ProfileChangeRequest.Status.PENDING).exists():
            messages.error(request, "That field already has a change waiting for your manager.")
        else:
            if field in {ProfileChangeRequest.Field.PHONE, ProfileChangeRequest.Field.PERSONAL_EMAIL, ProfileChangeRequest.Field.GENDER}:
                old_value = str(getattr(employee, field) or "")
            else:
                personal = EmployeePersonal.objects.filter(employee=employee).first()
                old_value = str(getattr(personal, field, "") or "") if personal else ""
            ProfileChangeRequest.objects.create(employee=employee, field=field, old_value=old_value[:200], new_value=new_value)
            messages.success(request, "Change sent to your manager for approval.")
        return _profile_back(request, "profile")
    if request.method == "POST" and employee:
        op = request.POST.get("op") or ""
        personal, _created = EmployeePersonal.objects.get_or_create(employee=employee)
        if op == "welcome":
            code = request.POST.get("code") or ""
            body = (request.POST.get("body") or "").strip()
            if code in WelcomeAnswer.Prompt.values and body:
                WelcomeAnswer.objects.update_or_create(employee=employee, code=code, defaults={"body": body})
                messages.success(request, "Response saved.")
            else:
                messages.error(request, "Write a response before saving.")
            return _profile_back(request, "about")
        if op == "summary":
            personal.summary = (request.POST.get("summary") or "").strip()
            personal.save(update_fields=["summary", "updated_at"])
            messages.success(request, "Professional summary saved.")
            return _profile_back(request, "profile")
        if op == "primary":
            employee.first_name = (request.POST.get("first_name") or employee.first_name).strip()[:80]
            employee.middle_name = (request.POST.get("middle_name") or "").strip()[:80]
            employee.last_name = (request.POST.get("last_name") or employee.last_name).strip()[:80]
            gender = request.POST.get("gender") or employee.gender
            if gender in Employee.Gender.values:
                employee.gender = gender
            employee.date_of_birth = _posted_date(request.POST.get("date_of_birth")) or employee.date_of_birth
            employee.save(update_fields=["first_name", "middle_name", "last_name", "gender", "date_of_birth", "updated_at"])
            marital = request.POST.get("marital_status") or ""
            personal.marital_status = marital if marital in EmployeePersonal.Marital.values else ""
            personal.blood_group = (request.POST.get("blood_group") or "").strip()[:8]
            personal.nationality = (request.POST.get("nationality") or "Indian").strip()[:60]
            personal.physically_handicapped = request.POST.get("physically_handicapped") == "yes"
            personal.father_name = (request.POST.get("father_name") or personal.father_name).strip()[:120]
            personal.save()
            messages.success(request, "Primary details saved.")
            return _profile_back(request, "profile")
        if op == "contact":
            employee.phone = (request.POST.get("phone") or "").strip()[:20]
            employee.personal_email = (request.POST.get("personal_email") or "").strip()
            employee.save(update_fields=["phone", "personal_email", "updated_at"])
            messages.success(request, "Contact details saved.")
            return _profile_back(request, "profile")
        if op == "address":
            kind = request.POST.get("kind") if request.POST.get("kind") in EmployeeAddress.Kind.values else "current"
            line1 = (request.POST.get("line1") or "").strip()
            city = (request.POST.get("city") or "").strip()
            state = (request.POST.get("state") or "").strip()
            pin = (request.POST.get("postal_code") or "").strip()
            if line1 and city and state and pin:
                EmployeeAddress.objects.update_or_create(
                    employee=employee, kind=kind,
                    defaults={"line1": line1, "line2": (request.POST.get("line2") or "").strip(), "city": city, "state": state, "postal_code": pin},
                )
                messages.success(request, "Address saved.")
            else:
                messages.error(request, "Address, city, state, and PIN are required.")
            return _profile_back(request, "profile")
        if op == "relation":
            name = (request.POST.get("name") or "").strip()
            relation = (request.POST.get("relation") or "").strip()
            phone = (request.POST.get("phone") or "").strip()
            if name and relation and phone:
                EmergencyContact.objects.create(employee=employee, name=name, relation=relation, phone=phone)
                messages.success(request, "Relation added.")
            else:
                messages.error(request, "Name, relation, and phone are required.")
            return _profile_back(request, "profile")
        if op == "education":
            degree = (request.POST.get("degree") or "").strip()
            if degree:
                EmployeeEducation.objects.create(
                    employee=employee,
                    degree=degree,
                    branch=(request.POST.get("branch") or "").strip(),
                    university=(request.POST.get("university") or "").strip(),
                    score=(request.POST.get("score") or "").strip(),
                    started_on=_posted_date(request.POST.get("started_on")),
                    completed_on=_posted_date(request.POST.get("completed_on")),
                )
                messages.success(request, "Education added.")
            else:
                messages.error(request, "Degree is required.")
            return _profile_back(request, "profile")
        if op == "experience":
            company = (request.POST.get("company") or "").strip()
            if company:
                EmployeeExperience.objects.create(
                    employee=employee,
                    company=company,
                    title=(request.POST.get("title") or "").strip(),
                    started_on=_posted_date(request.POST.get("started_on")),
                    ended_on=_posted_date(request.POST.get("ended_on")),
                )
                messages.success(request, "Experience added.")
            else:
                messages.error(request, "Company name is required.")
            return _profile_back(request, "profile")
    context = {
        "page_title": employee.full_name if employee else "My profile",
        "employee": employee,
        "section": section,
        "about_view": about_view,
    }
    if not employee:
        return render(request, "portal/me_profile.html", context)
    personal = EmployeePersonal.objects.filter(employee=employee).first()
    today = timezone.localdate()
    day_start = timezone.now().replace(hour=0, minute=0, second=0, microsecond=0)
    reports = list(employee.direct_reports.exclude(employment_status="exited").select_related("designation"))
    assignment = ShiftAssignment.objects.filter(employee=employee).select_related("shift", "weekly_off").first()
    calendar = HolidayCalendar.objects.filter(location=employee.location, year=today.year).first() or HolidayCalendar.objects.filter(year=today.year).first()
    company = Company.objects.order_by("id").first()
    answers = {row.code: row.body for row in employee.welcome_answers.all()}
    current_address = employee.addresses.filter(kind="current").first()
    permanent_address = employee.addresses.filter(kind="permanent").first()
    filled = [
        employee.first_name, employee.last_name, employee.gender, employee.date_of_birth,
        personal and personal.marital_status, personal and personal.blood_group, personal and personal.nationality,
        employee.phone, employee.work_email, employee.personal_email, current_address, permanent_address,
        employee.education.exists(), personal and personal.summary, personal and personal.pan_number,
    ]
    notice_months = max(1, round((employee.notice_days or 30) / 30))
    context.update({
        "personal": personal,
        "answers": answers,
        "prompts": WelcomeAnswer.Prompt.choices,
        "in_today": AttendancePunch.objects.filter(employee=employee, punched_at__gte=day_start, direction="in").exists(),
        "reports": reports[:8],
        "report_count": len(reports),
        "skills": list(employee.skills.select_related("skill")),
        "skill_names": [part.strip() for part in ((personal.skills if personal else "") or "").split(",") if part.strip()],
        "timeline": _timeline(employee, today),
        "wall": employee.posts.all()[:20],
        "current_address": current_address,
        "permanent_address": permanent_address,
        "contacts": employee.emergency_contacts.all(),
        "education": employee.education.all(),
        "experience": employee.experience.all(),
        "banks": employee.bank_accounts.all(),
        "identity_groups": _identity_groups(employee, personal),
        "complete_percent": round(100 * sum(bool(item) for item in filled) / len(filled)),
        "primary_incomplete": not (personal and personal.marital_status and personal.blood_group and employee.middle_name),
        "assignment": assignment,
        "holiday_calendar": calendar,
        "company": company,
        "leave_plan": "General Leave Plan" if employee.leave_balances.exists() else "",
        "expense_policy": "Reimbursement Policy" if ExpensePolicy.objects.exists() else "",
        "overtime_policy": OvertimePolicy.objects.filter(is_default=True).first() or OvertimePolicy.objects.first(),
        "notice_label": f"Default Notice Period ({notice_months} Months)" if employee.notice_days in {30, 60, 90} else f"{employee.notice_days} days",
        "manager_manager": employee.manager.manager if employee.manager_id else None,
    })
    if section == "assets":
        from apps.assets.models import AssetAssignment, AssetDamageCharge, AssetRequest

        asset_tab = request.GET.get("asset") or "assigned"
        if asset_tab not in {"assigned", "requests", "charges"}:
            asset_tab = "assigned"
        context["asset_tab"] = asset_tab
        context["assignments"] = AssetAssignment.objects.filter(employee=employee, returned_on__isnull=True).select_related("asset", "asset__category", "asset__asset_type")
        context["asset_requests"] = AssetRequest.objects.filter(employee=employee).select_related("category")
        context["damage_charges"] = AssetDamageCharge.objects.filter(employee=employee).select_related("asset")
    return render(request, "portal/me_profile.html", context)
