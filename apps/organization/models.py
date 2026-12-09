from django.db import models

from apps.core.models import TimeStamped


class Company(TimeStamped):
    name = models.CharField(max_length=160)
    code = models.SlugField(max_length=40, unique=True, null=True, blank=True)
    legal_name = models.CharField(max_length=200)
    is_active = models.BooleanField(default=True)
    cin = models.CharField(max_length=21, blank=True)
    pan = models.CharField(max_length=10, blank=True)
    tan = models.CharField(max_length=10, blank=True)
    gstin = models.CharField(max_length=15, blank=True)
    email = models.EmailField(blank=True)
    phone = models.CharField(max_length=20, blank=True)
    website = models.URLField(blank=True)
    address_line1 = models.CharField(max_length=200, blank=True)
    address_line2 = models.CharField(max_length=200, blank=True)
    city = models.CharField(max_length=80, blank=True)
    state = models.CharField(max_length=80, blank=True)
    postal_code = models.CharField(max_length=12, blank=True)
    country = models.CharField(max_length=80, default="India")
    fiscal_year_start_month = models.PositiveSmallIntegerField(default=4)
    founded_on = models.DateField(null=True, blank=True)

    def __str__(self):
        return self.name


class BusinessUnit(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.CharField(max_length=16)
    head_name = models.CharField(max_length=120, blank=True)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_business_unit_code")]

    def __str__(self):
        return self.name


class Department(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.CharField(max_length=16)
    business_unit = models.ForeignKey(BusinessUnit, on_delete=models.PROTECT, related_name="departments")
    parent = models.ForeignKey("self", null=True, blank=True, on_delete=models.SET_NULL, related_name="children")

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_department_code")]

    def __str__(self):
        return self.name


class Designation(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    band = models.CharField(max_length=20, blank=True)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_designation_name")]

    def __str__(self):
        return self.name


class Location(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.CharField(max_length=16)
    city = models.CharField(max_length=80)
    state = models.CharField(max_length=80)
    country = models.CharField(max_length=80, default="India")
    timezone = models.CharField(max_length=40, default="Asia/Kolkata")
    address = models.CharField(max_length=240, blank=True)
    is_headquarters = models.BooleanField(default=False)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_location_code")]

    def __str__(self):
        return self.name


class CostCenter(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.CharField(max_length=16)

    class Meta:
        ordering = ["code"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_cost_center_code")]

    def __str__(self):
        return f"{self.code} · {self.name}"


class HolidayCalendar(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    location = models.ForeignKey(Location, null=True, blank=True, on_delete=models.SET_NULL, related_name="calendars")
    year = models.PositiveSmallIntegerField()

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["company", "name", "year"], name="uniq_holiday_calendar_year")
        ]

    def __str__(self):
        return f"{self.name} {self.year}"


class EmailTemplate(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    code = models.SlugField(max_length=40)
    name = models.CharField(max_length=80)
    subject = models.CharField(max_length=160)
    body = models.TextField()

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_email_template_code")]

    def __str__(self):
        return self.name


class EmailLog(TimeStamped):
    template = models.ForeignKey(EmailTemplate, null=True, blank=True, on_delete=models.SET_NULL, related_name="logs")
    code = models.SlugField(max_length=40)
    to_email = models.EmailField(blank=True)
    subject = models.CharField(max_length=160)
    body = models.TextField()

    class Meta:
        ordering = ["-created_at"]


class Holiday(TimeStamped):
    calendar = models.ForeignKey(HolidayCalendar, on_delete=models.CASCADE, related_name="holidays")
    name = models.CharField(max_length=120)
    holiday_date = models.DateField()
    is_optional = models.BooleanField(default=False)

    class Meta:
        ordering = ["holiday_date"]
        constraints = [
            models.UniqueConstraint(fields=["calendar", "holiday_date", "name"], name="uniq_holiday")
        ]

    def __str__(self):
        return self.name


class Shift(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    code = models.CharField(max_length=16)
    start_time = models.TimeField()
    end_time = models.TimeField()
    break_minutes = models.PositiveSmallIntegerField(default=60)
    grace_minutes = models.PositiveSmallIntegerField(default=10)
    is_night = models.BooleanField(default=False)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "code"], name="uniq_shift_code")]

    def __str__(self):
        return self.name


class WeeklyOffPattern(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_weekly_off_name")]

    def __str__(self):
        return self.name


class WeeklyOffDay(models.Model):
    pattern = models.ForeignKey(WeeklyOffPattern, on_delete=models.CASCADE, related_name="days")
    weekday = models.PositiveSmallIntegerField()

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["pattern", "weekday"], name="uniq_weekly_off_day")
        ]


class PenalizationPolicy(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    late_grace_minutes = models.PositiveSmallIntegerField(default=10)
    late_incidents_before_lop = models.PositiveSmallIntegerField(default=3)
    lop_days = models.DecimalField(max_digits=4, decimal_places=2, default=0.5)
    is_default = models.BooleanField(default=False)

    def __str__(self):
        return self.name


class OvertimePolicy(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)
    multiplier = models.DecimalField(max_digits=4, decimal_places=2, default=1.5)
    minimum_minutes = models.PositiveSmallIntegerField(default=30)
    is_default = models.BooleanField(default=False)

    def __str__(self):
        return self.name


class CaptureSetting(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    web_clock_enabled = models.BooleanField(default=True)
    remote_clock_enabled = models.BooleanField(default=True)
    require_remote_note = models.BooleanField(default=True)
    allow_partial_day = models.BooleanField(default=True)

    class Meta:
        verbose_name = "Attendance capture setting"


class CompanyDocument(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    title = models.CharField(max_length=160)
    category = models.CharField(max_length=60)
    description = models.TextField(blank=True)
    file = models.FileField(upload_to="company_docs/", blank=True)
    published_on = models.DateField()
    expires_on = models.DateField(null=True, blank=True)
    size_bytes = models.PositiveIntegerField(default=0)

    class Meta:
        ordering = ["title"]

    def __str__(self):
        return self.title

    @property
    def size_label(self):
        size = self.size_bytes
        if self.file:
            try:
                size = self.file.size
            except OSError:
                size = self.size_bytes
        if size >= 1024 * 1024:
            return f"{size / (1024 * 1024):.2f} MB"
        if size >= 1024:
            return f"{size / 1024:.2f} KB"
        return f"{size} B" if size else "—"
