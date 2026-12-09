from django.db import models

from apps.core.models import TimeStamped


class LeaveType(TimeStamped):
    class Eligibility(models.TextChoices):
        ALL = "all", "Everyone"
        FEMALE = "female", "Women only"
        MALE = "male", "Men only"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.SlugField(max_length=20)
    is_paid = models.BooleanField(default=True)
    annual_quota = models.DecimalField(max_digits=5, decimal_places=2, default=0)
    color = models.CharField(max_length=7, default="#c4552a")
    allow_half_day = models.BooleanField(default=True)
    requires_approval = models.BooleanField(default=True)
    policy_summary = models.TextField(blank=True)
    eligible_gender = models.CharField(max_length=20, choices=Eligibility.choices, default=Eligibility.ALL)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_leave_type_code")]

    def __str__(self):
        return self.name


class LeaveBalance(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="leave_balances")
    leave_type = models.ForeignKey(LeaveType, on_delete=models.CASCADE, related_name="balances")
    year = models.PositiveSmallIntegerField()
    opening = models.DecimalField(max_digits=6, decimal_places=2, default=0)
    accrued = models.DecimalField(max_digits=6, decimal_places=2, default=0)
    used = models.DecimalField(max_digits=6, decimal_places=2, default=0)
    pending = models.DecimalField(max_digits=6, decimal_places=2, default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["employee", "leave_type", "year"], name="uniq_leave_balance")
        ]

    @property
    def available(self):
        return self.opening + self.accrued - self.used - self.pending


class LeaveRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        CANCELLED = "cancelled", "Cancelled"

    class Session(models.TextChoices):
        FULL = "full", "Full day"
        FIRST = "first", "First half"
        SECOND = "second", "Second half"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="leave_requests")
    leave_type = models.ForeignKey(LeaveType, on_delete=models.PROTECT, related_name="requests")
    start_date = models.DateField()
    end_date = models.DateField()
    days = models.DecimalField(max_digits=5, decimal_places=2)
    session = models.CharField(max_length=10, choices=Session.choices, default=Session.FULL)
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="leave_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-start_date"]


class LeaveNotify(models.Model):
    leave_request = models.ForeignKey(LeaveRequest, on_delete=models.CASCADE, related_name="notified")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="leave_notifications")

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["leave_request", "employee"], name="uniq_leave_notify")
        ]


class LeaveEncashment(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="leave_encashments")
    leave_type = models.ForeignKey(LeaveType, on_delete=models.PROTECT, related_name="encashments")
    days = models.DecimalField(max_digits=5, decimal_places=2)
    note = models.CharField(max_length=240, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="encashment_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]


class CompOffCredit(TimeStamped):
    class Status(models.TextChoices):
        AVAILABLE = "available", "Available"
        USED = "used", "Used"
        EXPIRED = "expired", "Expired"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="comp_off_credits")
    worked_date = models.DateField()
    days = models.DecimalField(max_digits=4, decimal_places=2, default=1)
    expires_on = models.DateField()
    reason = models.CharField(max_length=200)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.AVAILABLE)
