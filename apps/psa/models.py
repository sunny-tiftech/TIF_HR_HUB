from django.db import models

from apps.core.models import TimeStamped


class Client(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=120)
    code = models.CharField(max_length=16)
    contact_name = models.CharField(max_length=120, blank=True)
    contact_email = models.EmailField(blank=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_client_code")]

    def __str__(self):
        return self.name


class Project(TimeStamped):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        ON_HOLD = "on_hold", "On hold"
        CLOSED = "closed", "Closed"

    client = models.ForeignKey(Client, on_delete=models.PROTECT, related_name="projects")
    name = models.CharField(max_length=140)
    code = models.CharField(max_length=16, unique=True)
    manager = models.ForeignKey("people.Employee", on_delete=models.PROTECT, related_name="projects_managed")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    start_date = models.DateField()
    end_date = models.DateField(null=True, blank=True)

    def __str__(self):
        return self.name


class ProjectMember(models.Model):
    project = models.ForeignKey(Project, on_delete=models.CASCADE, related_name="members")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="project_memberships")
    role_name = models.CharField(max_length=60, default="Contributor")

    class Meta:
        constraints = [models.UniqueConstraint(fields=["project", "employee"], name="uniq_project_member")]


class Timesheet(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="timesheets")
    week_start = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.DRAFT)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="timesheet_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "week_start"], name="uniq_timesheet_week")]
        ordering = ["-week_start"]

    @property
    def total_hours(self):
        return sum((entry.hours for entry in self.entries.all()), 0)


class TimesheetEntry(models.Model):
    timesheet = models.ForeignKey(Timesheet, on_delete=models.CASCADE, related_name="entries")
    project = models.ForeignKey(Project, on_delete=models.PROTECT, related_name="time_entries")
    work_date = models.DateField()
    hours = models.DecimalField(max_digits=4, decimal_places=2)
    note = models.CharField(max_length=200, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["timesheet", "project", "work_date"], name="uniq_timesheet_entry")
        ]
