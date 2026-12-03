from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect
from django.urls import reverse
from django.utils import timezone

from apps.assets.models import Asset, AssetAssignment, AssetCategory, AssetRequest
from apps.core.access import current_employee, has_perm, require
from apps.core.http import safe_next
from apps.core.money import dmy, inr
from apps.core.present import plain, render_module, status
from apps.people.models import Employee


@login_required
def register(request):
    require(request, "assets.view")
    rows = [{"cells": [plain(a.tag), plain(a.name), plain(a.category.name), plain(a.serial_number or "—"), plain(inr(a.value)), plain(a.get_condition_display()), status(a.status)]} for a in Asset.objects.select_related("category")]
    return render_module(request, title="Asset register", nav="assets", crumbs=["Assets", "Register"], columns=["Tag", "Name", "Category", "Serial", "Value", "Condition", "Status"], rows=rows, intro="Company assets, one row per device.")


@login_required
def assignments(request):
    require(request, "assets.view")
    if request.method == "POST" and has_perm(request.user, "assets.manage"):
        asset = get_object_or_404(Asset, pk=request.POST.get("asset"))
        employee = get_object_or_404(Employee, pk=request.POST.get("employee"))
        AssetAssignment.objects.create(asset=asset, employee=employee, assigned_on=timezone.localdate(), notes=request.POST.get("notes", ""))
        asset.status = Asset.Status.ASSIGNED
        asset.save(update_fields=["status", "updated_at"])
        messages.success(request, f"{asset.tag} assigned to {employee.full_name}.")
        return redirect("assets:assignments")
    rows = [{"cells": [plain(a.asset.tag), plain(a.asset.name), plain(a.employee.full_name), plain(dmy(a.assigned_on)), plain(dmy(a.returned_on) if a.returned_on else "With employee")]} for a in AssetAssignment.objects.select_related("asset", "employee")]
    return render_module(request, title="Assignments", nav="assets", crumbs=["Assets", "Assignments"], columns=["Tag", "Asset", "Employee", "Assigned", "Returned"], rows=rows, intro="Who holds which asset.")


@login_required
def categories(request):
    require(request, "assets.view")
    rows = [{"cells": [plain(c.name), plain(c.assets.count())]} for c in AssetCategory.objects.all()]
    return render_module(request, title="Asset categories", nav="assets", crumbs=["Assets", "Categories"], columns=["Category", "Assets"], rows=rows, intro="Laptop, monitor, access card, and the rest.")


@login_required
def requests(request):
    require(request, "assets.view")
    employee = current_employee(request.user)
    if request.method == "POST" and employee and request.POST.get("op") == "request":
        AssetRequest.objects.create(employee=employee, category_id=request.POST.get("category"), reason=request.POST.get("reason", ""))
        messages.success(request, "Asset request sent.")
        return redirect("assets:requests")
    qs = AssetRequest.objects.select_related("employee", "category")
    if not has_perm(request.user, "assets.manage"):
        qs = qs.filter(employee=employee)
    rows = [{"cells": [plain(r.employee.full_name), plain(r.category.name), plain(r.reason), status(r.status)]} for r in qs]
    return render_module(request, title="Asset requests", nav="assets", crumbs=["Assets", "Requests"], columns=["Employee", "Category", "Reason", "Status"], rows=rows, intro="Requests for something from the store.", actions=[{"label": "Request an asset", "href": reverse("assets:request_new")}])


@login_required
def request_new(request):
    return redirect("assets:requests") if False else __import__("django.shortcuts", fromlist=["render"]).render(request, "ui/form.html", {"page_title": "Request an asset", "post_to": reverse("assets:requests"), "manual": True, "submit_label": "Request", "cancel_href": reverse("assets:requests"), "fields": [
        {"name": "op", "label": "op", "value": "request", "hidden": True},
        {"name": "category", "label": "Category", "options": [(c.pk, c.name) for c in AssetCategory.objects.all()]},
        {"name": "reason", "label": "Why do you need it?", "textarea": True},
    ]})


@login_required
def decide(request, pk):
    item = get_object_or_404(AssetRequest, pk=pk)
    if not has_perm(request.user, "assets.manage"):
        raise PermissionDenied("Only the assets desk can decide this.")
    if request.method == "POST":
        item.status = "approved" if request.POST.get("action") == "approve" else "rejected"
        item.save(update_fields=["status", "updated_at"])
        messages.success(request, "Asset request updated.")
    return redirect(safe_next(request, reverse("portal:inbox")))
