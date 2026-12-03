from django.db import models

from apps.core.models import TimeStamped


class ShiftAssignment(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="shift_assignments")
    shift = models.ForeignKey("organization.Shift", on_delete=models.PROTECT, related_name="assignments")
    weekly_off = models.ForeignKey("organization.WeeklyOffPattern", on_delete=models.PROTECT, related_name="assignments")
    effective_from = models.DateField()
    effective_to = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ["-effective_from"]


class AttendanceDay(TimeStamped):
    class Status(models.TextChoices):
        PRESENT = "present", "Present"
        ABSENT = "absent", "Absent"
        LEAVE = "leave", "Leave"
        HOLIDAY = "holiday", "Holiday"
        WEEK_OFF = "week_off", "Week off"
        WFH = "wfh", "Work from home"
        ON_DUTY = "on_duty", "On duty"
        HALF_DAY = "half_day", "Half day"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="attendance_days")
    work_date = models.DateField()
    status = models.CharField(max_length=20, choices=Status.choices)
    shift = models.ForeignKey("organization.Shift", null=True, blank=True, on_delete=models.SET_NULL)
    first_in = models.DateTimeField(null=True, blank=True)
    last_out = models.DateTimeField(null=True, blank=True)
    worked_minutes = models.PositiveIntegerField(null=True, blank=True)
    late_minutes = models.PositiveIntegerField(default=0)
    note = models.CharField(max_length=200, blank=True)

    class Meta:
        ordering = ["-work_date"]
        constraints = [
            models.UniqueConstraint(fields=["employee", "work_date"], name="uniq_attendance_day")
        ]


class AttendancePunch(TimeStamped):
    class Direction(models.TextChoices):
        IN = "in", "In"
        OUT = "out", "Out"

    class Source(models.TextChoices):
        WEB = "web", "Web"
        REMOTE = "remote", "Remote"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="punches")
    punched_at = models.DateTimeField()
    direction = models.CharField(max_length=8, choices=Direction.choices)
    source = models.CharField(max_length=12, choices=Source.choices, default=Source.WEB)
    note = models.CharField(max_length=200, blank=True)
    review_status = models.CharField(max_length=20, default="approved")

    class Meta:
        ordering = ["punched_at"]


class RegularizationRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="regularizations")
    work_date = models.DateField()
    requested_in = models.TimeField()
    requested_out = models.TimeField()
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="regularization_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)


class RemoteWorkRequest(TimeStamped):
    class Kind(models.TextChoices):
        WFH = "wfh", "Work from home"
        ON_DUTY = "on_duty", "On duty"

    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="remote_requests")
    kind = models.CharField(max_length=20, choices=Kind.choices)
    start_date = models.DateField()
    end_date = models.DateField()
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="remote_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)


class PartialDayRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="partial_days")
    work_date = models.DateField()
    from_time = models.TimeField()
    to_time = models.TimeField()
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="partial_day_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)


class OvertimeRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="overtime_requests")
    work_date = models.DateField()
    minutes = models.PositiveIntegerField()
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="overtime_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
