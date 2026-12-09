import calendar
import csv
from datetime import date, datetime, time, timedelta

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db.models import Q
from django.http import HttpResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.attendance.models import AttendanceDay, AttendancePunch, OvertimeRequest, PartialDayRequest, RegularizationRequest, RemoteWorkRequest, ShiftAssignment
from apps.core.access import current_employee, has_perm
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.expenses.models import AdvanceRequest, ExpenseClaim
from apps.leave.models import CompOffCredit, LeaveBalance, LeaveEncashment, LeaveRequest, LeaveType
from apps.leave.services import decide_encashment, decide_leave
from apps.organization.models import Company, PenalizationPolicy, Shift, WeeklyOffPattern
from apps.people.models import Employee, ProfileChangeRequest
from apps.performance.models import EmployeeSkill, Feedback, Goal, PerformancePlan, PlanTask, Review, Skill
from apps.portal.me_views import _cell, _save_kra, _sheet_rows
from apps.psa.models import Timesheet


def _reports(request):
    me = current_employee(request.user)
    if me is None:
        from apps.people.models import Employee
        return Employee.objects.none()
    return me.direct_reports.select_related("department", "designation", "location")


AVATAR_COLORS = ["#2f9e8f", "#5b4bd6", "#d97706", "#0ea5e9", "#db2777", "#16a34a", "#ea580c", "#4f46e5"]


def _peers(employee):
    if employee is None or not employee.manager_id:
        return Employee.objects.none()
    return employee.manager.direct_reports.exclude(pk=employee.pk).select_related("department", "designation", "location")


def _badge(day):
    if day is None or not day.first_in:
        return "NOT IN YET"
    if day.last_out:
        return "OUT"
    return ""


def _not_expected(people, today):
    """People who are not due in: their weekly off, or a holiday on their calendar."""
    from apps.organization.models import Holiday

    ids = [person.id for person in people]
    assignments = {}
    for item in (
        ShiftAssignment.objects.filter(employee_id__in=ids, effective_from__lte=today)
        .filter(Q(effective_to__isnull=True) | Q(effective_to__gte=today))
        .select_related("weekly_off")
        .prefetch_related("weekly_off__days")
        .order_by("-effective_from")
    ):
        assignments.setdefault(item.employee_id, item)
    holiday_locations = set()
    company_holiday = False
    for holiday in Holiday.objects.filter(holiday_date=today).select_related("calendar"):
        if holiday.calendar.location_id:
            holiday_locations.add(holiday.calendar.location_id)
        else:
            company_holiday = True
    off = set()
    for person in people:
        if company_holiday or person.location_id in holiday_locations:
            off.add(person.id)
            continue
        assignment = assignments.get(person.id)
        if assignment is not None:
            if today.weekday() in {day.weekday for day in assignment.weekly_off.days.all()}:
                off.add(person.id)
        elif today.weekday() >= 5:
            off.add(person.id)
    return off


@login_required
def summary(request):
    me = current_employee(request.user)
    today = timezone.localdate()
    view = request.GET.get("view") or "reports"
    if view not in {"reports", "peers"}:
        view = "reports"
    year = int(request.GET.get("year") or today.year)
    month = int(request.GET.get("month") or today.month)
    month = min(max(month, 1), 12)
    people = list(_reports(request) if view == "reports" else _peers(me))
    ids = [person.id for person in people]
    days = {row.employee_id: row for row in AttendanceDay.objects.filter(employee_id__in=ids, work_date=today)}
    leaves_today = list(LeaveRequest.objects.filter(employee_id__in=ids, status="approved", start_date__lte=today, end_date__gte=today).select_related("employee", "leave_type"))
    on_leave_ids = {item.employee_id for item in leaves_today}
    remote_ids = set(AttendancePunch.objects.filter(employee_id__in=ids, source="remote", punched_at__date=today).values_list("employee_id", flat=True))
    off_ids = _not_expected(people, today)
    for person in people:
        day = days.get(person.id)
        if day and day.status in {AttendanceDay.Status.WEEK_OFF, AttendanceDay.Status.HOLIDAY, AttendanceDay.Status.LEAVE}:
            off_ids.add(person.id)
    cards = []
    on_time = late = remote_count = wfh = 0
    not_in = []
    for person in people:
        day = days.get(person.id)
        away = person.id in on_leave_ids or person.id in off_ids or person.employment_status == "exited"
        if away:
            badge = ""
        else:
            badge = _badge(day)
            if badge == "NOT IN YET":
                not_in.append({"person": person, "color": AVATAR_COLORS[person.id % len(AVATAR_COLORS)]})
        if day and day.first_in and person.id not in on_leave_ids:
            if day.late_minutes:
                late += 1
            else:
                on_time += 1
        if day and day.status in {"wfh", "on_duty"}:
            wfh += 1
        if person.id in remote_ids:
            remote_count += 1
        cards.append({"person": person, "badge": badge, "color": AVATAR_COLORS[person.id % len(AVATAR_COLORS)]})
    month_start = date(year, month, 1)
    month_end = date(year, month, calendar.monthrange(year, month)[1])
    month_leaves = LeaveRequest.objects.filter(employee_id__in=ids, status="approved", start_date__lte=month_end, end_date__gte=month_start).select_related("employee", "leave_type")
    prev_month, prev_year = (12, year - 1) if month == 1 else (month - 1, year)
    next_month, next_year = (1, year + 1) if month == 12 else (month + 1, year)
    return render(request, "portal/team_summary.html", {
        "page_title": "My team",
        "crumbs": ["My Team", "Summary"],
        "view": view,
        "people_count": len(people),
        "cards": cards,
        "leaves_today": leaves_today,
        "not_in": not_in,
        "on_time": on_time,
        "late": late,
        "wfh": wfh,
        "remote_count": remote_count,
        "month_label": month_start.strftime("%b %Y"),
        "month_leaves": month_leaves,
        "prev_year": prev_year,
        "prev_month": prev_month,
        "next_year": next_year,
        "next_month": next_month,
        "year": year,
        "month": month,
    })


ATTENDANCE_TABS = [
    ("approvals", "Attendance Approvals"),
    ("overtime", "OT Request Approvals"),
    ("penalties", "Regularize & Cancel Penalties"),
    ("shifts", "Shift & Weekly Off Approvals"),
    ("efforts", "Efforts / Punctuality"),
    ("negligence", "Negligence"),
    ("assignments", "Employee Assignments"),
    ("reports", "Reports"),
]


def _span(request, days):
    today = timezone.localdate()
    try:
        start = date.fromisoformat(request.GET.get("from") or "")
    except ValueError:
        start = today - timedelta(days=days - 1)
    try:
        end = date.fromisoformat(request.GET.get("to") or "")
    except ValueError:
        end = today
    if end < start:
        start, end = end, start
    return start, end


def _dates(start, end):
    cursor = start
    while cursor <= end:
        yield cursor
        cursor += timedelta(days=1)


def _decide(obj, action, note, approver):
    obj.status = "approved" if action == "approve" else "rejected"
    obj.decision_note = note
    obj.approver = approver
    if hasattr(obj, "decided_at"):
        obj.decided_at = timezone.now()
    obj.save()


def _points(values, width=640, height=140):
    peak = max(values or [0]) or 1
    if not values:
        return ""
    step = width / max(len(values) - 1, 1)
    coords = []
    for index, value in enumerate(values):
        x = round(index * step, 1)
        y = round(height - (value / peak) * (height - 16) - 8, 1)
        coords.append(f"{x},{y}")
    return " ".join(coords)


@login_required
def attendance(request):
    me = current_employee(request.user)
    people = list(_reports(request).select_related("department", "designation", "location", "business_unit", "penalization_policy"))
    ids = [person.id for person in people]
    tab = request.GET.get("tab") or "approvals"
    if tab not in {key for key, _ in ATTENDANCE_TABS}:
        tab = "approvals"
    if request.GET.get("download") == "shifts":
        response = HttpResponse("employee_code,shift,weekly_off,policy\nTIF004,General Shift,Weekly Off,General Tracking Scheme\n", content_type="text/csv")
        response["Content-Disposition"] = 'attachment; filename="shift-assignments.csv"'
        return response
    if request.method == "POST" and me:
        action = request.POST.get("action")
        kind = request.POST.get("kind")
        models = {
            "regularization": RegularizationRequest,
            "remote": RemoteWorkRequest,
            "partial": PartialDayRequest,
            "overtime": OvertimeRequest,
        }
        if request.POST.get("op") == "decide" and kind in models and action in {"approve", "reject"}:
            item = get_object_or_404(models[kind], pk=request.POST.get("pk"), employee_id__in=ids, status="pending")
            _decide(item, action, request.POST.get("note", ""), me)
            if kind == "regularization" and action == "approve":
                AttendanceDay.objects.update_or_create(
                    employee_id=item.employee_id,
                    work_date=item.work_date,
                    defaults={"status": AttendanceDay.Status.PRESENT, "late_minutes": 0, "note": "Regularised"},
                )
            if kind == "remote" and action == "approve":
                day_status = AttendanceDay.Status.WFH if item.kind == "wfh" else AttendanceDay.Status.ON_DUTY
                cursor = item.start_date
                while cursor <= item.end_date:
                    AttendanceDay.objects.update_or_create(
                        employee_id=item.employee_id,
                        work_date=cursor,
                        defaults={"status": day_status, "note": item.get_kind_display()},
                    )
                    cursor += timedelta(days=1)
            if kind == "partial" and action == "approve":
                AttendanceDay.objects.update_or_create(
                    employee_id=item.employee_id,
                    work_date=item.work_date,
                    defaults={"status": AttendanceDay.Status.HALF_DAY, "note": "Partial day"},
                )
            messages.success(request, "Request updated.")
        elif request.POST.get("op") == "remote" and action in {"approve", "reject"}:
            updated = AttendancePunch.objects.filter(pk__in=request.POST.getlist("punch"), employee_id__in=ids, review_status="pending").update(review_status="approved" if action == "approve" else "rejected")
            messages.success(request, f"{updated} remote clock-in{'s' if updated != 1 else ''} updated.")
        elif request.POST.get("op") == "regularize":
            days = AttendanceDay.objects.filter(pk__in=request.POST.getlist("day"), employee_id__in=ids)
            count = 0
            for day in days:
                RegularizationRequest.objects.create(employee_id=day.employee_id, work_date=day.work_date, requested_in=time(9, 30), requested_out=time(18, 30), reason="Bulk regularisation", status="approved", approver=me, decided_at=timezone.now())
                day.status = AttendanceDay.Status.PRESENT
                day.late_minutes = 0
                day.note = "Regularised"
                day.save(update_fields=["status", "late_minutes", "note", "updated_at"])
                count += 1
            messages.success(request, f"{count} attendance day{'s' if count != 1 else ''} regularised.")
        elif request.POST.get("op") in {"shift", "weekly", "policy"}:
            chosen = Employee.objects.filter(pk__in=set(request.POST.getlist("employee")) & {str(pk) for pk in ids})
            if not chosen:
                messages.error(request, "Select at least one employee.")
            elif request.POST.get("op") == "policy":
                chosen.update(penalization_policy_id=request.POST.get("policy") or None)
                messages.success(request, "Penalisation policy updated.")
            else:
                field = "shift_id" if request.POST.get("op") == "shift" else "weekly_off_id"
                value = request.POST.get("shift") if field == "shift_id" else request.POST.get("weekly_off")
                fallback_shift = Shift.objects.first()
                fallback_weekly = WeeklyOffPattern.objects.first()
                if not value:
                    messages.error(request, "Choose a value before updating.")
                else:
                    for person in chosen:
                        assignment = ShiftAssignment.objects.filter(employee=person).order_by("-effective_from").first()
                        if assignment:
                            setattr(assignment, field, value)
                            assignment.save(update_fields=[field, "updated_at"])
                        elif fallback_shift and fallback_weekly:
                            ShiftAssignment.objects.create(
                                employee=person,
                                shift_id=request.POST.get("shift") or fallback_shift.pk,
                                weekly_off_id=request.POST.get("weekly_off") or fallback_weekly.pk,
                                effective_from=timezone.localdate(),
                            )
                    messages.success(request, "Assignment updated.")
        elif request.POST.get("op") == "import" and request.FILES.get("file"):
            upload = request.FILES["file"]
            rows = _assignment_rows(upload)
            saved = 0
            for row in rows:
                person = Employee.objects.filter(employee_code=str(row.get("employee_code") or row.get("Employee Number") or "").strip(), pk__in=ids).first()
                if not person:
                    continue
                shift = Shift.objects.filter(name__iexact=str(row.get("shift") or row.get("Shift") or "").strip()).first()
                weekly = WeeklyOffPattern.objects.filter(name__iexact=str(row.get("weekly_off") or row.get("Weekly Off") or "").strip()).first()
                policy = PenalizationPolicy.objects.filter(name__iexact=str(row.get("policy") or row.get("Penalisation Policy") or "").strip()).first()
                assignment = ShiftAssignment.objects.filter(employee=person).order_by("-effective_from").first()
                if assignment:
                    if shift:
                        assignment.shift = shift
                    if weekly:
                        assignment.weekly_off = weekly
                    assignment.save()
                if policy:
                    person.penalization_policy = policy
                    person.save(update_fields=["penalization_policy", "updated_at"])
                saved += 1
            messages.success(request, f"{saved} assignment{'s' if saved != 1 else ''} imported.")
        query = request.GET.urlencode()
        return redirect(f"{reverse('team:attendance')}?{query}" if query else reverse("team:attendance"))
    start, end = _span(request, 7 if tab in {"efforts", "negligence", "reports"} else 30)
    company = Company.objects.first()
    context = {
        "page_title": "Attendance",
        "crumbs": ["My Team", "Attendance"],
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in ATTENDANCE_TABS],
        "tab": tab,
        "tab_menu": True,
        "start": start.isoformat(),
        "end": end.isoformat(),
        "start_date": start,
        "end_date": end,
        "people": people,
        "company": company,
        "shifts": Shift.objects.all(),
        "weeklies": WeeklyOffPattern.objects.all(),
        "policies": PenalizationPolicy.objects.all(),
        "departments": sorted({person.department.name for person in people}),
        "locations": sorted({person.location.name for person in people}),
    }
    if tab == "approvals":
        context.update(_approval_context(request, ids))
    elif tab == "overtime":
        context["overtime"] = OvertimeRequest.objects.filter(employee_id__in=ids, status="pending").select_related("employee")
    elif tab == "penalties":
        context.update(_penalty_context(request, ids, start, end))
    elif tab == "shifts":
        context["shift_note"] = "Pending approvals for shift changes and shift assignments."
        context["weekly_note"] = "View pending weekly off assignment approvals."
    elif tab in {"efforts", "negligence", "reports"}:
        context.update(_insight_context(people, start, end))
    elif tab == "assignments":
        context["rows"] = _assignment_rows_for(people, request.GET.get("q", ""))
    return render(request, "portal/team_attendance.html", context)


def _approval_context(request, ids):
    query = (request.GET.get("q") or "").strip().lower()
    department = request.GET.get("department") or ""
    location = request.GET.get("location") or ""
    review = request.GET.get("status") or "pending"
    remote = []
    punches = AttendancePunch.objects.filter(employee_id__in=ids, source="remote").select_related("employee__department", "employee__location", "employee__business_unit")
    if review and review != "all":
        punches = punches.filter(review_status=review)
    for punch in punches.order_by("-punched_at"):
        person = punch.employee
        if department and person.department.name != department:
            continue
        if location and person.location.name != location:
            continue
        if query and query not in person.full_name.lower() and query not in person.employee_code.lower():
            continue
        remote.append(punch)
    return {
        "regularizations": RegularizationRequest.objects.filter(employee_id__in=ids, status="pending").select_related("employee"),
        "remote_work": RemoteWorkRequest.objects.filter(employee_id__in=ids, status="pending").select_related("employee"),
        "remote_clocks": remote,
        "partials": PartialDayRequest.objects.filter(employee_id__in=ids, status="pending").select_related("employee"),
        "clock_query": request.GET.get("q", ""),
        "clock_status": review,
        "clock_department": department,
        "clock_location": location,
    }


def _penalty_context(request, ids, start, end):
    department = request.GET.get("department") or ""
    location = request.GET.get("location") or ""
    query = (request.GET.get("q") or "").strip().lower()
    rows = []
    covered = set(RegularizationRequest.objects.filter(employee_id__in=ids, status__in=["pending", "approved"], work_date__gte=start, work_date__lte=end).values_list("employee_id", "work_date"))
    for day in AttendanceDay.objects.filter(employee_id__in=ids, work_date__gte=start, work_date__lte=end).select_related("employee__department", "employee__location"):
        if (day.employee_id, day.work_date) in covered:
            continue
        if day.late_minutes <= 0 and day.status != AttendanceDay.Status.ABSENT:
            continue
        if department and day.employee.department.name != department:
            continue
        if location and day.employee.location.name != location:
            continue
        if query and query not in day.employee.full_name.lower() and query not in day.employee.employee_code.lower():
            continue
        rows.append(day)
    return {"penalties": rows, "department": department, "location": location, "query": request.GET.get("q", "")}


def _insight_context(people, start, end):
    ids = [person.id for person in people]
    days = list(AttendanceDay.objects.filter(employee_id__in=ids, work_date__gte=start, work_date__lte=end))
    by_person = {}
    by_date = {}
    for day in days:
        by_person.setdefault(day.employee_id, []).append(day)
        by_date.setdefault(day.work_date, []).append(day)
    overtime = list(OvertimeRequest.objects.filter(employee_id__in=ids, status="approved", work_date__gte=start, work_date__lte=end))
    ot_by_person = {}
    ot_by_date = {}
    for item in overtime:
        ot_by_person.setdefault(item.employee_id, 0)
        ot_by_person[item.employee_id] += item.minutes
        ot_by_date.setdefault(item.work_date, 0)
        ot_by_date[item.work_date] += item.minutes
    on_time_board = []
    hours_board = []
    ot_board = []
    bands = {"< 4 Hours": 0, "4 - 5 Hours": 0, "5 - 6 Hours": 0, "6 - 7 Hours": 0, "7 - 8 Hours": 0, ">= 8 Hours": 0}
    for person in people:
        rows = [row for row in by_person.get(person.id, []) if row.status not in {AttendanceDay.Status.WEEK_OFF, AttendanceDay.Status.HOLIDAY}]
        if not rows:
            continue
        on_time = sum(1 for row in rows if row.first_in and row.late_minutes == 0 and row.status == AttendanceDay.Status.PRESENT)
        minutes = [row.worked_minutes or 0 for row in rows]
        average = sum(minutes) / len(rows) / 60
        on_time_board.append({"person": person, "on_time": on_time, "working": len(rows), "percent": round(on_time * 100 / len(rows))})
        hours_board.append({"person": person, "average": round(average, 2), "total": round(sum(minutes) / 60, 2)})
        if average < 4:
            bands["< 4 Hours"] += 1
        elif average < 5:
            bands["4 - 5 Hours"] += 1
        elif average < 6:
            bands["5 - 6 Hours"] += 1
        elif average < 7:
            bands["6 - 7 Hours"] += 1
        elif average < 8:
            bands["7 - 8 Hours"] += 1
        else:
            bands[">= 8 Hours"] += 1
        if ot_by_person.get(person.id):
            ot_board.append({"person": person, "average": round(ot_by_person[person.id] / 60 / max(len(rows), 1), 2), "total": round(ot_by_person[person.id] / 60, 2)})
    on_time_series = []
    late_series = []
    hour_series = []
    ot_series = []
    for day in _dates(start, end):
        rows = by_date.get(day, [])
        on_time_series.append(sum(1 for row in rows if row.first_in and row.late_minutes == 0 and row.status == AttendanceDay.Status.PRESENT))
        late_series.append(sum(1 for row in rows if row.late_minutes))
        worked = [row.worked_minutes or 0 for row in rows if row.worked_minutes]
        hour_series.append(round(sum(worked) / len(worked) / 60, 2) if worked else 0)
        ot_series.append(round(ot_by_date.get(day, 0) / 60, 2))
    band_total = sum(bands.values()) or 1
    colors = ["#3b82f6", "#14b8a6", "#ef4444", "#eab308", "#22c55e", "#a855f7"]
    stops = []
    cursor = 0
    band_rows = []
    for (label, count), color in zip(bands.items(), colors):
        share = round(count * 100 / band_total, 1)
        stops.append(f"{color} {cursor}% {cursor + share}%")
        band_rows.append({"label": label, "count": count, "share": share, "color": color})
        cursor += share
    def stats(values):
        present = [value for value in values if value]
        return {
            "avg": round(sum(values) / len(values), 2) if values else 0,
            "least": min(present) if present else 0,
            "max": max(values) if values else 0,
        }
    report_rows = []
    for person in people:
        rows = by_person.get(person.id, [])
        report_rows.append({
            "person": person,
            "present": sum(1 for row in rows if row.status == AttendanceDay.Status.PRESENT),
            "on_time": sum(1 for row in rows if row.first_in and row.late_minutes == 0 and row.status == AttendanceDay.Status.PRESENT),
            "late": sum(1 for row in rows if row.late_minutes),
            "wfh": sum(1 for row in rows if row.status in {AttendanceDay.Status.WFH, AttendanceDay.Status.ON_DUTY}),
            "absent": sum(1 for row in rows if row.status == AttendanceDay.Status.ABSENT),
            "hours": round(sum(row.worked_minutes or 0 for row in rows) / 60, 1),
        })
    return {
        "labels": [day.strftime("%d %b").lstrip("0") for day in _dates(start, end)],
        "on_time_board": sorted(on_time_board, key=lambda row: row["percent"], reverse=True)[:8],
        "hours_board": sorted(hours_board, key=lambda row: row["average"], reverse=True)[:8],
        "least_hours": sorted(hours_board, key=lambda row: row["average"])[:8],
        "ot_board": sorted(ot_board, key=lambda row: row["total"], reverse=True)[:8],
        "on_time_bars": _bars([day.strftime("%d %b").lstrip("0") for day in _dates(start, end)], on_time_series),
        "late_bars": _bars([day.strftime("%d %b").lstrip("0") for day in _dates(start, end)], late_series),
        "hour_points": _points(hour_series),
        "ot_points": _points(ot_series),
        "break_points": _points([0 for _ in hour_series]),
        "on_time_stats": stats(on_time_series),
        "hour_stats": stats(hour_series),
        "ot_stats": stats(ot_series),
        "late_stats": stats(late_series),
        "band_rows": band_rows,
        "band_gradient": f"conic-gradient({', '.join(stops)})" if sum(bands.values()) else "conic-gradient(#e7eef6 0% 100%)",
        "report_rows": report_rows,
        "no_late": not any(late_series),
    }


def _bars(labels, values):
    peak = max(values or [0]) or 1
    return [{"label": label, "value": value, "height": round(value / peak * 120)} for label, value in zip(labels, values)]


def _assignment_rows_for(people, query):
    rows = []
    needle = query.strip().lower()
    for person in people:
        if needle and needle not in person.full_name.lower() and needle not in person.employee_code.lower():
            continue
        assignment = ShiftAssignment.objects.filter(employee=person).select_related("shift", "weekly_off").order_by("-effective_from").first()
        rows.append({"person": person, "assignment": assignment})
    return rows


def _assignment_rows(upload):
    import csv
    import io

    name = (upload.name or "").lower()
    if name.endswith(".csv"):
        return list(csv.DictReader(io.StringIO(upload.read().decode("utf-8-sig"))))
    book = __import__("openpyxl").load_workbook(upload, data_only=True)
    sheet = book.active
    raw = list(sheet.iter_rows(values_only=True))
    if not raw:
        return []
    headers = [str(cell or "").strip() for cell in raw[0]]
    return [dict(zip(headers, row)) for row in raw[1:] if any(row)]


LEAVE_TABS = [
    ("overview", "Leave Overview"),
    ("approvals", "Leave Approvals"),
    ("penalized", "Penalized Leave"),
    ("past", "Past Leave Requests"),
    ("encashment", "Encashment Requests"),
    ("reports", "Reports"),
]


def _amount(value):
    number = value.normalize() if hasattr(value, "normalize") else value
    text = format(number, "f")
    if "." in text:
        text = text.rstrip("0").rstrip(".")
    return text or "0"


def _ago(day, today):
    if day is None:
        return "No leave taken"
    gap = (today - day).days
    if gap < 1:
        return "Today"
    if gap == 1:
        return "1 day ago"
    if gap < 30:
        return f"{gap} days ago"
    months = gap // 30
    return "1 month ago" if months == 1 else f"{months} months ago"


def _covers(item, day):
    if item.start_date <= day <= item.end_date:
        if item.session != "full":
            return item.days
        return 1
    return 0


@login_required
def leave(request):
    me = current_employee(request.user)
    people = list(_reports(request).select_related("department", "designation", "location", "business_unit"))
    ids = [person.id for person in people]
    tab = request.GET.get("tab") or "overview"
    if tab not in {key for key, _ in LEAVE_TABS}:
        tab = "overview"
    if request.method == "POST" and me:
        action = request.POST.get("action")
        if request.POST.get("op") == "leave" and action in {"approve", "reject"}:
            item = get_object_or_404(LeaveRequest, pk=request.POST.get("pk"), employee_id__in=ids, status="pending")
            try:
                decide_leave(item, action=action, note=request.POST.get("note", ""))
                item.approver = me
                item.save(update_fields=["approver", "updated_at"])
                messages.success(request, "Leave updated.")
            except ValueError as exc:
                messages.error(request, str(exc))
        elif request.POST.get("op") == "encash" and action in {"approve", "reject"}:
            item = get_object_or_404(LeaveEncashment, pk=request.POST.get("pk"), employee_id__in=ids, status="pending")
            try:
                decide_encashment(item, action=action, note=request.POST.get("note", ""), approver=me)
                messages.success(request, "Encashment updated.")
            except (ValueError, LeaveBalance.DoesNotExist) as exc:
                messages.error(request, str(exc) if str(exc) else "No balance is open for that leave type.")
        query = request.GET.urlencode()
        return redirect(f"{reverse('team:leave')}?{query}" if query else reverse("team:leave"))
    start, end = _span(request, 7)
    types = list(LeaveType.objects.all())
    company = Company.objects.first()
    context = {
        "page_title": "Leave",
        "crumbs": ["My Team", "Leave"],
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in LEAVE_TABS],
        "tab": tab,
        "tab_menu": True,
        "start": start.isoformat(),
        "end": end.isoformat(),
        "start_date": start,
        "end_date": end,
        "people": people,
        "company": company,
        "leave_types": types,
        "departments": sorted({person.department.name for person in people}),
        "locations": sorted({person.location.name for person in people}),
        "units": sorted({person.business_unit.name for person in people}),
    }
    if tab == "overview":
        context.update(_leave_overview(people, types, start, end))
        needle = (request.GET.get("q") or "").strip().lower()
        if needle:
            context["balance_rows"] = [row for row in context["balance_rows"] if needle in row["person"].full_name.lower() or needle in row["person"].employee_code.lower()]
        context["query"] = request.GET.get("q", "")
    elif tab == "approvals":
        context["pending"] = LeaveRequest.objects.filter(employee_id__in=ids, status="pending").select_related("employee", "leave_type")
        context["comp_offs"] = CompOffCredit.objects.none()
    elif tab == "past":
        context.update(_past_leave(request, people, types, company, start, end))
    elif tab == "encashment":
        context.update(_encashment(request, ids, types, start, end))
    elif tab == "reports":
        context["report_rows"] = _leave_report(people, start, end)
    return render(request, "portal/team_leave.html", context)


def _leave_overview(people, types, start, end):
    ids = [person.id for person in people]
    taken = list(
        LeaveRequest.objects.filter(employee_id__in=ids, status="approved", start_date__lte=end, end_date__gte=start).select_related("employee", "leave_type")
    )
    labels = [day.strftime("%d %b").lstrip("0") for day in _dates(start, end)]
    series = []
    totals = []
    for leave_type in types:
        values = []
        for day in _dates(start, end):
            values.append(float(sum(_covers(item, day) for item in taken if item.leave_type_id == leave_type.id)))
        series.append({"name": leave_type.name, "color": leave_type.color, "points": _points(values)})
        totals.append({"name": leave_type.name, "days": _amount(sum(item.days for item in taken if item.leave_type_id == leave_type.id))})
    today = timezone.localdate()
    last = {}
    for item in LeaveRequest.objects.filter(employee_id__in=ids, status="approved", end_date__lte=today).order_by("end_date"):
        last[item.employee_id] = item.end_date
    quiet = []
    most = []
    for person in people:
        days = sum(item.days for item in taken if item.employee_id == person.id)
        if days:
            most.append({"person": person, "days": _amount(days)})
        else:
            quiet.append({"person": person, "ago": _ago(last.get(person.id), today)})
    unplanned = [
        item for item in taken
        if timezone.localtime(item.created_at).date() >= item.start_date
    ]
    year = end.year
    balances = LeaveBalance.objects.filter(employee_id__in=ids, year=year).select_related("leave_type")
    by_person = {}
    for balance in balances:
        by_person.setdefault(balance.employee_id, {})[balance.leave_type_id] = balance
    balance_rows = []
    for person in people:
        cells = []
        available_total = 0
        owned = by_person.get(person.id, {})
        for leave_type in types:
            balance = owned.get(leave_type.id)
            if not leave_type.is_paid:
                cells.append("∞")
            elif balance is None:
                cells.append("Not Applicable")
            else:
                total = balance.opening + balance.accrued
                available_total += balance.available
                cells.append(f"{_amount(balance.available)}/{_amount(total)}")
        balance_rows.append({"person": person, "available": _amount(available_total), "cells": cells})
    return {
        "labels": labels,
        "series": series,
        "totals": totals,
        "quiet": quiet,
        "most": sorted(most, key=lambda row: float(row["days"]), reverse=True),
        "unplanned": unplanned,
        "balance_rows": balance_rows,
        "balance_year": year,
    }


def _past_leave(request, people, types, company, start, end):
    ids = [person.id for person in people]
    chosen_type = request.GET.get("leave_type") or ""
    chosen_status = request.GET.get("status") or ""
    department = request.GET.get("department") or ""
    location = request.GET.get("location") or ""
    unit = request.GET.get("unit") or ""
    query = (request.GET.get("q") or "").strip().lower()
    items = LeaveRequest.objects.filter(employee_id__in=ids).exclude(status="pending").filter(start_date__lte=end, end_date__gte=start).select_related("employee__department", "employee__location", "employee__business_unit", "leave_type", "approver")
    if chosen_type:
        items = items.filter(leave_type_id=chosen_type)
    if chosen_status:
        items = items.filter(status=chosen_status)
    rows = []
    for item in items:
        person = item.employee
        if department and person.department.name != department:
            continue
        if location and person.location.name != location:
            continue
        if unit and person.business_unit.name != unit:
            continue
        if query and query not in person.full_name.lower() and query not in person.employee_code.lower() and query not in item.reason.lower():
            continue
        if item.start_date == item.end_date:
            when = item.start_date.strftime("%d %b %Y")
        else:
            when = f"{item.start_date:%d %b} – {item.end_date:%d %b %Y}"
        rows.append({
            "item": item,
            "when": when,
            "day_label": f"{_amount(item.days)} Day" if item.days == 1 else f"{_amount(item.days)} Days",
            "requested": timezone.localtime(item.created_at).strftime("%d %b %Y"),
            "entity": company.legal_name if company else "",
        })
    try:
        page = max(int(request.GET.get("page") or 1), 1)
    except ValueError:
        page = 1
    size = 10
    total = len(rows)
    start_row = (page - 1) * size
    page_rows = rows[start_row:start_row + size]
    return {
        "past_rows": page_rows,
        "past_total": total,
        "page": page,
        "pages": max((total + size - 1) // size, 1),
        "showing_from": 0 if not page_rows else start_row + 1,
        "showing_to": start_row + len(page_rows),
        "chosen_type": chosen_type,
        "chosen_status": chosen_status,
        "department": department,
        "location": location,
        "unit": unit,
        "query": request.GET.get("q", ""),
    }


def _encashment(request, ids, types, start, end):
    chosen_type = request.GET.get("leave_type") or ""
    chosen_status = request.GET.get("status") or ""
    query = (request.GET.get("q") or "").strip().lower()
    pending = LeaveEncashment.objects.filter(employee_id__in=ids, status="pending").select_related("employee", "leave_type")
    window_start = timezone.make_aware(datetime.combine(start, time.min))
    window_end = timezone.make_aware(datetime.combine(end + timedelta(days=1), time.min))
    past = LeaveEncashment.objects.filter(employee_id__in=ids).exclude(status="pending").filter(created_at__gte=window_start, created_at__lt=window_end).select_related("employee__department", "employee__location", "employee__business_unit", "leave_type", "approver")
    if chosen_type:
        past = past.filter(leave_type_id=chosen_type)
    if chosen_status:
        past = past.filter(status=chosen_status)
    rows = []
    for item in past:
        person = item.employee
        if query and query not in person.full_name.lower() and query not in person.employee_code.lower():
            continue
        rows.append(item)
    return {"encash_pending": pending, "encash_rows": rows, "chosen_type": chosen_type, "chosen_status": chosen_status, "query": request.GET.get("q", "")}


def _leave_report(people, start, end):
    ids = [person.id for person in people]
    taken = LeaveRequest.objects.filter(employee_id__in=ids, status="approved", start_date__lte=end, end_date__gte=start)
    pending = LeaveRequest.objects.filter(employee_id__in=ids, status="pending")
    rows = []
    for person in people:
        days = sum(item.days for item in taken if item.employee_id == person.id)
        waiting = sum(1 for item in pending if item.employee_id == person.id)
        rows.append({"person": person, "days": _amount(days), "pending": waiting})
    return rows


def _can_approve_timesheets(request, employee):
    if has_perm(request.user, "people.manage"):
        return True
    return bool(employee and employee.direct_reports.exists())


@login_required
def timesheets(request):
    me = current_employee(request.user)
    people = list(_reports(request).select_related("department", "designation"))
    ids = [person.id for person in people]
    can_approve = _can_approve_timesheets(request, me)
    pairs = [("week", "This week"), ("history", "Earlier weeks")]
    if can_approve:
        pairs.append(("approvals", "Approvals"))
    tab = request.GET.get("tab") or "week"
    if tab not in {key for key, _ in pairs}:
        tab = "week"
    today = timezone.localdate()
    week = today - timedelta(days=today.weekday())
    if request.method == "POST" and request.POST.get("op") == "decide":
        if not can_approve:
            messages.error(request, "Timesheet approvals are for managers and admins.")
        else:
            item = get_object_or_404(Timesheet, pk=request.POST.get("pk"), status=Timesheet.Status.PENDING)
            if me and item.employee_id == me.id:
                messages.error(request, "You cannot decide your own timesheet.")
            elif not has_perm(request.user, "people.manage") and item.employee_id not in ids and item.approver_id != getattr(me, "id", None):
                messages.error(request, "You cannot decide this timesheet.")
            else:
                item.status = Timesheet.Status.APPROVED if request.POST.get("action") == "approve" else Timesheet.Status.REJECTED
                item.decision_note = request.POST.get("note", "")
                if me:
                    item.approver = me
                item.save(update_fields=["status", "decision_note", "approver", "updated_at"])
                messages.success(request, "Timesheet updated.")
        return redirect(f"{reverse('team:timesheets')}?tab=approvals")
    sheets = Timesheet.objects.filter(employee_id__in=ids).select_related("employee").prefetch_related("entries__project__client")
    current = list(sheets.filter(week_start=week))
    earlier = list(sheets.exclude(week_start=week))
    approvals = []
    if can_approve and tab == "approvals":
        pending = Timesheet.objects.filter(status=Timesheet.Status.PENDING).select_related("employee").prefetch_related("entries__project")
        if me:
            pending = pending.exclude(employee=me)
        if not has_perm(request.user, "people.manage"):
            pending = pending.filter(employee_id__in=ids)
        approvals = list(pending)
    return render(request, "portal/team_timesheet.html", {
        "page_title": "Timesheets",
        "crumbs": ["My Team", "Timesheets"],
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in pairs],
        "tab": tab,
        "tab_menu": True,
        "week_rows": current,
        "history": earlier,
        "approvals": approvals,
        "can_approve": can_approve,
    })


EXPENSE_TABS = [
    ("waiting", "Waiting For Approval"),
    ("approved", "Approved Claims"),
    ("past", "Past Claims"),
    ("advances", "Past Advances"),
]


def _person_filters(request, person, query=""):
    if request.GET.get("department") and person.department.name != request.GET.get("department"):
        return False
    if request.GET.get("location") and person.location.name != request.GET.get("location"):
        return False
    if request.GET.get("unit") and person.business_unit.name != request.GET.get("unit"):
        return False
    if request.GET.get("cost") and person.cost_center.name != request.GET.get("cost"):
        return False
    needle = (request.GET.get("q") or "").strip().lower()
    if needle and needle not in person.full_name.lower() and needle not in person.employee_code.lower() and needle not in query.lower():
        return False
    return True


def _rupees(value):
    amount = inr(value or 0).replace("₹", "")
    if amount.endswith(".00"):
        amount = amount[:-3]
    return amount


def _claim_row(claim):
    total = claim.total_amount
    approved = total if claim.status in {ExpenseClaim.Status.APPROVED, ExpenseClaim.Status.PAID} else 0
    return {"claim": claim, "count": len(claim.items.all()), "total": _rupees(total), "approved": _rupees(approved)}


@login_required
def expenses(request, home="team"):
    me = current_employee(request.user)
    if home == "desk":
        from apps.core.access import data_scope, visible_people

        scope = data_scope(request.user)
        if scope == "own":
            return redirect("me:expenses")
        if scope == "team":
            people = list(_reports(request).select_related("department", "designation", "location", "business_unit", "cost_center"))
        else:
            people = list(visible_people(request.user).select_related("department", "designation", "location", "business_unit", "cost_center"))
    else:
        people = list(_reports(request).select_related("department", "designation", "location", "business_unit", "cost_center"))
    ids = [person.id for person in people]
    tab = request.GET.get("tab") or "waiting"
    if tab not in {key for key, _ in EXPENSE_TABS}:
        tab = "waiting"
    home_url = reverse("expenses:mine") if home == "desk" else reverse("team:expenses")
    if request.method == "POST" and me:
        action = request.POST.get("action")
        if request.POST.get("op") == "claims" and action in {"approve", "reject"}:
            claims = ExpenseClaim.objects.filter(pk__in=request.POST.getlist("claim"), employee_id__in=ids)
            updated = 0
            for claim in claims:
                if action == "approve" and claim.status == ExpenseClaim.Status.PENDING:
                    claim.status = ExpenseClaim.Status.APPROVED
                elif action == "reject" and claim.status in {ExpenseClaim.Status.PENDING, ExpenseClaim.Status.APPROVED}:
                    claim.status = ExpenseClaim.Status.REJECTED
                else:
                    continue
                claim.approver = me
                claim.decision_note = request.POST.get("note", "")
                claim.save(update_fields=["status", "approver", "decision_note", "updated_at"])
                updated += 1
            messages.success(request, f"{updated} expense claim{'s' if updated != 1 else ''} updated.")
        elif request.POST.get("op") == "advances" and action in {"approve", "reject"}:
            advances = AdvanceRequest.objects.filter(pk__in=request.POST.getlist("advance"), employee_id__in=ids)
            updated = 0
            for item in advances:
                if action == "approve" and item.status == AdvanceRequest.Status.PENDING:
                    item.status = AdvanceRequest.Status.APPROVED
                elif action == "reject" and item.status in {AdvanceRequest.Status.PENDING, AdvanceRequest.Status.APPROVED}:
                    item.status = AdvanceRequest.Status.REJECTED
                else:
                    continue
                item.save(update_fields=["status", "updated_at"])
                updated += 1
            messages.success(request, f"{updated} advance request{'s' if updated != 1 else ''} updated.")
        query = request.GET.urlencode()
        return redirect(f"{home_url}?{query}" if query else home_url)
    start, end = _span(request, 30)
    claims = ExpenseClaim.objects.filter(employee_id__in=ids).select_related("employee__department", "employee__location", "employee__business_unit", "employee__cost_center", "employee__designation", "approver").prefetch_related("items")
    advances = AdvanceRequest.objects.filter(employee_id__in=ids).select_related("employee__department", "employee__location", "employee__business_unit", "employee__cost_center", "employee__designation")
    def keep_claim(claim):
        return _person_filters(request, claim.employee, claim.title) and start <= claim.submitted_on <= end
    def keep_advance(item):
        return _person_filters(request, item.employee, item.reason) and start <= item.needed_by <= end
    context = {
        "page_title": "Expenses",
        "crumbs": ["Expenses"] if home == "desk" else ["My Team", "Expenses"],
        "scope_label": "the organisation" if home == "desk" else "your team",
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in EXPENSE_TABS],
        "tab": tab,
        "tab_menu": True,
        "start": start.isoformat(),
        "end": end.isoformat(),
        "departments": sorted({person.department.name for person in people}),
        "locations": sorted({person.location.name for person in people}),
        "units": sorted({person.business_unit.name for person in people}),
        "costs": sorted({person.cost_center.name for person in people}),
        "query": request.GET.get("q", ""),
        "department": request.GET.get("department", ""),
        "location": request.GET.get("location", ""),
        "unit": request.GET.get("unit", ""),
        "cost": request.GET.get("cost", ""),
    }
    if tab == "waiting":
        context["pending_advances"] = [item for item in advances if item.status == AdvanceRequest.Status.PENDING and _person_filters(request, item.employee, item.reason)]
        context["pending_claims"] = [_claim_row(item) for item in claims if item.status == ExpenseClaim.Status.PENDING and _person_filters(request, item.employee, item.title)]
    elif tab == "approved":
        context["approved_advances"] = [item for item in advances if item.status == AdvanceRequest.Status.APPROVED and _person_filters(request, item.employee, item.reason)]
        context["process_claims"] = [_claim_row(item) for item in claims if item.status == ExpenseClaim.Status.APPROVED and _person_filters(request, item.employee, item.title)]
    elif tab == "past":
        context["paid_claims"] = [_claim_row(item) for item in claims if item.status == ExpenseClaim.Status.PAID and keep_claim(item)]
        context["settled_advances"] = [item for item in advances if item.status == AdvanceRequest.Status.SETTLED and keep_advance(item)]
    elif tab == "advances":
        context["advance_history"] = [item for item in advances if item.status in {AdvanceRequest.Status.APPROVED, AdvanceRequest.Status.SETTLED, AdvanceRequest.Status.REJECTED} and keep_advance(item)]
    return render(request, "portal/team_expenses.html", context)


PERF_TABS = [
    ("insights", "KRA Insights"),
    ("kras", "Team KRAs"),
    ("feedback", "Feedback"),
    ("pip", "PIP"),
    ("reviews", "Reviews"),
    ("competencies", "Competencies"),
    ("reports", "Reports"),
]


def _half(period):
    year = timezone.localdate().year
    half = "H2"
    if period and "-" in period:
        half, _, year_text = period.partition("-")
        try:
            year = int(year_text)
        except ValueError:
            year = timezone.localdate().year
    if half == "H1":
        return date(year, 1, 1), date(year, 6, 30), f"H1-{year}"
    return date(year, 7, 1), date(year, 12, 31), f"H2-{year}"


def _kra_bucket(goal, today):
    if goal.status in {Goal.Status.COMPLETED, Goal.Status.CANCELLED}:
        return "closed"
    if goal.progress_percent <= 0:
        return "not_started"
    if goal.due_date < today or goal.progress_percent < 25:
        return "at_risk"
    if goal.progress_percent < 50:
        return "needs"
    return "on_track"


@login_required
def performance(request):
    me = current_employee(request.user)
    people = list(_reports(request).select_related("department", "designation", "location"))
    ids = [person.id for person in people]
    tab = request.GET.get("tab") or "insights"
    if tab not in {key for key, _ in PERF_TABS}:
        tab = "insights"
    start, end, period = _half(request.GET.get("period"))
    if request.GET.get("download") == "kra":
        response = HttpResponse(content_type="text/csv")
        response["Content-Disposition"] = 'attachment; filename="team-kra-import.csv"'
        writer = csv.writer(response)
        writer.writerow(["Employee code", "Title", "Description", "Type", "Year", "Start", "End", "Metric", "Start value", "End value", "Direction", "KPI", "Tags", "Include in reviews"])
        writer.writerow(["TIF008", "Improve customer satisfaction", "Raise the score for delivery and support.", "individual", timezone.localdate().year, f"{timezone.localdate().year}-01-01", f"{timezone.localdate().year}-12-31", "CSAT", "0", "100", "increase", "CSAT above 90", "", "yes"])
        return response
    if request.method == "POST" and me:
        action = request.POST.get("op")
        person_id = request.POST.get("employee")
        person = next((member for member in people if str(member.pk) == str(person_id)), None) if person_id else None
        if action == "remind":
            missing = [person.full_name for person in people if not Goal.objects.filter(employee=person, start_date__lte=end, due_date__gte=start).exists()]
            messages.success(request, "Reminder noted for " + (", ".join(missing) if missing else "the team") + ".")
        elif action == "kra":
            titles = request.POST.getlist("kpi_title")
            starts = request.POST.getlist("kpi_start")
            targets = request.POST.getlist("kpi_target")
            kpis = [{"title": title, "start": starts[index] if index < len(starts) else 0, "target": targets[index] if index < len(targets) else 100} for index, title in enumerate(titles)]
            try:
                if person is None:
                    raise ValueError("Choose an owner from your team.")
                draft = request.POST.get("save") == "draft"
                if not (request.POST.get("title") or "").strip():
                    raise ValueError("Add what you want to achieve.")
                if not draft and not any((item["title"] or "").strip() for item in kpis):
                    raise ValueError("Add at least one KPI.")
                _save_kra(person, request.POST, kpis, status=Goal.Status.DRAFT if draft else Goal.Status.ACTIVE)
            except ValueError as exc:
                messages.error(request, str(exc))
                return redirect(f"{reverse('team:performance')}?tab=kras&period={period}&form=1")
            messages.success(request, f"KRA added for {person.full_name}.")
        elif action == "import":
            upload = request.FILES.get("file")
            if not upload:
                messages.error(request, "Choose an Excel or CSV file.")
                return redirect(f"{reverse('team:performance')}?tab=kras&period={period}&import=1")
            try:
                rows = _sheet_rows(upload)
            except Exception:
                messages.error(request, "That file could not be read. Use the sample columns, as .xlsx or .csv.")
                return redirect(f"{reverse('team:performance')}?tab=kras&period={period}&import=1")
            saved = 0
            for row in rows:
                title = _cell(row, "title", "what do you want to achieve", "kra")
                if not str(title).strip():
                    continue
                code = str(_cell(row, "employee code", "employee_code", "employee", "owner") or "").strip().lower()
                owner = next((member for member in people if member.employee_code.lower() == code or member.full_name.lower() == code), None) or person
                if owner is None:
                    continue
                _save_kra(owner, {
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
                    "include_in_reviews": _cell(row, "include in reviews", "include_in_reviews") or "yes",
                    "progress_type": "percentage",
                }, [{"title": str(_cell(row, "kpi") or title), "start": _cell(row, "start value") or 0, "target": _cell(row, "end value") or 100}])
                saved += 1
            messages.success(request, f"{saved} KRA{'s' if saved != 1 else ''} imported.")
        elif action == "feedback" and person and request.POST.get("body"):
            kind = request.POST.get("kind") or Feedback.Kind.FEEDBACK
            Feedback.objects.create(
                author=me,
                recipient=person,
                body=request.POST.get("body").strip(),
                kind=Feedback.Kind.PRAISE if kind == "praise" else Feedback.Kind.FEEDBACK,
                is_internal_note=kind == "note",
            )
            messages.success(request, "Feedback saved.")
        elif action == "pip" and person and request.POST.get("reason"):
            plan = PerformancePlan.objects.create(
                employee=person,
                owner=me,
                title="Performance improvement",
                reason=request.POST.get("reason").strip(),
                start_date=request.POST.get("start") or timezone.localdate(),
                end_date=request.POST.get("end") or (timezone.localdate() + timedelta(days=90)),
                status=PerformancePlan.Status.IN_PROGRESS,
            )
            task = (request.POST.get("task") or "").strip()
            if task:
                PlanTask.objects.create(plan=plan, title=task[:200])
            messages.success(request, f"{person.full_name} is on a performance improvement plan.")
        elif action == "skill":
            skill = Skill.objects.filter(pk=request.POST.get("skill")).first()
            chosen = Employee.objects.filter(pk__in=request.POST.getlist("employee")).filter(pk__in=ids)
            if skill and chosen:
                for member in chosen:
                    EmployeeSkill.objects.update_or_create(employee=member, skill=skill, defaults={"level": request.POST.get("level") or 1, "assessed_on": timezone.localdate()})
                messages.success(request, f"{skill.name} assigned.")
            else:
                messages.error(request, "Choose a competency and at least one employee.")
        query = request.GET.urlencode()
        return redirect(f"{reverse('team:performance')}?{query}" if query else f"{reverse('team:performance')}?tab={tab}")
    goals = list(Goal.objects.filter(employee_id__in=ids, start_date__lte=end, due_date__gte=start).select_related("employee"))
    today = timezone.localdate()
    context = {
        "page_title": "Performance",
        "crumbs": ["My Team", "Performance"],
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}&period={period}", "active": tab == key} for key, label in PERF_TABS],
        "tab": tab,
        "tab_menu": True,
        "period": period,
        "period_label": f"{period} ({start:%d %b} – {end:%d %b})",
        "periods": [f"H1-{start.year}", f"H2-{start.year}"],
        "people": people,
        "skills": Skill.objects.all(),
        "locations": sorted({person.location.name for person in people}),
        "titles": sorted({person.designation.name for person in people}),
    }
    if tab == "insights":
        context.update(_kra_insights(people, goals, today, request.GET.get("q", ""), request.GET.get("view") or "kra"))
    elif tab == "kras":
        context["goals"] = goals
        context["kra_year"] = timezone.localdate().year
        context["parent_goals"] = Goal.objects.filter(is_private=False).select_related("employee")
        context["open_panel"] = "import" if request.GET.get("import") == "1" else ("kra" if request.GET.get("form") == "1" else "")
    elif tab == "feedback":
        context.update(_team_feedback(request, me, people, ids, start, end))
    elif tab == "pip":
        plans = PerformancePlan.objects.filter(employee_id__in=ids).select_related("employee", "owner")
        state = request.GET.get("state") or "open"
        if state == "done":
            plans = plans.filter(status=PerformancePlan.Status.COMPLETED)
        elif state == "approval":
            plans = plans.filter(status=PerformancePlan.Status.DRAFT)
        else:
            plans = plans.filter(status=PerformancePlan.Status.IN_PROGRESS)
        context["plans"] = plans
        context["state"] = state
    elif tab == "reviews":
        context["reviews"] = Review.objects.filter(employee_id__in=ids).exclude(cycle__status="draft").select_related("employee", "cycle", "reviewer")
    elif tab == "competencies":
        context.update(_team_skills(request, people))
    elif tab == "reports":
        context["report_rows"] = _perf_report(people, goals, ids)
    return render(request, "portal/team_performance.html", context)


def _kra_insights(people, goals, today, query, view):
    needle = query.strip().lower()
    by_person = {}
    for goal in goals:
        by_person.setdefault(goal.employee_id, []).append(goal)
    rows = []
    for person in people:
        if needle and needle not in person.full_name.lower() and needle not in person.employee_code.lower():
            continue
        owned = by_person.get(person.id, [])
        counts = {"not_started": 0, "on_track": 0, "needs": 0, "at_risk": 0, "closed": 0}
        for goal in owned:
            counts[_kra_bucket(goal, today)] += 1
        progress = round(sum(goal.progress_percent for goal in owned) / len(owned)) if owned else 0
        rows.append({"person": person, "total": len(owned), "unaligned": sum(1 for goal in owned if goal.parent_id is None), "progress": progress, **counts})
    status_counts = {"not_started": 0, "on_track": 0, "needs": 0, "at_risk": 0, "closed": 0}
    for goal in goals:
        status_counts[_kra_bucket(goal, today)] += 1
    return {
        "employee_count": len(people),
        "kra_count": len(goals),
        "without": sum(1 for person in people if person.id not in by_person),
        "stale": sum(1 for goal in goals if goal.progress_percent == 0 and goal.status == Goal.Status.ACTIVE),
        "unaligned": sum(1 for goal in goals if goal.parent_id is None),
        "status_counts": status_counts,
        "overview": rows,
        "insight_view": view,
        "query": query,
    }


def _team_feedback(request, me, people, ids, start, end):
    selected = request.GET.get("person") or ""
    kind = request.GET.get("kind") or ""
    window_start = timezone.make_aware(datetime.combine(start, time.min))
    window_end = timezone.make_aware(datetime.combine(end + timedelta(days=1), time.min))
    items = Feedback.objects.filter(recipient_id__in=ids, created_at__gte=window_start, created_at__lt=window_end).select_related("author", "recipient")
    if selected:
        items = items.filter(recipient_id=selected)
    if kind == "praise":
        items = items.filter(kind=Feedback.Kind.PRAISE, is_internal_note=False)
    elif kind == "note":
        items = items.filter(is_internal_note=True)
    elif kind == "feedback":
        items = items.filter(kind=Feedback.Kind.FEEDBACK, is_internal_note=False)
    return {"feedback_items": items, "selected": selected, "kind": kind, "feedback_start": start.isoformat(), "feedback_end": end.isoformat()}


def _team_skills(request, people):
    location = request.GET.get("location") or ""
    title = request.GET.get("title") or ""
    query = (request.GET.get("q") or "").strip().lower()
    rows = []
    for person in people:
        if location and person.location.name != location:
            continue
        if title and person.designation.name != title:
            continue
        if query and query not in person.full_name.lower():
            continue
        skills = list(EmployeeSkill.objects.filter(employee=person).select_related("skill"))
        rows.append({"person": person, "skills": skills})
    return {"skill_rows": rows, "skill_location": location, "skill_title": title, "query": request.GET.get("q", ""), "skill_total": EmployeeSkill.objects.filter(employee__in=people).count(), "category_total": Skill.objects.values("category").distinct().count()}


PROFILE_TABS = [("approvals", "Profile Approvals"), ("past", "Past Changes")]


@login_required
def profile_changes(request):
    me = current_employee(request.user)
    people = list(_reports(request))
    ids = [person.id for person in people]
    tab = request.GET.get("tab") or "approvals"
    if tab not in {key for key, _ in PROFILE_TABS}:
        tab = "approvals"
    if request.method == "POST" and me:
        action = request.POST.get("action")
        change = ProfileChangeRequest.objects.filter(pk=request.POST.get("request_id"), employee_id__in=ids, status=ProfileChangeRequest.Status.PENDING).select_related("employee").first()
        if change and action in {"approve", "reject"}:
            if action == "approve":
                change.apply()
                change.status = ProfileChangeRequest.Status.APPROVED
            else:
                change.status = ProfileChangeRequest.Status.REJECTED
            change.approver = me
            change.decision_note = (request.POST.get("note") or "")[:240]
            change.decided_at = timezone.now()
            change.save(update_fields=["status", "approver", "decision_note", "decided_at", "updated_at"])
            messages.success(request, f"Profile change {change.get_status_display().lower()} for {change.employee.full_name}.")
        return redirect(f"{reverse('team:profile_changes')}?tab={'past' if action in {'approve', 'reject'} else tab}")
    changes = ProfileChangeRequest.objects.filter(employee_id__in=ids).select_related("employee", "approver")
    return render(request, "portal/team_profile.html", {
        "page_title": "Profile changes",
        "crumbs": ["My Team", "Profile Changes"],
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in PROFILE_TABS],
        "tab": tab,
        "tab_menu": True,
        "pending": changes.filter(status=ProfileChangeRequest.Status.PENDING),
        "past": changes.exclude(status=ProfileChangeRequest.Status.PENDING),
    })


def _perf_report(people, goals, ids):
    rows = []
    for person in people:
        owned = [goal for goal in goals if goal.employee_id == person.id]
        rows.append({
            "person": person,
            "kras": len(owned),
            "progress": round(sum(goal.progress_percent for goal in owned) / len(owned)) if owned else 0,
            "feedback": Feedback.objects.filter(recipient=person).count(),
            "plans": PerformancePlan.objects.filter(employee=person, status=PerformancePlan.Status.IN_PROGRESS).count(),
            "reviews": Review.objects.filter(employee=person).exclude(cycle__status="draft").count(),
        })
    return rows
