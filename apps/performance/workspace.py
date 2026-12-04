import csv
from datetime import date, datetime, timedelta

from django.contrib import messages
from django.db.models import Q
from django.http import HttpResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import current_employee, require
from apps.payroll.models import SalaryRevision
from apps.people.models import Employee
from apps.performance.models import (
    AgendaTemplate,
    CompetencyRequest,
    EmployeeSkill,
    Goal,
    KeyResult,
    MeetingAction,
    OneOnOne,
    Skill,
)
from apps.portal.me_views import _save_kra, _sheet_rows

FRAMES = (
    ("H2-2026", date(2026, 7, 1), date(2026, 12, 31)),
    ("H1-2026", date(2026, 1, 1), date(2026, 6, 30)),
    ("2026", date(2026, 1, 1), date(2026, 12, 31)),
)
SECTIONS = (
    ("kras", "KRAs", "performance:kras"),
    ("meetings", "1:1 Meetings", "performance:meetings"),
    ("salary", "Salary & Promotion", "performance:salary"),
    ("competencies", "Competencies", "performance:competencies"),
)
VIEWS = {
    "kras": (("insights", "Insights"), ("me", "Me"), ("team", "My Team"), ("manage", "Manage KRAs")),
    "meetings": (("mine", "My Meetings"), ("actions", "Action Items")),
    "salary": (("pending", "Pending revisions & promotions"), ("history", "All revisions & promotions")),
    "competencies": (("mine", "My competencies"), ("team", "My team's competencies"), ("requests", "Manage update requests")),
}
IMPORT_FIELDS = (
    ("employee_code", "Employee Number"),
    ("title", "KRA Name"),
    ("kra_type", "KRA Type"),
    ("timeframe", "Time frame"),
    ("kpi", "KPI Title"),
    ("start_value", "Initial Value"),
    ("target_value", "Target Value"),
)


def hub(request, section):
    require(request, "performance.view")
    me = current_employee(request.user)
    if me is None:
        messages.error(request, "Your login is not linked to an employee.")
        return redirect("portal:home")
    view = request.GET.get("view") or VIEWS[section][0][0]
    if view not in {key for key, _label in VIEWS[section]}:
        view = VIEWS[section][0][0]
    if request.GET.get("download") == "kra":
        return _template_csv()
    if request.method == "POST":
        return _post(request, me, section, view)
    return render(request, "performance/hub.html", _context(request, me, section, view))


def _post(request, me, section, view):
    op = request.POST.get("op")
    try:
        if op == "kra":
            _create_kra(request, me)
            messages.success(request, "KRA saved.")
        elif op == "remind":
            messages.success(request, "Reminder noted for employees without KRAs in this timeframe.")
        elif op == "import-upload":
            return _stage_import(request, section, view)
        elif op == "import-map":
            request.session["kra_import_map"] = {key: request.POST.get(key, "") for key, _label in IMPORT_FIELDS}
            return _redirect(request, section, view, import_step="review")
        elif op == "import-confirm":
            saved = _commit_import(request, me)
            messages.success(request, f"{saved} KRA{'s' if saved != 1 else ''} imported.")
            request.session.pop("kra_import_rows", None)
            request.session.pop("kra_import_headers", None)
            return _redirect(request, section, "manage", import_step=None, form=None)
        elif op == "meeting":
            _schedule(request, me)
            messages.success(request, "1:1 meeting scheduled.")
        elif op == "action":
            _action(request, me)
            messages.success(request, "Action item saved.")
        elif op == "action-done":
            MeetingAction.objects.filter(pk=request.POST.get("action_id")).update(status=MeetingAction.Status.DONE)
            messages.success(request, "Action item closed.")
        elif op == "template":
            AgendaTemplate.objects.create(owner=me, title=(request.POST.get("title") or "Agenda").strip()[:140], body=(request.POST.get("body") or "").strip())
            messages.success(request, "Agenda template saved.")
        elif op == "skill":
            _assign_skill(request, me)
            messages.success(request, "Competency assigned.")
        elif op == "skill-decide":
            item = get_object_or_404(CompetencyRequest, pk=request.POST.get("request_id"))
            choice = request.POST.get("decision")
            if choice == "approve":
                EmployeeSkill.objects.update_or_create(employee=item.employee, skill=item.skill, defaults={"level": item.requested_level, "assessed_on": timezone.localdate()})
                item.status = CompetencyRequest.Status.APPROVED
            else:
                item.status = CompetencyRequest.Status.REJECTED
            item.reviewer = me
            item.save()
            messages.success(request, "Request updated.")
    except ValueError as exc:
        messages.error(request, str(exc))
        return _redirect(request, section, view, form="1")
    return _redirect(request, section, view, form=None, import_step=None)


def _context(request, me, section, view):
    frame = _frame(request.GET.get("frame"))
    scope = request.GET.get("scope") or "direct"
    people = _people(me, scope)
    goals = _goals_in(frame).filter(employee__in=people).select_related("employee", "employee__department", "employee__designation", "parent").prefetch_related("key_results")
    my_goals = _goals_in(frame).filter(employee=me).prefetch_related("key_results")
    import_step = request.GET.get("import") or ""
    rows = request.session.get("kra_import_rows") or []
    headers = request.session.get("kra_import_headers") or []
    mapped = _mapped_rows(rows, headers, request.session.get("kra_import_map") or {})
    owner_id = request.GET.get("owner") or ""
    owner = people.filter(pk=owner_id).first() if owner_id else None
    if view == "me":
        owner = me
    context = {
        "page_title": dict((key, label) for key, label, _url in SECTIONS)[section],
        "section": section,
        "view": view,
        "modules": [{"key": key, "label": label, "href": reverse(url), "active": key == section} for key, label, url in SECTIONS],
        "subtabs": [{"key": key, "label": label, "href": _href(section, key, frame=frame[0], scope=scope), "active": key == view} for key, label in VIEWS[section]],
        "me": me,
        "frame": {"code": frame[0], "start": frame[1], "end": frame[2], "label": _frame_label(frame)},
        "frames": [{"code": code, "label": _frame_label((code, start, end))} for code, start, end in FRAMES],
        "scope": scope,
        "scopes": [("direct", "Direct Reports"), ("tree", "Direct and indirect"), ("all", "All employees")],
        "people": people,
        "goals": goals,
        "my_goals": my_goals,
        "parent_goals": Goal.objects.filter(is_private=False).exclude(employee=me).select_related("employee")[:40],
        "colleagues": Employee.objects.exclude(employment_status=Employee.Status.EXITED).select_related("department", "designation", "location", "manager").order_by("first_name"),
        "open_panel": _open_panel(request, import_step),
        "import_step": import_step or "upload",
        "import_headers": headers,
        "import_preview": mapped[:12],
        "import_count": len([row for row in mapped if row.get("title")]),
        "owner": owner,
        "lock_owner": view == "me",
        "q": request.GET.get("q", ""),
        "import_fields": IMPORT_FIELDS,
        "import_map": request.session.get("kra_import_map") or {},
        "catalogue": Skill.objects.all(),
    }
    if section == "kras":
        context.update(_kra_context(request, people, goals, frame))
    elif section == "meetings":
        context.update(_meeting_context(request, me))
    elif section == "salary":
        context.update(_salary_context(request, people))
    else:
        context.update(_skill_context(request, me, people))
    return context


def _kra_context(request, people, goals, frame):
    query = (request.GET.get("q") or "").strip().lower()
    band_filter = request.GET.get("chip") or "all"
    visible = []
    for goal in goals:
        if band_filter == "pending" and goal.status != Goal.Status.DRAFT:
            continue
        if band_filter == "unaligned" and goal.parent_id:
            continue
        if band_filter == "stale" and goal.progress_percent:
            continue
        if query and query not in goal.title.lower() and query not in goal.employee.full_name.lower():
            continue
        visible.append(goal)
    by_employee = {}
    for goal in goals:
        by_employee.setdefault(goal.employee_id, []).append(goal)
    overview = []
    without = 0
    stale_people = 0
    for person in people:
        owned = by_employee.get(person.id, [])
        if not owned:
            without += 1
        elif all(goal.progress_percent == 0 and goal.status != Goal.Status.COMPLETED for goal in owned):
            stale_people += 1
        if query and query not in person.full_name.lower() and query not in (person.employee_code or "").lower() and query not in person.designation.name.lower():
            continue
        if request.GET.get("dept") and person.department.name != request.GET.get("dept"):
            continue
        if request.GET.get("title") and person.designation.name != request.GET.get("title"):
            continue
        if request.GET.get("manager") and (not person.manager_id or person.manager.full_name != request.GET.get("manager")):
            continue
        if request.GET.get("location") and person.location.name != request.GET.get("location"):
            continue
        if request.GET.get("worker") and _worker(person) != request.GET.get("worker"):
            continue
        counts = {"not_started": 0, "on_track": 0, "needs_attention": 0, "at_risk": 0, "closed": 0}
        kpi_counts = {"not_started": 0, "on_track": 0, "needs_attention": 0, "at_risk": 0, "closed": 0}
        progress_total = 0
        kpi_total = 0
        for goal in owned:
            counts[_band(goal)] += 1
            progress_total += goal.progress_percent
            for kpi in goal.key_results.all():
                kpi_counts[_kpi_band(kpi)] += 1
                kpi_total += 1
        overview.append({
            "person": person,
            "total": len(owned),
            "unaligned": sum(1 for goal in owned if not goal.parent_id),
            "counts": counts,
            "kpi_counts": kpi_counts,
            "kpis": kpi_total,
            "pending": sum(1 for goal in owned if goal.status == Goal.Status.DRAFT),
            "progress": round(progress_total / len(owned)) if owned else 0,
            "worker": _worker(person),
        })
    if request.GET.get("view") == "manage" and request.GET.get("pane") != "kras":
        chip = request.GET.get("chip") or "all"
        if chip == "without":
            overview = [row for row in overview if row["total"] == 0]
        elif chip == "pending":
            overview = [row for row in overview if row["pending"]]
    status_counts = {"not_started": 0, "on_track": 0, "needs_attention": 0, "at_risk": 0, "closed": 0, "draft": 0}
    for goal in goals:
        if goal.status == Goal.Status.DRAFT:
            status_counts["draft"] += 1
        status_counts[_band(goal)] += 1
    return {
        "visible_goals": visible,
        "overview": overview,
        "employee_count": people.count(),
        "kra_count": goals.count(),
        "without_count": without,
        "stale_count": stale_people,
        "unaligned_count": sum(1 for goal in goals if not goal.parent_id),
        "status_counts": status_counts,
        "pane": request.GET.get("pane") or "kras",
        "chip": band_filter,
        "departments": sorted({person.department.name for person in people}),
        "titles": sorted({person.designation.name for person in people}),
        "locations": sorted({person.location.name for person in people}),
        "managers": sorted({person.manager.full_name for person in people if person.manager_id}),
    }


def _meeting_context(request, me):
    today = timezone.localdate()
    start = _parse_date(request.GET.get("from"), today - timedelta(days=15))
    end = _parse_date(request.GET.get("to"), today + timedelta(days=15))
    query = (request.GET.get("q") or "").strip().lower()
    meetings = OneOnOne.objects.filter(Q(manager=me) | Q(employee=me), scheduled_at__date__gte=start, scheduled_at__date__lte=end).select_related("manager", "employee", "employee__department")
    if query:
        meetings = [item for item in meetings if query in item.agenda.lower() or query in item.employee.full_name.lower() or query in item.manager.full_name.lower()]
    else:
        meetings = list(meetings)
    now = timezone.now()
    actions = MeetingAction.objects.filter(Q(employee=me) | Q(employee__manager=me) | Q(meeting__manager=me)).select_related("employee", "employee__department", "meeting")
    status_filter = request.GET.get("status") or ""
    if status_filter == "open":
        actions = actions.filter(status=MeetingAction.Status.OPEN)
    elif status_filter == "done":
        actions = actions.filter(status=MeetingAction.Status.DONE)
    if query and request.GET.get("view") == "actions":
        actions = [item for item in actions if query in item.title.lower() or query in item.employee.full_name.lower()]
    return {
        "date_from": start.isoformat(),
        "date_to": end.isoformat(),
        "upcoming": [item for item in meetings if item.status == OneOnOne.Status.SCHEDULED and item.scheduled_at >= now],
        "pending_meetings": [item for item in meetings if item.status == OneOnOne.Status.SCHEDULED and item.scheduled_at < now],
        "completed_meetings": [item for item in meetings if item.status == OneOnOne.Status.DONE],
        "meetings": meetings,
        "actions": actions,
        "templates": AgendaTemplate.objects.filter(Q(owner=me) | Q(owner__isnull=True)),
        "action_status": status_filter or "open",
    }


def _salary_context(request, people):
    revisions = SalaryRevision.objects.filter(employee__in=people).select_related("employee", "employee__department", "employee__designation", "cycle")
    query = (request.GET.get("q") or "").strip().lower()
    if query:
        revisions = revisions.filter(Q(employee__first_name__icontains=query) | Q(employee__last_name__icontains=query) | Q(employee__employee_code__icontains=query))
    pending = revisions.filter(status=SalaryRevision.Status.HELD)
    finalised = revisions.filter(status=SalaryRevision.Status.RELEASED)
    history = {}
    for item in revisions.order_by("employee__first_name", "-effective_from"):
        history.setdefault(item.employee_id, {"person": item.employee, "rows": []})["rows"].append(item)
    chip = request.GET.get("chip") or "pending"
    if chip not in {"pending", "finalised"}:
        chip = "pending"
    return {
        "pending_revisions": pending,
        "final_revisions": finalised,
        "revision_history": list(history.values()),
        "salary_tab": request.GET.get("view") or "pending",
        "salary_chip": chip,
        "shown_revisions": finalised if chip == "finalised" else pending,
    }


def _skill_context(request, me, people):
    mine = EmployeeSkill.objects.filter(employee=me).select_related("skill")
    team = []
    for person in people:
        skills = list(EmployeeSkill.objects.filter(employee=person).select_related("skill"))
        team.append({"person": person, "skills": skills, "count": len(skills)})
    requests = CompetencyRequest.objects.select_related("employee", "skill", "reviewer")
    team_requests = requests.filter(employee__in=people)
    mine_requests = requests.filter(employee=me)
    return {
        "my_skills": mine,
        "skill_count": mine.count(),
        "category_count": mine.values("skill__category").distinct().count(),
        "team_skills": team,
        "catalogue": Skill.objects.all(),
        "pending_requests": team_requests.filter(status=CompetencyRequest.Status.PENDING),
        "past_requests": team_requests.exclude(status=CompetencyRequest.Status.PENDING),
        "my_pending_requests": mine_requests.filter(status=CompetencyRequest.Status.PENDING),
        "my_past_requests": mine_requests.exclude(status=CompetencyRequest.Status.PENDING),
        "skill_for": request.GET.get("skill_for") or "",
        "group_skills": request.GET.get("group") == "1",
    }


def _create_kra(request, me):
    owner = me
    owner_id = request.POST.get("owner")
    if owner_id:
        owner = get_object_or_404(Employee, pk=owner_id)
    title = (request.POST.get("title") or "").strip()
    if not title:
        raise ValueError("Add what you want to achieve.")
    titles = request.POST.getlist("kpi_title")
    starts = request.POST.getlist("kpi_start")
    targets = request.POST.getlist("kpi_target")
    kpis = [{"title": name, "start": starts[index] if index < len(starts) else 0, "target": targets[index] if index < len(targets) else 100} for index, name in enumerate(titles)]
    draft = request.POST.get("save") == "draft"
    if not draft and not any(item["title"].strip() for item in kpis):
        raise ValueError("Add at least one KPI.")
    start, end, year = _dates_for_choice(request.POST.get("timeframe") or "2026")
    data = request.POST.copy()
    data["timeframe_year"] = year
    data["start_date"] = start.isoformat()
    data["end_date"] = end.isoformat()
    _save_kra(owner, data, kpis, status=Goal.Status.DRAFT if draft else Goal.Status.ACTIVE)


def _schedule(request, me):
    other = get_object_or_404(Employee, pk=request.POST.get("with"))
    when = datetime.fromisoformat(request.POST.get("scheduled_at"))
    if timezone.is_naive(when):
        when = timezone.make_aware(when)
    if me.manager_id == other.id:
        manager, person = other, me
    else:
        manager, person = me, other
    meeting = OneOnOne.objects.create(manager=manager, employee=person, scheduled_at=when, agenda=(request.POST.get("agenda") or "").strip())
    action = (request.POST.get("action_title") or "").strip()
    if action:
        MeetingAction.objects.create(meeting=meeting, employee=person, title=action[:200], due_date=_parse_date(request.POST.get("action_due"), None))


def _action(request, me):
    title = (request.POST.get("title") or "").strip()
    if not title:
        raise ValueError("Name the action item.")
    employee_id = request.POST.get("employee") or me.id
    MeetingAction.objects.create(
        employee_id=employee_id,
        title=title[:200],
        due_date=_parse_date(request.POST.get("due_date"), None),
        meeting_id=request.POST.get("meeting") or None,
    )


def _assign_skill(request, me):
    employee = get_object_or_404(Employee, pk=request.POST.get("employee") or me.id)
    skill = get_object_or_404(Skill, pk=request.POST.get("skill"))
    level = int(request.POST.get("level") or 1)
    if request.POST.get("as_request") == "1":
        CompetencyRequest.objects.create(employee=employee, skill=skill, requested_level=level, reviewer=me)
        return
    EmployeeSkill.objects.update_or_create(employee=employee, skill=skill, defaults={"level": level, "assessed_on": timezone.localdate()})


def _stage_import(request, section, view):
    upload = request.FILES.get("file")
    if not upload:
        raise ValueError("Choose an Excel or CSV file.")
    try:
        rows = _sheet_rows(upload)
    except ValueError:
        raise
    except Exception as exc:
        raise ValueError("That file could not be read. Use the sample columns, as .xlsx or .csv.") from exc
    if not rows:
        raise ValueError("The file has no data rows.")
    headers = list(rows[0].keys())
    request.session["kra_import_rows"] = [{str(key): "" if value is None else str(value) for key, value in row.items()} for row in rows]
    request.session["kra_import_headers"] = headers
    request.session["kra_import_map"] = _guess_map(headers)
    step = "review" if _map_complete(_guess_map(headers)) else "map"
    return _redirect(request, section, view, import_step=step, form=None)


def _commit_import(request, me):
    rows = request.session.get("kra_import_rows") or []
    headers = request.session.get("kra_import_headers") or []
    mapped = _mapped_rows(rows, headers, request.session.get("kra_import_map") or {})
    saved = 0
    employees = {person.employee_code.lower(): person for person in Employee.objects.all()}
    for row in mapped:
        title = (row.get("title") or "").strip()
        if not title:
            continue
        code = (row.get("employee_code") or "").strip().lstrip("#").lower()
        owner = employees.get(code) or me
        start, end, year = _dates_for_choice(row.get("timeframe") or "2026")
        _save_kra(owner, {
            "title": title,
            "kra_type": (row.get("kra_type") or "individual").strip().lower(),
            "timeframe_year": year,
            "start_date": start.isoformat(),
            "end_date": end.isoformat(),
            "start_value": row.get("start_value") or 0,
            "end_value": row.get("target_value") or 100,
            "include_in_reviews": "yes",
            "progress_type": "percentage",
            "direction": "increase",
        }, [{"title": (row.get("kpi") or title).strip(), "start": row.get("start_value") or 0, "target": row.get("target_value") or 100}])
        saved += 1
    return saved


def _mapped_rows(rows, headers, mapping):
    prepared = []
    for row in rows:
        item = {}
        for key, _label in IMPORT_FIELDS:
            header = mapping.get(key) or ""
            item[key] = row.get(header, "") if header else ""
        prepared.append(item)
    return prepared


def _guess_map(headers):
    folded = {header.lower().strip(): header for header in headers}
    aliases = {
        "employee_code": ["employee number", "employee code", "employee no"],
        "title": ["kra name", "kra title", "title", "what do you want to achieve"],
        "kra_type": ["kra type", "type"],
        "timeframe": ["time frame", "timeframe", "year"],
        "kpi": ["kpi title", "kpi"],
        "start_value": ["initial value", "start value"],
        "target_value": ["target value", "end value"],
    }
    mapping = {}
    for key, names in aliases.items():
        for name in names:
            if name in folded:
                mapping[key] = folded[name]
                break
    return mapping


def _map_complete(mapping):
    return all(mapping.get(key) for key, _label in IMPORT_FIELDS[:2])


def _people(me, scope):
    active = Employee.objects.exclude(employment_status=Employee.Status.EXITED).select_related("department", "designation", "location", "manager")
    if scope == "all":
        return active.order_by("first_name", "last_name")
    direct_ids = list(active.filter(manager=me).values_list("id", flat=True))
    if scope == "direct":
        return active.filter(id__in=direct_ids).order_by("first_name", "last_name")
    seen = set(direct_ids)
    frontier = list(direct_ids)
    while frontier:
        more = list(active.filter(manager_id__in=frontier).values_list("id", flat=True))
        frontier = [item for item in more if item not in seen]
        seen.update(frontier)
    return active.filter(id__in=seen).order_by("first_name", "last_name")


def _goals_in(frame):
    _code, start, end = frame
    return Goal.objects.exclude(status=Goal.Status.CANCELLED).filter(start_date__lte=end, due_date__gte=start)


def _frame(code):
    for item in FRAMES:
        if item[0] == code:
            return item
    return FRAMES[0]


def _frame_label(frame):
    code, start, end = frame
    return f"{code} ({start.day} {start.strftime('%b')} - {end.day} {end.strftime('%b')})"


def _dates_for_choice(label):
    text = str(label or "2026").strip().upper().replace(" ", "")
    if text.startswith("H1"):
        year = int(text.split("-")[-1]) if "-" in text else 2026
        return date(year, 1, 1), date(year, 6, 30), year
    if text.startswith("H2"):
        year = int(text.split("-")[-1]) if "-" in text else 2026
        return date(year, 7, 1), date(year, 12, 31), year
    digits = "".join(ch for ch in text if ch.isdigit())
    year = int(digits[:4]) if len(digits) >= 4 else 2026
    return date(year, 1, 1), date(year, 12, 31), year


def _band(goal):
    if goal.status == Goal.Status.COMPLETED or goal.progress_percent >= 100:
        return "closed"
    if goal.progress_percent <= 0:
        return "not_started"
    if goal.progress_percent < 40:
        return "at_risk"
    if goal.progress_percent < 70:
        return "needs_attention"
    return "on_track"


def _kpi_band(kpi):
    target = float(kpi.target_value or 0)
    current = float(kpi.current_value or 0)
    if target <= 0:
        return "not_started"
    ratio = current / target * 100
    if ratio >= 100:
        return "closed"
    if ratio <= 0:
        return "not_started"
    if ratio < 40:
        return "at_risk"
    if ratio < 70:
        return "needs_attention"
    return "on_track"


def _worker(person):
    return {"full_time": "Permanent", "part_time": "Part time", "contract": "Contract", "intern": "Intern"}.get(person.employment_type, person.get_employment_type_display())


def _parse_date(value, default):
    if not value:
        return default
    try:
        return date.fromisoformat(str(value)[:10])
    except ValueError:
        return default


def _open_panel(request, import_step):
    if import_step:
        return "import"
    if request.GET.get("form") == "meet":
        return "meet"
    if request.GET.get("form") == "template":
        return "template"
    if request.GET.get("form") == "skill" or request.GET.get("skill_for"):
        return "skill"
    if request.GET.get("form") == "action":
        return "action"
    if request.GET.get("form") == "1":
        return "kra"
    return ""


def _href(section, view, **extra):
    url = reverse({"kras": "performance:kras", "meetings": "performance:meetings", "salary": "performance:salary", "competencies": "performance:competencies"}[section])
    params = {"view": view}
    params.update({key: value for key, value in extra.items() if value})
    return f"{url}?{'&'.join(f'{key}={value}' for key, value in params.items())}"


def _redirect(request, section, view, **extra):
    params = {"view": view, "frame": request.GET.get("frame") or request.POST.get("frame") or "H2-2026", "scope": request.GET.get("scope") or "direct"}
    for key in ("q", "pane", "chip", "from", "to", "status", "group"):
        if request.GET.get(key):
            params[key] = request.GET.get(key)
    for key, value in extra.items():
        if value:
            params[key if key != "import_step" else "import"] = value
    url = reverse({"kras": "performance:kras", "meetings": "performance:meetings", "salary": "performance:salary", "competencies": "performance:competencies"}[section])
    return redirect(f"{url}?{'&'.join(f'{key}={value}' for key, value in params.items())}")


def _template_csv():
    response = HttpResponse(content_type="text/csv")
    response["Content-Disposition"] = 'attachment; filename="kra-kpi-template.csv"'
    writer = csv.writer(response)
    writer.writerow(["Employee Number", "KRA Name", "KRA Type", "Time frame", "KPI Title", "Initial Value", "Target Value"])
    writer.writerow(["TIF004", "Improve customer satisfaction", "individual", "H2-2026", "CSAT above 90", "0", "100"])
    return response
