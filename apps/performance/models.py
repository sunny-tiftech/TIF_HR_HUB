from django.db import models

from apps.core.models import TimeStamped


class Goal(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        ACTIVE = "active", "Active"
        COMPLETED = "completed", "Completed"
        CANCELLED = "cancelled", "Cancelled"

    class Kind(models.TextChoices):
        INDIVIDUAL = "individual", "Individual"
        DEPARTMENT = "department", "Department"
        COMPANY = "company", "Company"

    class Progress(models.TextChoices):
        PERCENTAGE = "percentage", "Percentage"
        NUMBER = "number", "Number"
        COMPLETED = "completed", "Completed"

    class Direction(models.TextChoices):
        INCREASE = "increase", "Increase from"
        DECREASE = "decrease", "Decrease from"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="goals")
    parent = models.ForeignKey("self", null=True, blank=True, on_delete=models.SET_NULL, related_name="children")
    title = models.CharField(max_length=160)
    description = models.TextField(blank=True)
    metric = models.CharField(max_length=120, blank=True)
    start_date = models.DateField()
    due_date = models.DateField()
    progress_percent = models.PositiveSmallIntegerField(default=0)
    weight = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    kra_type = models.CharField(max_length=20, choices=Kind.choices, default=Kind.INDIVIDUAL)
    timeframe_year = models.PositiveSmallIntegerField(default=2026)
    include_in_reviews = models.BooleanField(default=True)
    progress_type = models.CharField(max_length=20, choices=Progress.choices, default=Progress.PERCENTAGE)
    start_value = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    end_value = models.DecimalField(max_digits=10, decimal_places=2, default=100)
    direction = models.CharField(max_length=20, choices=Direction.choices, default=Direction.INCREASE)
    auto_update = models.BooleanField(default=False)
    tags = models.CharField(max_length=200, blank=True)
    is_private = models.BooleanField(default=False)

    class Meta:
        ordering = ["due_date"]


class KeyResult(models.Model):
    goal = models.ForeignKey(Goal, on_delete=models.CASCADE, related_name="key_results")
    title = models.CharField(max_length=160)
    target_value = models.DecimalField(max_digits=10, decimal_places=2, default=100)
    current_value = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    unit = models.CharField(max_length=20, default="%")


class ReviewCycle(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        ACTIVE = "active", "Active"
        CALIBRATION = "calibration", "Calibration"
        RELEASED = "released", "Released"
        CLOSED = "closed", "Closed"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=120)
    start_date = models.DateField()
    end_date = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT)

    def __str__(self):
        return self.name


class ReviewQuestion(models.Model):
    class Who(models.TextChoices):
        SELF = "self", "Employee"
        MANAGER = "manager", "Manager"

    cycle = models.ForeignKey(ReviewCycle, on_delete=models.CASCADE, related_name="questions")
    prompt = models.CharField(max_length=240)
    who = models.CharField(max_length=20, choices=Who.choices)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order"]


class Review(TimeStamped):
    class Status(models.TextChoices):
        NOT_STARTED = "not_started", "Not started"
        SELF_DONE = "self_done", "Self review done"
        MANAGER_DONE = "manager_done", "Manager review done"
        RELEASED = "released", "Released"

    cycle = models.ForeignKey(ReviewCycle, on_delete=models.CASCADE, related_name="reviews")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="reviews")
    reviewer = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="reviews_given"
    )
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.NOT_STARTED)
    self_rating = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True)
    manager_rating = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True)
    potential_rating = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True)
    self_summary = models.TextField(blank=True)
    manager_summary = models.TextField(blank=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["cycle", "employee"], name="uniq_review")]


class ReviewAnswer(models.Model):
    review = models.ForeignKey(Review, on_delete=models.CASCADE, related_name="answers")
    question = models.ForeignKey(ReviewQuestion, on_delete=models.CASCADE, related_name="answers")
    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="review_answers")
    rating = models.DecimalField(max_digits=3, decimal_places=1, null=True, blank=True)
    comments = models.TextField(blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["review", "question", "author"], name="uniq_review_answer")
        ]


class Feedback(TimeStamped):
    class Kind(models.TextChoices):
        PRAISE = "praise", "Praise"
        FEEDBACK = "feedback", "Feedback"

    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="feedback_sent")
    recipient = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="feedback_received")
    body = models.TextField()
    kind = models.CharField(max_length=20, choices=Kind.choices, default=Kind.FEEDBACK)
    is_internal_note = models.BooleanField(default=False)


class AgendaTemplate(TimeStamped):
    title = models.CharField(max_length=140)
    body = models.TextField(blank=True)
    owner = models.ForeignKey("people.Employee", null=True, blank=True, on_delete=models.CASCADE, related_name="agenda_templates")


class MeetingAction(TimeStamped):
    class Status(models.TextChoices):
        OPEN = "open", "Open"
        DONE = "done", "Done"

    meeting = models.ForeignKey(
        "OneOnOne", null=True, blank=True, on_delete=models.SET_NULL, related_name="actions"
    )
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="meeting_actions")
    title = models.CharField(max_length=200)
    due_date = models.DateField(null=True, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.OPEN)

    class Meta:
        ordering = ["due_date", "title"]


class OneOnOne(TimeStamped):
    class Status(models.TextChoices):
        SCHEDULED = "scheduled", "Scheduled"
        DONE = "done", "Done"
        CANCELLED = "cancelled", "Cancelled"

    manager = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="one_on_ones_led")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="one_on_ones")
    scheduled_at = models.DateTimeField()
    agenda = models.TextField(blank=True)
    notes = models.TextField(blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.SCHEDULED)


class PerformancePlan(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        IN_PROGRESS = "in_progress", "In progress"
        COMPLETED = "completed", "Completed"
        CANCELLED = "cancelled", "Cancelled"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="performance_plans")
    owner = models.ForeignKey("people.Employee", on_delete=models.PROTECT, related_name="plans_owned")
    title = models.CharField(max_length=160)
    reason = models.TextField()
    start_date = models.DateField()
    end_date = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.IN_PROGRESS)


class PlanTask(models.Model):
    plan = models.ForeignKey(PerformancePlan, on_delete=models.CASCADE, related_name="tasks")
    title = models.CharField(max_length=200)
    due_date = models.DateField(null=True, blank=True)
    is_done = models.BooleanField(default=False)


class Skill(models.Model):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    category = models.CharField(max_length=60)

    class Meta:
        ordering = ["category", "name"]
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_skill_name")]


class CompetencyRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="competency_requests")
    skill = models.ForeignKey(Skill, on_delete=models.CASCADE, related_name="requests")
    requested_level = models.PositiveSmallIntegerField(default=1)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    reviewer = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="competency_reviews"
    )

    class Meta:
        ordering = ["-created_at"]


class EmployeeSkill(models.Model):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="skills")
    skill = models.ForeignKey(Skill, on_delete=models.CASCADE, related_name="employees")
    level = models.PositiveSmallIntegerField(default=1)
    assessed_on = models.DateField()

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "skill"], name="uniq_employee_skill")]


class CareerPath(TimeStamped):
    name = models.CharField(max_length=80, unique=True)
    department = models.ForeignKey(
        "organization.Department", null=True, blank=True, on_delete=models.SET_NULL, related_name="career_paths"
    )

    def __str__(self):
        return self.name


class CareerLevel(models.Model):
    path = models.ForeignKey(CareerPath, on_delete=models.CASCADE, related_name="levels")
    name = models.CharField(max_length=80)
    rank = models.PositiveSmallIntegerField()
    description = models.CharField(max_length=240, blank=True)

    class Meta:
        ordering = ["rank"]
        constraints = [models.UniqueConstraint(fields=["path", "rank"], name="uniq_career_rank")]


class GrowthPlan(TimeStamped):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        COMPLETED = "completed", "Completed"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="growth_plans")
    title = models.CharField(max_length=160)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    start_date = models.DateField()
    end_date = models.DateField()


class GrowthItem(models.Model):
    plan = models.ForeignKey(GrowthPlan, on_delete=models.CASCADE, related_name="items")
    title = models.CharField(max_length=200)
    due_date = models.DateField(null=True, blank=True)
    is_done = models.BooleanField(default=False)
