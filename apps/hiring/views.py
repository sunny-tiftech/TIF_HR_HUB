from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.validators import validate_email
from django.core.exceptions import ValidationError
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import has_perm, require
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.hiring.models import Candidate, Interview, JobOpening, Offer, PipelineStage


@login_required
def overview(request):
    require(request, "hire.view")
    jobs = JobOpening.objects.select_related("department", "location").order_by("title")
    selected = jobs.filter(pk=request.GET.get("job") or 0).first()
    people = Candidate.objects.filter(in_talent_pool=False)
    shown = jobs
    if selected:
        people = people.filter(job=selected)
        shown = jobs.filter(pk=selected.pk)
    stats = [
        {"label": "Open jobs", "value": shown.filter(status=JobOpening.Status.OPEN).count()},
        {"label": "Total active candidates", "value": people.exclude(stage__is_terminal=True).count()},
    ]
    stats.extend(
        {"label": stage.name, "value": people.filter(stage=stage).count()}
        for stage in PipelineStage.objects.order_by("sort_order")
    )
    rows = [{"cells": [plain(job.title, reverse("hiring:job", args=[job.pk])), plain(job.department.name), plain(job.location.name), plain(job.openings), plain(job.candidates.filter(in_talent_pool=False).count()), status(job.status)]} for job in shown]
    return render_module(
        request,
        title="Hiring",
        nav="hire",
        crumbs=["Hire", "Overview"],
        columns=["Job", "Department", "Location", "Openings", "Candidates", "Status"],
        rows=rows,
        stats=stats,
        filters=[{"name": "job", "label": "Job", "selected": str(selected.pk) if selected else "", "options": [(job.pk, job.title) for job in jobs]}],
        intro="Stage counts for every job, or for the job you select.",
        actions=[{"label": "Candidates", "href": reverse("hiring:candidates")}],
    )


@login_required
def jobs(request):
    require(request, "hire.view")
    if request.method == "POST":
        from apps.organization.models import Department, Location
        from apps.core.access import current_employee

        JobOpening.objects.create(
            title=request.POST.get("title"),
            department=Department.objects.get(pk=request.POST.get("department")),
            location=Location.objects.get(pk=request.POST.get("location")),
            hiring_manager=current_employee(request.user),
            description=request.POST.get("description", ""),
            openings=request.POST.get("openings") or 1,
        )
        messages.success(request, "Job opened.")
        return redirect("hiring:jobs")
    rows = [{"cells": [plain(job.title, reverse("hiring:job", args=[job.pk])), plain(job.department.name), plain(job.hiring_manager.full_name), plain(job.get_employment_type_display()), plain(job.openings), status(job.status)]} for job in JobOpening.objects.select_related("department", "hiring_manager")]
    return render_module(request, title="Jobs", nav="hire", crumbs=["Hire", "Jobs"], columns=["Title", "Department", "Hiring manager", "Type", "Openings", "Status"], rows=rows, intro="Roles currently being hired for.", actions=[{"label": "New job", "href": reverse("hiring:job_new")}])


@login_required
def job_new(request):
    require(request, "hire.manage")
    from apps.organization.models import Department, Location

    return render(request, "ui/form.html", {"page_title": "New job", "crumbs": ["Hire", "Jobs"], "submit_label": "Open job", "cancel_href": reverse("hiring:jobs"), "post_to": reverse("hiring:jobs"), "manual": True, "fields": [
        {"name": "title", "label": "Title"},
        {"name": "department", "label": "Department", "options": [(d.pk, d.name) for d in Department.objects.all()]},
        {"name": "location", "label": "Location", "options": [(l.pk, l.name) for l in Location.objects.all()]},
        {"name": "openings", "label": "Openings", "value": "1"},
        {"name": "description", "label": "Description", "textarea": True},
    ]})


@login_required
def job_detail(request, pk):
    require(request, "hire.view")
    job = get_object_or_404(JobOpening.objects.select_related("department", "location", "hiring_manager"), pk=pk)
    actions = [{"label": "Add candidate", "href": f"{reverse('hiring:candidate_new')}?job={job.pk}"}] if request.user.is_superuser or has_perm(request.user, "hire.manage") else []
    return render(request, "hiring/job.html", {
        "page_title": job.title,
        "job": job,
        "candidates": job.candidates.select_related("stage"),
        "stages": PipelineStage.objects.order_by("sort_order"),
        "crumbs": ["Hire", job.title],
        "header_actions": actions,
    })


@login_required
def candidates(request):
    require(request, "hire.view")
    stages = list(PipelineStage.objects.all())
    people = Candidate.objects.filter(in_talent_pool=False).select_related("job", "stage")
    columns = [{"stage": stage, "people": [c for c in people if c.stage_id == stage.id]} for stage in stages]
    actions = [{"label": "Add candidate", "href": reverse("hiring:candidate_new")}] if request.user.is_superuser or has_perm(request.user, "hire.manage") else []
    return render(request, "hiring/board.html", {
        "page_title": "Candidates",
        "intro": "People in process for an open job. Add a candidate against a job, then move them through the stages.",
        "columns": columns,
        "crumbs": ["Hire", "Candidates"],
        "header_actions": actions,
    })


def _phone_digits(value):
    return "".join(ch for ch in (value or "") if ch.isdigit())


def _phone_key(value):
    digits = _phone_digits(value)
    if len(digits) > 10:
        return digits[-10:]
    return digits


def _candidate_fields(jobs, stages, values):
    return [
        {"name": "job", "label": "Job", "required": True, "value": values.get("job", ""), "options": [(job.pk, job.title) for job in jobs]},
        {"name": "full_name", "label": "Name", "required": True, "value": values.get("full_name", ""), "placeholder": "Full name"},
        {"name": "email", "label": "Email", "type": "email", "value": values.get("email", ""), "help": "Name is required. Give an email or a phone number."},
        {"name": "phone", "label": "Phone", "value": values.get("phone", ""), "pattern": r"[0-9+\s()-]{8,20}", "title": "Use digits, for example 9811110001", "placeholder": "9811110001"},
        {"name": "source", "label": "Source", "value": values.get("source", "LinkedIn"), "options": [(name, name) for name in ("LinkedIn", "Referral", "Naukri", "Careers page", "Other")]},
        {"name": "current_company", "label": "Current company", "value": values.get("current_company", "")},
        {"name": "experience_years", "label": "Experience in years", "type": "number", "required": True, "min": "0", "max": "50", "step": "0.1", "value": values.get("experience_years", "0"), "help": "0 to 50 years."},
        {"name": "notice_days", "label": "Notice period in days", "type": "number", "required": True, "min": "0", "max": "180", "step": "1", "value": values.get("notice_days", "30"), "help": "0 to 180 days."},
        {"name": "stage", "label": "Stage", "required": True, "value": values.get("stage", ""), "options": [(stage.pk, stage.name) for stage in stages]},
        {"name": "resume", "label": "Resume", "type": "file", "accept": ".pdf,.doc,.docx,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document", "help": "Optional. PDF or Word, up to 5 MB."},
    ]


def _candidate_page(request, jobs, stages, values):
    return render(request, "ui/form.html", {
        "page_title": "Add candidate",
        "crumbs": ["Hire", "Candidates", "New"],
        "intro": "Add a person against an open job. They show on the candidate board and on that job.",
        "submit_label": "Add candidate",
        "cancel_href": reverse("hiring:candidates"),
        "manual": True,
        "multipart": True,
        "fields": _candidate_fields(jobs, stages, values),
    })


@login_required
def candidate_new(request):
    require(request, "hire.manage")
    jobs = JobOpening.objects.filter(status=JobOpening.Status.OPEN).order_by("title")
    stages = PipelineStage.objects.order_by("sort_order")
    sourced = stages.filter(code="sourced").first()
    if request.method != "POST":
        return _candidate_page(request, jobs, stages, {
            "job": request.GET.get("job") or "",
            "source": "LinkedIn",
            "experience_years": "0",
            "notice_days": "30",
            "stage": sourced.pk if sourced else "",
        })

    posted = request.POST
    values = {
        "job": posted.get("job") or "",
        "full_name": (posted.get("full_name") or "").strip(),
        "email": (posted.get("email") or "").strip(),
        "phone": (posted.get("phone") or "").strip(),
        "source": posted.get("source") or "Other",
        "current_company": (posted.get("current_company") or "").strip(),
        "experience_years": posted.get("experience_years") if posted.get("experience_years") not in (None, "") else "0",
        "notice_days": posted.get("notice_days") if posted.get("notice_days") not in (None, "") else "30",
        "stage": posted.get("stage") or "",
    }
    name = values["full_name"]
    email = values["email"]
    phone = values["phone"]
    digits = _phone_digits(phone)
    job = jobs.filter(pk=values["job"]).first()
    stage = stages.filter(pk=values["stage"]).first()
    problems = []
    if not name:
        problems.append("Name is required.")
    if job is None:
        problems.append("Choose an open job.")
    if stage is None:
        problems.append("Choose a stage.")
    if email:
        try:
            validate_email(email)
        except ValidationError:
            problems.append("That email address is not valid.")
    phone_bad = bool(phone) and (len(digits) < 8 or len(digits) > 15 or any(ch not in "0123456789+-() " for ch in phone))
    if phone_bad:
        problems.append("Phone needs 8 to 15 digits. “abc” is not a phone number.")
    elif not email and len(digits) < 8:
        problems.append("Give an email or a phone number.")
    if job and email and Candidate.objects.filter(job=job, email__iexact=email).exists():
        problems.append("That email is already on this job.")
    if job and len(digits) >= 8:
        key = _phone_key(phone)
        taken = any(_phone_key(row) == key for row in Candidate.objects.filter(job=job).exclude(phone="").values_list("phone", flat=True))
        if taken:
            problems.append("That phone number is already on this job.")
    try:
        experience = round(float(values["experience_years"]), 1)
    except ValueError:
        experience = None
        problems.append("Experience has to be a number from 0 to 50.")
    if experience is not None and (experience < 0 or experience > 50):
        problems.append("Experience has to be between 0 and 50 years.")
    try:
        notice = int(values["notice_days"])
    except ValueError:
        notice = None
        problems.append("Notice period has to be a whole number from 0 to 180.")
    if notice is not None and (notice < 0 or notice > 180):
        problems.append("Notice period has to be between 0 and 180 days.")
    resume = request.FILES.get("resume")
    if resume:
        suffix = resume.name.rsplit(".", 1)[-1].lower() if "." in resume.name else ""
        if suffix not in {"pdf", "doc", "docx"}:
            problems.append("Resume has to be a PDF or Word file.")
        elif resume.size > 5 * 1024 * 1024:
            problems.append("Resume has to be 5 MB or smaller.")
    if problems:
        for problem in problems:
            messages.error(request, problem)
        return _candidate_page(request, jobs, stages, values)

    Candidate.objects.create(
        job=job,
        stage=stage,
        full_name=name[:120],
        email=email[:254],
        phone=phone[:20],
        source=(values["source"] or "Other")[:60],
        current_company=values["current_company"][:120],
        experience_years=experience,
        notice_days=notice,
        resume=resume,
    )
    messages.success(request, f"{name} added to {job.title}.")
    return redirect("hiring:candidates")


@login_required
def move(request, pk):
    require(request, "hire.manage")
    candidate = get_object_or_404(Candidate, pk=pk)
    if request.method == "POST":
        candidate.stage = get_object_or_404(PipelineStage, pk=request.POST.get("stage"))
        candidate.save(update_fields=["stage", "updated_at"])
        messages.success(request, f"{candidate.full_name} moved to {candidate.stage.name}.")
    return redirect(request.POST.get("next") or "hiring:candidates")


@login_required
def interviews(request):
    require(request, "hire.view")
    rows = [{"cells": [plain(i.candidate.full_name), plain(i.round_name), plain(i.interviewer.full_name), plain(timezone.localtime(i.scheduled_at).strftime("%d %b %Y %H:%M")), plain(i.get_mode_display()), plain(i.score or "—"), status(i.status)]} for i in Interview.objects.select_related("candidate", "interviewer")]
    return render_module(request, title="Interviews", nav="hire", crumbs=["Hire", "Interviews"], columns=["Candidate", "Round", "Interviewer", "When", "Mode", "Score", "Status"], rows=rows, intro="Scheduled and completed interviews.")


@login_required
def offers(request):
    require(request, "hire.view")
    rows = [{"cells": [plain(o.candidate.full_name), plain(o.candidate.job.title if o.candidate.job else "—"), plain(inr(o.annual_ctc)), plain(dmy(o.joining_date)), status(o.status)]} for o in Offer.objects.select_related("candidate", "candidate__job")]
    return render_module(request, title="Offers", nav="hire", crumbs=["Hire", "Offers"], columns=["Candidate", "Job", "CTC", "Joining", "Status"], rows=rows, intro="Offers raised from the pipeline.")


@login_required
def offer_action(request, pk):
    require(request, "hire.manage")
    offer = get_object_or_404(Offer, pk=pk)
    if request.method == "POST":
        offer.status = request.POST.get("status", offer.status)
        if offer.status == "released":
            offer.offered_on = timezone.localdate()
        offer.save()
        messages.success(request, "Offer updated.")
    return redirect("hiring:offers")


@login_required
def pool(request):
    require(request, "hire.view")
    rows = [{"cells": [plain(c.full_name), plain(c.email), plain(c.source), plain(c.experience_years), plain(c.current_company or "—")]} for c in Candidate.objects.filter(in_talent_pool=True)]
    return render_module(request, title="Talent pool", nav="hire", crumbs=["Hire", "Talent pool"], columns=["Name", "Email", "Source", "Experience", "Company"], rows=rows, intro="People worth calling when a role opens. They are not attached to a live job.")
