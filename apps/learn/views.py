from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.core.access import current_employee
from apps.core.present import plain, render_module, status
from apps.learn.models import Course, Enrollment


@login_required
def catalog(request):
    rows = [{"cells": [plain(c.title, reverse("learn:course", args=[c.pk])), plain(c.category.name), plain(c.get_level_display()), plain(f"{c.duration_hours} h"), plain(c.summary)]} for c in Course.objects.select_related("category")]
    return render_module(request, title="Course catalog", nav="learn", crumbs=["Learn", "Catalog"], columns=["Course", "Category", "Level", "Duration", "Summary"], rows=rows, intro="Courses people can be assigned or can start themselves.")


@login_required
def mine(request):
    employee = current_employee(request.user)
    rows = [{"cells": [plain(e.course.title, reverse("learn:course", args=[e.course_id])), plain(f"{e.progress_percent}%"), status(e.status), plain(e.completed_on or "—")]} for e in Enrollment.objects.filter(employee=employee).select_related("course")] if employee else []
    return render_module(request, title="My learning", nav="learn", crumbs=["Learn", "My learning"], columns=["Course", "Progress", "Status", "Completed"], rows=rows, intro="Courses assigned to you.", empty="Nothing is assigned yet. Open the catalog and enrol.")


@login_required
def course(request, pk):
    item = get_object_or_404(Course.objects.select_related("category"), pk=pk)
    employee = current_employee(request.user)
    enrollment = Enrollment.objects.filter(course=item, employee=employee).first() if employee else None
    if request.method == "POST" and employee:
        enrollment, _ = Enrollment.objects.get_or_create(course=item, employee=employee)
        if request.POST.get("op") == "complete":
            enrollment.status = Enrollment.Status.COMPLETED
            enrollment.progress_percent = 100
            enrollment.completed_on = timezone.localdate()
        else:
            enrollment.status = Enrollment.Status.IN_PROGRESS
            enrollment.progress_percent = min(100, enrollment.progress_percent + 25)
            if enrollment.progress_percent == 100:
                enrollment.status = Enrollment.Status.COMPLETED
                enrollment.completed_on = timezone.localdate()
        enrollment.save()
        messages.success(request, "Learning progress saved.")
        return redirect("learn:course", pk=pk)
    return render(request, "learn/course.html", {"page_title": item.title, "course": item, "enrollment": enrollment, "crumbs": ["Learn", item.title]})
