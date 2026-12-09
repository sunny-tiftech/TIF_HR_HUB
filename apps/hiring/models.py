from django.db import models

from apps.core.models import TimeStamped


class PipelineStage(models.Model):
    name = models.CharField(max_length=40, unique=True)
    code = models.SlugField(max_length=20, unique=True)
    sort_order = models.PositiveSmallIntegerField()
    is_terminal = models.BooleanField(default=False)

    class Meta:
        ordering = ["sort_order"]

    def __str__(self):
        return self.name


class JobOpening(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        OPEN = "open", "Open"
        ON_HOLD = "on_hold", "On hold"
        CLOSED = "closed", "Closed"

    class Kind(models.TextChoices):
        FULL_TIME = "full_time", "Full time"
        CONTRACT = "contract", "Contract"
        INTERN = "intern", "Intern"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    title = models.CharField(max_length=120)
    department = models.ForeignKey("organization.Department", on_delete=models.PROTECT, related_name="jobs")
    location = models.ForeignKey("organization.Location", on_delete=models.PROTECT, related_name="jobs")
    hiring_manager = models.ForeignKey("people.Employee", on_delete=models.PROTECT, related_name="jobs_owned")
    employment_type = models.CharField(max_length=20, choices=Kind.choices, default=Kind.FULL_TIME)
    openings = models.PositiveSmallIntegerField(default=1)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.OPEN)
    description = models.TextField()
    closes_on = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.title


class Candidate(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    job = models.ForeignKey(JobOpening, null=True, blank=True, on_delete=models.SET_NULL, related_name="candidates")
    stage = models.ForeignKey(PipelineStage, on_delete=models.PROTECT, related_name="candidates")
    full_name = models.CharField(max_length=120)
    email = models.EmailField()
    phone = models.CharField(max_length=20, blank=True)
    source = models.CharField(max_length=60)
    current_company = models.CharField(max_length=120, blank=True)
    experience_years = models.DecimalField(max_digits=4, decimal_places=1, default=0)
    notice_days = models.PositiveSmallIntegerField(default=30)
    in_talent_pool = models.BooleanField(default=False)
    resume = models.FileField(upload_to="resumes/", blank=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.full_name


class Interview(TimeStamped):
    class Mode(models.TextChoices):
        VIDEO = "video", "Video"
        PHONE = "phone", "Phone"
        ONSITE = "onsite", "On-site"

    class Status(models.TextChoices):
        SCHEDULED = "scheduled", "Scheduled"
        DONE = "done", "Done"
        CANCELLED = "cancelled", "Cancelled"

    candidate = models.ForeignKey(Candidate, on_delete=models.CASCADE, related_name="interviews")
    interviewer = models.ForeignKey("people.Employee", on_delete=models.PROTECT, related_name="interviews")
    round_name = models.CharField(max_length=80)
    scheduled_at = models.DateTimeField()
    mode = models.CharField(max_length=20, choices=Mode.choices, default=Mode.VIDEO)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.SCHEDULED)
    score = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True)
    feedback = models.TextField(blank=True)


class Offer(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PENDING = "pending", "Pending approval"
        RELEASED = "released", "Released"
        ACCEPTED = "accepted", "Accepted"
        DECLINED = "declined", "Declined"

    candidate = models.OneToOneField(Candidate, on_delete=models.CASCADE, related_name="offer")
    annual_ctc = models.DecimalField(max_digits=12, decimal_places=2)
    joining_date = models.DateField()
    offered_on = models.DateField(null=True, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT)
    note = models.CharField(max_length=240, blank=True)
