import io

from django.db import models
from django.utils.safestring import mark_safe

from apps.core.models import TimeStamped


class AssetCategory(models.Model):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_asset_category_name")]

    def __str__(self):
        return self.name


class AssetType(TimeStamped):
    category = models.ForeignKey(AssetCategory, on_delete=models.CASCADE, related_name="types")
    name = models.CharField(max_length=80)
    description = models.CharField(max_length=240, blank=True)
    requestable = models.BooleanField(default=False)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["category", "name"], name="uniq_asset_type_name")]

    def __str__(self):
        return self.name


class AssetConditionOption(TimeStamped):
    name = models.CharField(max_length=40, unique=True)
    description = models.CharField(max_length=240, blank=True)

    class Meta:
        ordering = ["name"]


class AssetUnavailableReason(TimeStamped):
    name = models.CharField(max_length=40, unique=True)
    description = models.CharField(max_length=240, blank=True)

    class Meta:
        ordering = ["name"]


class AssetIdSeries(TimeStamped):
    title = models.CharField(max_length=80)
    prefix = models.CharField(max_length=12, blank=True)
    suffix = models.CharField(max_length=12, blank=True)
    digits = models.PositiveSmallIntegerField(default=4)
    next_number = models.PositiveIntegerField(default=1)
    is_active = models.BooleanField(default=True)

    class Meta:
        ordering = ["title"]

    def preview(self):
        return f"{self.prefix}{str(self.next_number).zfill(self.digits)}{self.suffix}"


class Asset(TimeStamped):
    class Status(models.TextChoices):
        IN_STOCK = "in_stock", "Available"
        ASSIGNED = "assigned", "Assigned"
        REPAIR = "repair", "In repair"
        UNAVAILABLE = "unavailable", "Not available"
        RETIRED = "retired", "Retired"

    class Condition(models.TextChoices):
        EXCELLENT = "excellent", "Excellent"
        GOOD = "good", "Good"
        FAIR = "fair", "Fair"
        POOR = "poor", "Poor"
        NEW = "new", "New"

    tag = models.CharField(max_length=20, unique=True)
    name = models.CharField(max_length=120)
    category = models.ForeignKey(AssetCategory, on_delete=models.PROTECT, related_name="assets")
    asset_type = models.ForeignKey(AssetType, null=True, blank=True, on_delete=models.SET_NULL, related_name="assets")
    location = models.ForeignKey("organization.Location", null=True, blank=True, on_delete=models.SET_NULL, related_name="assets")
    unavailable_reason = models.ForeignKey(AssetUnavailableReason, null=True, blank=True, on_delete=models.SET_NULL, related_name="assets")
    serial_number = models.CharField(max_length=60, blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.IN_STOCK)
    condition = models.CharField(max_length=20, choices=Condition.choices, default=Condition.GOOD)
    purchase_date = models.DateField(null=True, blank=True)
    warranty_expires = models.DateField(null=True, blank=True)
    value = models.DecimalField(max_digits=12, decimal_places=2, default=0)

    class Meta:
        ordering = ["tag"]

    def __str__(self):
        return f"{self.tag} {self.name}"

    def qr_svg(self):
        import segno

        buffer = io.BytesIO()
        segno.make(self.tag, error="m").save(buffer, kind="svg", scale=3, border=1, xmldecl=False)
        return mark_safe(buffer.getvalue().decode())


class AssetAssignment(TimeStamped):
    asset = models.ForeignKey(Asset, on_delete=models.CASCADE, related_name="assignments")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="asset_assignments")
    assigned_on = models.DateField()
    returned_on = models.DateField(null=True, blank=True)
    acknowledged_on = models.DateField(null=True, blank=True)
    notes = models.CharField(max_length=200, blank=True)


class AssetDamageCharge(TimeStamped):
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="asset_damage_charges")
    asset = models.ForeignKey(Asset, on_delete=models.CASCADE, related_name="damage_charges")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    note = models.CharField(max_length=200)
    charged_on = models.DateField()

    class Meta:
        ordering = ["-charged_on"]


class AssetRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="asset_requests")
    category = models.ForeignKey(AssetCategory, on_delete=models.PROTECT, related_name="requests")
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
