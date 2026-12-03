from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.shortcuts import redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import current_employee, require
from apps.core.money import dmy
from apps.core.present import plain, render_module, status
from apps.performance.models import (
    CareerPath,
    EmployeeSkill,
    Feedback,
    Goal,
    GrowthPlan,
    OneOnOne,
    PerformancePlan,
    Review,
    ReviewCycle,
    Skill,
)


@login_required
def overview(request):
    require(request, "performance.view")
    stats = [
        {"label": "Active goals", "value": Goal.objects.filter(status=Goal.Status.ACTIVE).count()},
        {"label": "Open cycles", "value": ReviewCycle.objects.filter(status=ReviewCycle.Status.ACTIVE).count()},
        {"label": "Plans in progress", "value": PerformancePlan.objects.filter(status="in_progress").count()},
        {"label": "Meetings scheduled", "value": OneOnOne.objects.filter(status="scheduled").count()},
    ]
    rows = [{"cells": [plain(g.employee.full_name), plain(g.title), plain(f"{g.progress_percent}%"), plain(dmy(g.due_date)), status(g.status)]} for g in Goal.objects.filter(status="active").select_related("employee")[:12]]
    return render_module(request, title="Performance", nav="performance", crumbs=["Performance", "Overview"], columns=["Employee", "Goal", "Progress", "Due", "Status"], rows=rows, stats=stats, intro="Goals, reviews, and development in one place.")


@login_required
def goals(request):
    require(request, "performance.view")
    if request.method == "POST":
        me = current_employee(request.user)
        Goal.objects.create(
            employee=me,
            title=request.POST.get("title", "Untitled goal"),
            description=request.POST.get("description", ""),
            metric=request.POST.get("metric", ""),
            start_date=timezone.localdate(),
            due_date=request.POST.get("due_date") or timezone.localdate(),
            weight=request.POST.get("weight") or 0,
        )
        messages.success(request, "Goal added.")
        return redirect("performance:goals")
    rows = [{"cells": [plain(g.employee.full_name), plain(g.title), plain(g.metric or "—"), plain(f"{g.progress_percent}%"), plain(g.weight), plain(dmy(g.due_date)), status(g.status)]} for g in Goal.objects.select_related("employee")]
    return render_module(request, title="Goals", nav="performance", crumbs=["Performance", "Goals"], columns=["Employee", "Goal", "Metric", "Progress", "Weight", "Due", "Status"], rows=rows, intro="Objectives and the progress recorded against them.", actions=[{"label": "Add goal", "href": reverse("performance:goal_new")}])


@login_required
def goal_new(request):
    require(request, "performance.view")
    from django.shortcuts import render as render_page

    return render_page(request, "ui/form.html", {"page_title": "New goal", "crumbs": ["Performance", "Goals"], "submit_label": "Save goal", "cancel_href": reverse("performance:goals"), "manual": True, "post_to": reverse("performance:goals"), "fields": [
        {"name": "title", "label": "Goal"},
        {"name": "metric", "label": "How you'll measure it"},
        {"name": "due_date", "label": "Due", "type": "date"},
        {"name": "description", "label": "Description", "textarea": True},
    ]})


@login_required
def cycles(request):
    require(request, "performance.view")
    rows = [{"cells": [plain(c.name), plain(dmy(c.start_date)), plain(dmy(c.end_date)), plain(c.reviews.count()), status(c.status)]} for c in ReviewCycle.objects.all()]
    return render_module(request, title="Review cycles", nav="performance", crumbs=["Performance", "Cycles"], columns=["Cycle", "Starts", "Ends", "Reviews", "Status"], rows=rows, intro="Review windows. Questions sit on the cycle; answers sit on each review.")


@login_required
def reviews(request):
    require(request, "performance.view")
    rows = [{"cells": [plain(r.employee.full_name), plain(r.cycle.name), plain(r.reviewer.full_name if r.reviewer else "—"), plain(r.self_rating or "—"), plain(r.manager_rating or "—"), plain(r.potential_rating or "—"), status(r.status)]} for r in Review.objects.select_related("employee", "cycle", "reviewer")]
    return render_module(request, title="Reviews", nav="performance", crumbs=["Performance", "Reviews"], columns=["Employee", "Cycle", "Reviewer", "Self", "Manager", "Potential", "Status"], rows=rows, intro="Self rating, manager rating, and potential are separate columns.")


@login_required
def feedback(request):
    require(request, "performance.view")
    if request.method == "POST":
        from apps.people.models import Employee

        me = current_employee(request.user)
        Feedback.objects.create(author=me, recipient=Employee.objects.get(pk=request.POST.get("recipient")), body=request.POST.get("body", ""), is_internal_note=bool(request.POST.get("internal")))
        messages.success(request, "Feedback saved.")
        return redirect("performance:feedback")
    rows = [{"cells": [plain(f.author.full_name), plain(f.recipient.full_name), plain(f.body), status("internal" if f.is_internal_note else "shared"), plain(dmy(timezone.localtime(f.created_at).date()))]} for f in Feedback.objects.select_related("author", "recipient")]
    return render_module(request, title="Feedback", nav="performance", crumbs=["Performance", "Feedback"], columns=["From", "To", "Note", "Visibility", "When"], rows=rows, intro="Continuous feedback, including notes only a manager should see.")


@login_required
def meetings(request):
    require(request, "performance.view")
    rows = [{"cells": [plain(m.manager.full_name), plain(m.employee.full_name), plain(timezone.localtime(m.scheduled_at).strftime("%d %b %Y %H:%M")), plain(m.agenda), status(m.status)]} for m in OneOnOne.objects.select_related("manager", "employee")]
    return render_module(request, title="One-on-ones", nav="performance", crumbs=["Performance", "One-on-ones"], columns=["Manager", "Employee", "When", "Agenda", "Status"], rows=rows, intro="Scheduled conversations and the notes taken afterwards.")


@login_required
def plans(request):
    require(request, "performance.view")
    rows = []
    for plan in PerformancePlan.objects.select_related("employee", "owner").prefetch_related("tasks"):
        done = plan.tasks.filter(is_done=True).count()
        total = plan.tasks.count()
        rows.append({"cells": [plain(plan.employee.full_name), plain(plan.title), plain(plan.owner.full_name), plain(f"{done}/{total} tasks"), plain(dmy(plan.end_date)), status(plan.status)]})
    return render_module(request, title="Improvement plans", nav="performance", crumbs=["Performance", "Plans"], columns=["Employee", "Plan", "Owner", "Tasks", "Ends", "Status"], rows=rows, intro="Performance plans and the tasks inside them.")


@login_required
def skills(request):
    require(request, "performance.view")
    rows = [{"cells": [plain(item.employee.full_name), plain(item.skill.name), plain(item.skill.category), plain(f"{item.level}/5"), plain(dmy(item.assessed_on))]} for item in EmployeeSkill.objects.select_related("employee", "skill")]
    return render_module(request, title="Skills", nav="performance", crumbs=["Performance", "Skills"], columns=["Employee", "Skill", "Category", "Level", "Assessed"], rows=rows, intro=f"{Skill.objects.count()} skills in the catalogue.")


@login_required
def career(request):
    require(request, "performance.view")
    rows = []
    for path in CareerPath.objects.prefetch_related("levels"):
        ladder = " → ".join(level.name for level in path.levels.all())
        rows.append({"cells": [plain(path.name), plain(path.department.name if path.department else "—"), plain(ladder)]})
    return render_module(request, title="Career paths", nav="performance", crumbs=["Performance", "Career paths"], columns=["Path", "Department", "Ladder"], rows=rows, intro="Levels are ordered rows on the path, from the first rank upward.")


@login_required
def growth(request):
    require(request, "performance.view")
    rows = []
    for plan in GrowthPlan.objects.select_related("employee").prefetch_related("items"):
        rows.append({"cells": [plain(plan.employee.full_name), plain(plan.title), plain(plan.items.filter(is_done=True).count()), plain(plan.items.count()), plain(dmy(plan.end_date)), status(plan.status)]})
    return render_module(request, title="Growth plans", nav="performance", crumbs=["Performance", "Growth"], columns=["Employee", "Plan", "Done", "Items", "Ends", "Status"], rows=rows, intro="Development plans that are not corrective action.")
