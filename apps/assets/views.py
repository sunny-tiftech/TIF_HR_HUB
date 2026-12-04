from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import get_object_or_404, redirect
from django.urls import reverse
from django.utils import timezone

from apps.assets.models import Asset, AssetAssignment, AssetRequest
from apps.assets.org_views import workspace
from apps.core.access import current_employee, has_perm
from apps.core.http import safe_next
from apps.people.models import Employee


def _tab(name):
    return redirect(f"{reverse('assets:register')}?tab={name}")


@login_required
def register(request):
    return workspace(request, home="assets")


@login_required
def assignments(request):
    if request.method == "POST" and has_perm(request.user, "assets.manage"):
        asset = get_object_or_404(Asset, pk=request.POST.get("asset"))
        employee = get_object_or_404(Employee, pk=request.POST.get("employee"))
        AssetAssignment.objects.create(asset=asset, employee=employee, assigned_on=timezone.localdate(), notes=request.POST.get("notes", ""))
        asset.status = Asset.Status.ASSIGNED
        asset.save(update_fields=["status", "updated_at"])
        messages.success(request, f"{asset.tag} assigned to {employee.full_name}.")
    return _tab("assigned")


@login_required
def categories(request):
    return _tab("categories")


@login_required
def requests(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee and request.POST.get("op") == "request":
        AssetRequest.objects.create(employee=employee, category_id=request.POST.get("category"), reason=request.POST.get("reason", ""))
        messages.success(request, "Asset request sent.")
    return _tab("requests")


@login_required
def request_new(request):
    if request.method == "POST":
        return requests(request)
    return _tab("requests")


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
