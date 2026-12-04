from datetime import timedelta

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db.models import Count
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone
from django.utils.http import url_has_allowed_host_and_scheme

from apps.core.access import current_employee
from apps.core.present import plain, render_module, status
from apps.engage.models import Badge, Poll, PollOption, PollVote, Post, PostComment, PostReaction, Praise, Survey, SurveyAnswer, SurveyQuestion, SurveyResponse
from apps.people.models import Employee


def _safe_next(request):
    target = request.POST.get("next") or ""
    if target and url_has_allowed_host_and_scheme(target, allowed_hosts={request.get_host()}):
        return target
    return reverse("engage:wall")


@login_required
def wall(request):
    me = current_employee(request.user)
    if request.method == "POST" and me:
        kind = request.POST.get("kind")
        if kind == "post":
            body = request.POST.get("body", "").strip()
            if body:
                Post.objects.create(author=me, body=body)
                messages.success(request, "Posted to the wall.")
            else:
                messages.error(request, "Write something before posting.")
        elif kind == "poll":
            _save_poll(request, me)
        elif kind == "praise":
            recipient = Employee.objects.filter(pk=request.POST.get("recipient")).exclude(employment_status="exited").first()
            message = request.POST.get("message", "").strip()
            if recipient and message:
                Praise.objects.create(author=me, recipient=recipient, badge_id=request.POST.get("badge") or None, message=message)
                messages.success(request, "Praise shared.")
            else:
                messages.error(request, "Choose a person and write the praise.")
        elif kind == "comment":
            body = request.POST.get("body", "").strip()
            if body:
                PostComment.objects.create(post_id=request.POST.get("post"), author=me, body=body)
        elif kind == "react":
            PostReaction.objects.update_or_create(post_id=request.POST.get("post"), employee=me, defaults={"kind": request.POST.get("reaction", "like")})
        return redirect(_safe_next(request))
    return render(request, "engage/wall.html", {
        "page_title": "Wall",
        "feed": build_feed(me),
        "crumbs": ["Engage", "Wall"],
        "me": me,
        **composer_context(),
    })


def build_feed(employee, limit=None):
    items = []
    for post in Post.objects.select_related("author").prefetch_related("comments__author", "reactions"):
        counts = {"like": 0, "celebrate": 0, "support": 0}
        mine = None
        for reaction in post.reactions.all():
            counts[reaction.kind] = counts.get(reaction.kind, 0) + 1
            if employee and reaction.employee_id == employee.id:
                mine = reaction.kind
        items.append({"kind": "post", "at": post.created_at, "post": post, "counts": counts, "mine": mine})
    for poll in Poll.objects.select_related("author").prefetch_related("options__votes", "votes"):
        total = poll.votes.count()
        options = []
        mine = None
        if employee:
            vote = poll.votes.filter(employee=employee).first()
            mine = vote.option_id if vote else None
        for option in poll.options.all():
            count = option.votes.count()
            options.append({"id": option.pk, "label": option.label, "count": count, "pct": int(count * 100 / total) if total else 0})
        active = poll.closes_on >= timezone.localdate()
        items.append({"kind": "poll", "at": poll.created_at, "poll": poll, "options": options, "total": total, "mine": mine, "active": active})
    for praise in Praise.objects.select_related("author", "recipient", "badge"):
        items.append({"kind": "praise", "at": praise.created_at, "praise": praise})
    items.sort(key=lambda item: (0 if item.get("active") else 1, -item["at"].timestamp()))
    return items[:limit] if limit else items


def _save_poll(request, me):
    question = request.POST.get("question", "").strip()
    options = [item.strip() for item in request.POST.getlist("option") if item.strip()]
    closes = request.POST.get("closes_on")
    if question and len(options) >= 2 and closes:
        poll = Poll.objects.create(author=me, question=question[:200], closes_on=closes)
        for index, label in enumerate(options):
            PollOption.objects.create(poll=poll, label=label[:120], sort_order=index)
        messages.success(request, "Poll posted.")
        return True
    messages.error(request, "A poll needs a question, two options, and a closing date.")
    return False


def composer_context():
    today = timezone.localdate()
    return {
        "colleagues": Employee.objects.exclude(employment_status="exited").select_related("department").order_by("first_name", "last_name"),
        "badges": Badge.objects.order_by("name"),
        "poll_closes": today + timedelta(days=7),
    }


@login_required
def polls(request):
    me = current_employee(request.user)
    if request.method == "POST" and me:
        if request.POST.get("kind") == "poll":
            _save_poll(request, me)
            return redirect("engage:polls")
        option = get_object_or_404(PollOption, pk=request.POST.get("option"))
        if option.poll.closes_on < timezone.localdate():
            messages.error(request, "This poll is closed.")
            return redirect("engage:polls")
        PollVote.objects.update_or_create(poll=option.poll, employee=me, defaults={"option": option})
        messages.success(request, "Vote saved.")
        return redirect(_safe_next(request) if request.POST.get("next") else "engage:polls")
    items = []
    for poll in Poll.objects.prefetch_related("options__votes", "votes"):
        total = poll.votes.count()
        options = []
        for option in poll.options.all():
            count = option.votes.count()
            options.append({"id": option.pk, "label": option.label, "count": count, "pct": int(count * 100 / total) if total else 0})
        mine = None
        if me:
            vote = poll.votes.filter(employee=me).first()
            mine = vote.option_id if vote else None
        items.append({"poll": poll, "options": options, "total": total, "mine": mine})
    return render(request, "engage/polls.html", {"page_title": "Polls", "items": items, "crumbs": ["Engage", "Polls"], **composer_context()})


@login_required
def praise(request):
    if request.method == "POST":
        me = current_employee(request.user)
        Praise.objects.create(author=me, recipient=Employee.objects.get(pk=request.POST.get("recipient")), badge_id=request.POST.get("badge") or None, message=request.POST.get("message", ""))
        messages.success(request, "Praise shared.")
        return redirect("engage:praise")
    rows = [{"cells": [plain(p.author.full_name), plain(p.recipient.full_name), plain(p.badge.name if p.badge else "—"), plain(p.message)]} for p in Praise.objects.select_related("author", "recipient", "badge")]
    return render_module(request, title="Praise", nav="engage", crumbs=["Engage", "Praise"], columns=["From", "To", "Badge", "Message"], rows=rows, intro="Public recognition. Badges are a catalogue, not a free-text tag.", actions=[{"label": "Give praise", "href": reverse("engage:praise_new")}])


@login_required
def praise_new(request):
    return render(request, "ui/form.html", {"page_title": "Give praise", "crumbs": ["Engage", "Praise"], "submit_label": "Share", "cancel_href": reverse("engage:praise"), "post_to": reverse("engage:praise"), "manual": True, "fields": [
        {"name": "recipient", "label": "Who", "options": [(e.pk, e.full_name) for e in Employee.objects.exclude(employment_status="exited")]},
        {"name": "badge", "label": "Badge", "options": [(b.pk, b.name) for b in Badge.objects.all()]},
        {"name": "message", "label": "Message", "textarea": True},
    ]})


@login_required
def surveys(request):
    rows = []
    for survey in Survey.objects.annotate(replies=Count("responses")):
        rows.append({"cells": [plain(survey.title, reverse("engage:survey", args=[survey.pk])), plain(survey.closes_on), plain(survey.replies), status(survey.status)]})
    return render_module(request, title="Surveys", nav="engage", crumbs=["Engage", "Surveys"], columns=["Survey", "Closes", "Responses", "Status"], rows=rows, intro="Pulse surveys. Each response stores an answer per question.")


@login_required
def survey_detail(request, pk):
    survey = get_object_or_404(Survey.objects.prefetch_related("questions"), pk=pk)
    me = current_employee(request.user)
    if request.method == "POST" and me and survey.status == "open":
        response, _ = SurveyResponse.objects.get_or_create(survey=survey, employee=me)
        for question in survey.questions.all():
            score = request.POST.get(f"q{question.pk}") or 0
            SurveyAnswer.objects.update_or_create(response=response, question=question, defaults={"score": score, "comment": request.POST.get(f"c{question.pk}", "")})
        messages.success(request, "Thanks, your response is in.")
        return redirect("engage:survey", pk=pk)
    answered = SurveyResponse.objects.filter(survey=survey, employee=me).exists() if me else False
    return render(request, "engage/survey.html", {"page_title": survey.title, "survey": survey, "answered": answered, "crumbs": ["Engage", survey.title]})
