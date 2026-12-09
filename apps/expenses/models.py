from django.db import models

from apps.core.models import TimeStamped


class ExpenseCategory(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.SlugField(max_length=30)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_expense_category_code")]

    def __str__(self):
        return self.name


class ExpensePolicy(TimeStamped):
    category = models.OneToOneField(ExpenseCategory, on_delete=models.CASCADE, related_name="policy")
    max_amount = models.DecimalField(max_digits=10, decimal_places=2)
    receipt_required = models.BooleanField(default=True)
    description = models.CharField(max_length=240, blank=True)


class ExpenseClaim(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        PAID = "paid", "Paid"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="expense_claims")
    title = models.CharField(max_length=140)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    pay_cycle = models.ForeignKey(
        "payroll.PayrollCycle", null=True, blank=True, on_delete=models.SET_NULL, related_name="expense_claims"
    )
    approver = models.ForeignKey(
        "people.Employee", null=True, blank=True, on_delete=models.SET_NULL, related_name="expense_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)
    submitted_on = models.DateField()

    class Meta:
        ordering = ["-submitted_on"]

    @property
    def total_amount(self):
        return sum((item.amount for item in self.items.all()), 0)


class ExpenseItem(models.Model):
    claim = models.ForeignKey(ExpenseClaim, on_delete=models.CASCADE, related_name="items")
    category = models.ForeignKey(ExpenseCategory, on_delete=models.PROTECT, related_name="items")
    spent_on = models.DateField()
    merchant = models.CharField(max_length=120)
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    note = models.CharField(max_length=200, blank=True)
    receipt = models.FileField(upload_to="receipts/", blank=True)


class AdvanceRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        SETTLED = "settled", "Settled"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="advances")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    reason = models.TextField()
    outstanding = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    needed_by = models.DateField()


class TravelRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    class Mode(models.TextChoices):
        FLIGHT = "flight", "Flight"
        TRAIN = "train", "Train"
        CAB = "cab", "Cab"
        OWN = "own", "Own vehicle"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="travel_requests")
    origin = models.CharField(max_length=80)
    destination = models.CharField(max_length=80)
    depart_on = models.DateField()
    return_on = models.DateField()
    mode = models.CharField(max_length=20, choices=Mode.choices)
    estimate = models.DecimalField(max_digits=12, decimal_places=2)
    purpose = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
