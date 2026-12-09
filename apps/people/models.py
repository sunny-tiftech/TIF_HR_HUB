from django.conf import settings
from django.db import models

from apps.core.models import TimeStamped


class DocumentType(models.Model):
    code = models.SlugField(max_length=40, unique=True)
    name = models.CharField(max_length=80)
    folder = models.CharField(max_length=80, default="Identity")
    is_mandatory = models.BooleanField(default=False)
    requires_expiry = models.BooleanField(default=False)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["folder", "sort_order", "name"]

    def __str__(self):
        return self.name


class Employee(TimeStamped):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        PROBATION = "probation", "Probation"
        NOTICE = "notice", "Notice"
        EXITED = "exited", "Exited"

    class Kind(models.TextChoices):
        FULL_TIME = "full_time", "Full time"
        PART_TIME = "part_time", "Part time"
        CONTRACT = "contract", "Contract"
        INTERN = "intern", "Intern"

    class Gender(models.TextChoices):
        FEMALE = "female", "Female"
        MALE = "male", "Male"
        NON_BINARY = "non_binary", "Non-binary"
        UNDISCLOSED = "undisclosed", "Prefer not to say"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="employees")
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="employee")
    employee_code = models.CharField(max_length=16)
    first_name = models.CharField(max_length=80)
    middle_name = models.CharField(max_length=80, blank=True)
    last_name = models.CharField(max_length=80)
    work_email = models.EmailField(unique=True)
    personal_email = models.EmailField(blank=True)
    phone = models.CharField(max_length=20, blank=True)
    gender = models.CharField(max_length=20, choices=Gender.choices, default=Gender.UNDISCLOSED)
    date_of_birth = models.DateField(null=True, blank=True)
    date_of_joining = models.DateField()
    date_of_exit = models.DateField(null=True, blank=True)
    probation_end = models.DateField(null=True, blank=True)
    employment_status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    employment_type = models.CharField(max_length=20, choices=Kind.choices, default=Kind.FULL_TIME)
    department = models.ForeignKey("organization.Department", on_delete=models.PROTECT, related_name="employees")
    designation = models.ForeignKey("organization.Designation", on_delete=models.PROTECT, related_name="employees")
    location = models.ForeignKey("organization.Location", on_delete=models.PROTECT, related_name="employees")
    business_unit = models.ForeignKey("organization.BusinessUnit", on_delete=models.PROTECT, related_name="employees")
    cost_center = models.ForeignKey("organization.CostCenter", on_delete=models.PROTECT, related_name="employees")
    manager = models.ForeignKey("self", null=True, blank=True, on_delete=models.SET_NULL, related_name="direct_reports")
    notice_days = models.PositiveSmallIntegerField(default=30)
    penalization_policy = models.ForeignKey(
        "organization.PenalizationPolicy", null=True, blank=True, on_delete=models.SET_NULL, related_name="employees"
    )

    class Meta:
        ordering = ["employee_code"]
        constraints = [models.UniqueConstraint(fields=["company", "employee_code"], name="uniq_employee_code")]

    def __str__(self):
        return f"{self.employee_code} {self.full_name}"

    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}".strip()


class EmployeePersonal(TimeStamped):
    class Marital(models.TextChoices):
        SINGLE = "single", "Single"
        MARRIED = "married", "Married"
        OTHER = "other", "Other"

    employee = models.OneToOneField(Employee, on_delete=models.CASCADE, related_name="personal")
    father_name = models.CharField(max_length=120, blank=True)
    blood_group = models.CharField(max_length=8, blank=True)
    marital_status = models.CharField(max_length=20, choices=Marital.choices, blank=True)
    nationality = models.CharField(max_length=60, default="Indian")
    pan_number = models.CharField(max_length=10, blank=True)
    aadhaar_last4 = models.CharField(max_length=4, blank=True)
    uan = models.CharField(max_length=12, blank=True)
    summary = models.TextField(blank=True)
    skills = models.CharField(max_length=400, blank=True)
    marriage_date = models.DateField(null=True, blank=True)
    physically_handicapped = models.BooleanField(default=False)


class EmployeeEducation(TimeStamped):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="education")
    branch = models.CharField(max_length=120, blank=True)
    degree = models.CharField(max_length=160)
    university = models.CharField(max_length=160, blank=True)
    score = models.CharField(max_length=20, blank=True)
    started_on = models.DateField(null=True, blank=True)
    completed_on = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ["-completed_on", "-started_on"]


class EmployeeExperience(TimeStamped):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="experience")
    company = models.CharField(max_length=160)
    title = models.CharField(max_length=160, blank=True)
    started_on = models.DateField(null=True, blank=True)
    ended_on = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ["-started_on", "-id"]


class EmployeeAddress(TimeStamped):
    class Kind(models.TextChoices):
        CURRENT = "current", "Current"
        PERMANENT = "permanent", "Permanent"

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="addresses")
    kind = models.CharField(max_length=20, choices=Kind.choices)
    line1 = models.CharField(max_length=200)
    line2 = models.CharField(max_length=200, blank=True)
    city = models.CharField(max_length=80)
    state = models.CharField(max_length=80)
    postal_code = models.CharField(max_length=12)
    country = models.CharField(max_length=80, default="India")

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "kind"], name="uniq_employee_address_kind")]


class EmployeeBank(TimeStamped):
    class AccountType(models.TextChoices):
        SAVINGS = "savings", "Savings"
        CURRENT = "current", "Current"

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="bank_accounts")
    bank_name = models.CharField(max_length=120)
    account_number = models.CharField(max_length=30)
    ifsc = models.CharField(max_length=11)
    account_type = models.CharField(max_length=20, choices=AccountType.choices, default=AccountType.SAVINGS)
    is_primary = models.BooleanField(default=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["employee", "account_number"], name="uniq_employee_account")
        ]


class EmergencyContact(TimeStamped):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="emergency_contacts")
    name = models.CharField(max_length=120)
    relation = models.CharField(max_length=40)
    phone = models.CharField(max_length=20)
    is_primary = models.BooleanField(default=True)


class EmployeeDocument(TimeStamped):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="documents")
    document_type = models.ForeignKey(DocumentType, on_delete=models.PROTECT, related_name="documents")
    title = models.CharField(max_length=160)
    file = models.FileField(upload_to="employee_docs/", blank=True)
    issued_on = models.DateField(null=True, blank=True)
    expires_on = models.DateField(null=True, blank=True)
    identifier = models.CharField(max_length=60, blank=True)


class JobHistory(TimeStamped):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="job_history")
    designation = models.ForeignKey("organization.Designation", on_delete=models.PROTECT)
    department = models.ForeignKey("organization.Department", on_delete=models.PROTECT)
    effective_from = models.DateField()
    effective_to = models.DateField(null=True, blank=True)
    note = models.CharField(max_length=200, blank=True)

    class Meta:
        ordering = ["-effective_from"]


class Resignation(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        WITHDRAWN = "withdrawn", "Withdrawn"
        COMPLETED = "completed", "Completed"

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="resignations")
    submitted_on = models.DateField()
    requested_last_day = models.DateField()
    approved_last_day = models.DateField(null=True, blank=True)
    reason = models.TextField()
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(
        Employee, null=True, blank=True, on_delete=models.SET_NULL, related_name="exit_approvals"
    )
    decision_note = models.CharField(max_length=240, blank=True)

    class Meta:
        ordering = ["-submitted_on"]


class ExitTask(models.Model):
    resignation = models.ForeignKey(Resignation, on_delete=models.CASCADE, related_name="tasks")
    title = models.CharField(max_length=160)
    owner = models.ForeignKey(Employee, null=True, blank=True, on_delete=models.SET_NULL, related_name="exit_tasks")
    is_done = models.BooleanField(default=False)
    due_on = models.DateField(null=True, blank=True)


class WelcomeAnswer(TimeStamped):
    class Prompt(models.TextChoices):
        ABOUT = "about", "About"
        SKILL = "skill", "If you could learn to do anything instantly, what skill would you choose?"
        INTERESTS = "interests", "My interests and hobbies"

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="welcome_answers")
    code = models.CharField(max_length=20, choices=Prompt.choices)
    body = models.TextField()

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "code"], name="uniq_welcome_answer")]


class ProfileChangeRequest(TimeStamped):
    class Status(models.TextChoices):
        PENDING = "pending", "Pending"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"

    class Field(models.TextChoices):
        PHONE = "phone", "Mobile number"
        PERSONAL_EMAIL = "personal_email", "Personal email"
        GENDER = "gender", "Gender"
        BLOOD_GROUP = "blood_group", "Blood group"
        MARITAL_STATUS = "marital_status", "Marital status"
        FATHER_NAME = "father_name", "Father's name"

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="profile_changes")
    field = models.CharField(max_length=40, choices=Field.choices)
    old_value = models.CharField(max_length=200, blank=True)
    new_value = models.CharField(max_length=200)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approver = models.ForeignKey(Employee, null=True, blank=True, on_delete=models.SET_NULL, related_name="profile_decisions")
    decision_note = models.CharField(max_length=240, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]

    def shown(self, raw):
        if self.field == self.Field.GENDER:
            return dict(Employee.Gender.choices).get(raw, raw or "—") or "—"
        if self.field == self.Field.MARITAL_STATUS:
            return dict(EmployeePersonal.Marital.choices).get(raw, raw or "—") or "—"
        return raw or "—"

    @property
    def old_label(self):
        return self.shown(self.old_value)

    @property
    def new_label(self):
        return self.shown(self.new_value)

    def apply(self):
        if self.field in {self.Field.PHONE, self.Field.PERSONAL_EMAIL, self.Field.GENDER}:
            setattr(self.employee, self.field, self.new_value)
            self.employee.save(update_fields=[self.field, "updated_at"])
            return
        personal, _created = EmployeePersonal.objects.get_or_create(employee=self.employee)
        setattr(personal, self.field, self.new_value)
        personal.save(update_fields=[self.field, "updated_at"])


class OnboardingTask(models.Model):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, related_name="onboarding_tasks")
    title = models.CharField(max_length=160)
    due_on = models.DateField(null=True, blank=True)
    is_done = models.BooleanField(default=False)
    owner = models.ForeignKey(
        Employee, null=True, blank=True, on_delete=models.SET_NULL, related_name="onboarding_owned"
    )
    reminded_on = models.DateField(null=True, blank=True)
    escalated_on = models.DateField(null=True, blank=True)
