from django.db import models

from apps.core.models import TimeStamped


class CourseCategory(models.Model):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    name = models.CharField(max_length=80)

    class Meta:
        ordering = ["name"]
        constraints = [models.UniqueConstraint(fields=["company", "name"], name="uniq_course_category_name")]

    def __str__(self):
        return self.name


class Course(TimeStamped):
    class Level(models.TextChoices):
        INTRO = "intro", "Intro"
        CORE = "core", "Core"
        ADVANCED = "advanced", "Advanced"

    category = models.ForeignKey(CourseCategory, on_delete=models.PROTECT, related_name="courses")
    title = models.CharField(max_length=160)
    summary = models.TextField()
    duration_hours = models.DecimalField(max_digits=5, decimal_places=1)
    level = models.CharField(max_length=20, choices=Level.choices, default=Level.CORE)

    def __str__(self):
        return self.title


class Enrollment(TimeStamped):
    class Status(models.TextChoices):
        ASSIGNED = "assigned", "Assigned"
        IN_PROGRESS = "in_progress", "In progress"
        COMPLETED = "completed", "Completed"

    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="enrollments")
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name="enrollments")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ASSIGNED)
    progress_percent = models.PositiveSmallIntegerField(default=0)
    completed_on = models.DateField(null=True, blank=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["employee", "course"], name="uniq_enrollment")]
