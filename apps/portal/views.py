import calendar
from datetime import timedelta

from django.contrib.auth.decorators import login_required
from django.core.exceptions import ObjectDoesNotExist
from django.db.models import Q
from django.shortcuts import redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.attendance.services import punches_on
from apps.core.access import current_employee
from apps.core.money import dmy
from apps.engage.views import build_feed, composer_context
from apps.leave.models import LeaveBalance, LeaveRequest
from apps.organization.models import Holiday
from apps.people.models import Employee, OnboardingTask, WelcomeAnswer
from apps.portal.inbox import inbox_cards

WELCOME_PROMPTS = [
    ("about", "About", "We would love to know more about yourself"),
    ("skill", "If you could learn to do anything instantly, what skill would you choose?", ""),
    ("interests", "My interests and hobbies", ""),
]


@login_required
def home(request):
    if request.user.is_superuser and not request.user.company_id:
        return redirect("organization:companies")
    me = current_employee(request.user)
    today = timezone.localdate()
    punches = []
    last_direction = "out"
    balances = []
    if me:
        punches = list(punches_on(me, today))
        if punches:
            last_direction = punches[-1].direction
        balances = []
        for balance in LeaveBalance.objects.filter(employee=me, year=today.year).select_related("leave_type"):
            quota = balance.leave_type.annual_quota or balance.opening
            available = balance.available
            percent = 0
            if quota and quota > 0:
                percent = max(0, min(100, int((available / quota) * 100)))
            balances.append({"row": balance, "quota": quota, "available": available, "percent": percent})
    on_leave = LeaveRequest.objects.filter(status=LeaveRequest.Status.APPROVED, start_date__lte=today, end_date__gte=today).select_related("employee", "leave_type")
    from apps.attendance.models import RemoteWorkRequest

    remote = RemoteWorkRequest.objects.filter(status="approved", start_date__lte=today, end_date__gte=today).select_related("employee")
    holidays = list(Holiday.objects.select_related("calendar").order_by("holiday_date"))
    holiday_start = 0
    for index, holiday in enumerate(holidays):
        if holiday.holiday_date >= today:
            holiday_start = index
            break
    birthdays, anniversaries, new_joinees = celebrations_for_month(today, ahead_only=True)
    feed = build_feed(me, limit=8)
    return render(request, "portal/home.html", {
        "page_title": "Home",
        "today": today,
        "punches": punches,
        "next_direction": "out" if last_direction == "in" else "in",
        "balances": balances,
        "on_leave": on_leave,
        "remote": remote,
        "holidays": holidays,
        "holiday_start": holiday_start,
        "birthdays": birthdays,
        "anniversaries": anniversaries,
        "new_joinees": new_joinees,
        "feed": feed,
        "crumbs": ["Home"],
        **composer_context(),
    })


@login_required
def celebrations(request):
    today = timezone.localdate()
    birthdays, anniversaries, new_joinees = celebrations_for_month(today)
    return render(request, "portal/celebrations.html", {
        "page_title": "Celebrations",
        "birthdays": birthdays,
        "anniversaries": anniversaries,
        "new_joinees": new_joinees,
        "month": calendar.month_name[today.month],
        "crumbs": ["Home", "Celebrations"],
    })


def celebrations_for_month(today, ahead_only=False):
    """Birthdays, anniversaries, and joinings in the current month. The home card can skip dates already passed."""
    active = Employee.objects.exclude(employment_status="exited").select_related("department", "designation")
    birthday_on = {"date_of_birth__month": today.month}
    anniversary_on = {"date_of_joining__month": today.month}
    joining_on = {"date_of_joining__year": today.year, "date_of_joining__month": today.month}
    if ahead_only:
        birthday_on["date_of_birth__day__gte"] = today.day
        anniversary_on["date_of_joining__day__gte"] = today.day
        joining_on["date_of_joining__day__gte"] = today.day
    birthdays = active.filter(**birthday_on).order_by("date_of_birth__day", "first_name")
    anniversaries = active.filter(**anniversary_on).exclude(date_of_joining__year=today.year).order_by("date_of_joining__day", "first_name")
    new_joinees = active.filter(**joining_on).order_by("date_of_joining", "first_name")
    return birthdays, anniversaries, new_joinees


def _profile_percent(employee):
    try:
        personal = employee.personal
    except ObjectDoesNotExist:
        personal = None
    checks = [
        bool(employee.phone),
        bool(employee.personal_email),
        bool(personal and personal.father_name),
        bool(personal and personal.pan_number),
        bool(personal and personal.blood_group),
        employee.addresses.exists(),
        employee.bank_accounts.exists(),
        employee.emergency_contacts.exists(),
        employee.documents.exists(),
    ]
    return int(sum(checks) * 100 / len(checks))


def _team_panel(employee):
    manager = employee.manager
    peers = []
    if manager:
        peers = list(manager.direct_reports.exclude(pk=employee.pk).exclude(employment_status="exited").select_related("designation")[:4])
    reports = list(employee.direct_reports.exclude(employment_status="exited").select_related("designation")[:4])
    partner = Employee.objects.filter(department__code="PPL").exclude(pk=employee.pk).select_related("designation").first() or manager
    return {"manager": manager, "peers": peers, "reports": reports, "partner": partner}


@login_required
def welcome(request):
    me = current_employee(request.user)
    if me and request.method == "POST":
        code = request.POST.get("prompt", "")
        body = (request.POST.get("body") or "").strip()
        allowed = {item[0] for item in WELCOME_PROMPTS}
        if code in allowed and body:
            WelcomeAnswer.objects.update_or_create(employee=me, code=code, defaults={"body": body})
        return redirect("portal:welcome")
    answers = {}
    tasks = []
    percent = 0
    team = {"manager": None, "peers": [], "reports": [], "partner": None}
    if me:
        answers = {row.code: row.body for row in me.welcome_answers.all()}
        today = timezone.localdate()
        tasks = []
        for task in OnboardingTask.objects.filter(employee=me).order_by("is_done", "due_on"):
            overdue = task.due_on and task.due_on < today and not task.is_done
            late_days = (today - task.due_on).days if overdue else 0
            tasks.append({"row": task, "overdue": overdue, "late_days": late_days})
        percent = _profile_percent(me)
        team = _team_panel(me)
    prompts = [{"code": code, "title": title, "hint": hint, "body": answers.get(code, "")} for code, title, hint in WELCOME_PROMPTS]
    filled = sum(1 for item in prompts if item["body"])
    done = sum(1 for item in tasks if item["row"].is_done)
    return render(request, "portal/welcome.html", {
        "page_title": "Welcome",
        "crumbs": ["Home", "Welcome"],
        "prompts": prompts,
        "filled": filled,
        "tasks": tasks,
        "done": done,
        "percent": percent,
        **team,
    })


@login_required
def support(request):
    me = current_employee(request.user)
    partner = None
    leader = None
    if me:
        panel = _team_panel(me)
        partner = panel["partner"] or panel["manager"]
        leader = Employee.objects.filter(designation__name__icontains="Chief Executive").select_related("designation").first()
    rows = [
        ("Level 1", "For any support or queries, kindly reach out to people@tiftechnologies.com."),
        ("Level 2", f"For account and payroll queries, reach your People partner{(' — ' + partner.full_name + ' · ' + partner.work_email + ' · ' + partner.phone) if partner else ''}."),
        ("Level 3", f"If you do not get a response within 24 hours, write to {(leader.work_email if leader else 'meera.iyer@tiftechnologies.com')} with your ticket id."),
    ]
    return render(request, "portal/support.html", {
        "page_title": "Support Info",
        "crumbs": ["Home", "Support Info"],
        "rows": rows,
    })


@login_required
def inbox(request):
    me = current_employee(request.user)
    tab = request.GET.get("tab", "all")
    cards = inbox_cards(request.user, me, tab)
    tabs = []
    for key, label in [("all", "All"), ("leave", "Leave"), ("attendance", "Attendance"), ("expenses", "Expenses"), ("timesheets", "Timesheets"), ("exits", "Exits"), ("assets", "Assets"), ("helpdesk", "Helpdesk")]:
        tabs.append({"label": label, "href": f"{reverse('portal:inbox')}?tab={key}", "active": tab == key})
    return render(request, "portal/inbox.html", {"page_title": "Inbox", "cards": cards, "tabs": tabs, "crumbs": ["Inbox"]})
