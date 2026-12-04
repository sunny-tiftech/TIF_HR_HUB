import csv
import io

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.db.models import Count, Q
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone

from apps.assets.models import (
    Asset,
    AssetAssignment,
    AssetCategory,
    AssetConditionOption,
    AssetIdSeries,
    AssetRequest,
    AssetType,
    AssetUnavailableReason,
)
from apps.core.access import data_scope, has_perm, require, visible_people
from apps.organization.models import Location
from apps.people.models import Employee

TABS = [
    ("summary", "Summary"),
    ("assigned", "Assigned assets"),
    ("requests", "Asset requests"),
    ("acknowledgement", "Asset acknowledgement"),
    ("list", "Asset list"),
    ("categories", "Asset categories & asset types"),
    ("reports", "Reports"),
    ("settings", "Settings"),
]
SETTING_TABS = [
    ("series", "Asset ID series"),
    ("unavailable", "Unavailable status"),
    ("conditions", "Asset conditions"),
    ("request-settings", "Asset request settings"),
]


def _next_tag():
    series = AssetIdSeries.objects.filter(is_active=True).first()
    if series is None:
        return f"AST-{Asset.objects.count() + 1001}"
    tag = series.preview()
    while Asset.objects.filter(tag=tag).exists():
        series.next_number += 1
        tag = series.preview()
    series.next_number += 1
    series.save(update_fields=["next_number", "updated_at"])
    return tag[:20]


def _assign(asset, employee, note=""):
    AssetAssignment.objects.create(asset=asset, employee=employee, assigned_on=timezone.localdate(), notes=note[:200])
    asset.status = Asset.Status.ASSIGNED
    asset.unavailable_reason = None
    asset.save(update_fields=["status", "unavailable_reason", "updated_at"])


@login_required
def labels(request):
    require(request, "assets.view")
    tag = (request.GET.get("tag") or "").strip()
    folder = request.GET.get("folder") or ""
    assets = Asset.objects.select_related("category").order_by("tag")
    if tag:
        assets = assets.filter(tag=tag)
    elif folder:
        assets = assets.filter(category_id=folder)
    from_assets = request.GET.get("from") == "assets"
    home = reverse("assets:register") if from_assets else reverse("people:org_assets")
    return render(request, "assets/labels.html", {
        "page_title": "Asset QR labels",
        "crumbs": ["Assets", "QR labels"] if from_assets else ["Org", "Assets", "QR labels"],
        "assets": assets[:200],
        "back": f"{home}?tab=list" + (f"&folder={folder}" if folder else ""),
    })


@login_required
def workspace(request, home="org"):
    require(request, "assets.view")
    tab = request.GET.get("tab") or "summary"
    if tab not in {key for key, _ in TABS}:
        tab = "summary"
    setting = request.GET.get("setting") or "series"
    if setting not in {key for key, _ in SETTING_TABS}:
        setting = "series"
    manage = has_perm(request.user, "assets.manage")
    label_tag = ""
    if request.method == "POST" and manage:
        op = request.POST.get("op")
        if op == "asset":
            category = get_object_or_404(AssetCategory, pk=request.POST.get("category"))
            asset_type = AssetType.objects.filter(pk=request.POST.get("asset_type") or 0, category=category).first()
            name = (request.POST.get("name") or "").strip()
            if name:
                asset = Asset.objects.create(
                    tag=(request.POST.get("tag") or _next_tag())[:20],
                    name=name[:120],
                    category=category,
                    asset_type=asset_type,
                    location_id=request.POST.get("location") or None,
                    serial_number=(request.POST.get("serial") or "")[:60],
                    condition=request.POST.get("condition") or Asset.Condition.GOOD,
                    status=Asset.Status.IN_STOCK,
                )
                messages.success(request, f"{asset.name} added. Print the small QR label and paste it on the asset.")
                label_tag = asset.tag
        elif op == "import" and request.FILES.get("file"):
            upload = request.FILES["file"]
            saved = 0
            name = (upload.name or "").lower()
            if name.endswith(".csv"):
                parsed = csv.DictReader(io.StringIO(upload.read().decode("utf-8-sig")))
            else:
                book = __import__("openpyxl").load_workbook(upload, data_only=True)
                sheet = book.active
                raw = list(sheet.iter_rows(values_only=True))
                headers = [str(cell or "").strip() for cell in raw[0]] if raw else []
                parsed = [dict(zip(headers, row)) for row in raw[1:] if any(row)]
            for row in parsed:
                title = (row.get("Name") or row.get("Asset name") or "").strip()
                category_name = (row.get("Category") or "").strip()
                if not title or not category_name:
                    continue
                category, _ = AssetCategory.objects.get_or_create(name=category_name[:80])
                type_name = (row.get("Type") or "").strip()
                asset_type = None
                if type_name:
                    asset_type, _ = AssetType.objects.get_or_create(category=category, name=type_name[:80])
                tag = (row.get("Tag") or row.get("Asset ID") or _next_tag())[:20]
                if Asset.objects.filter(tag=tag).exists():
                    continue
                Asset.objects.create(tag=tag, name=title[:120], category=category, asset_type=asset_type, condition=Asset.Condition.GOOD)
                saved += 1
            messages.success(request, f"{saved} asset{'s' if saved != 1 else ''} imported.")
        elif op == "condition":
            asset = get_object_or_404(Asset, pk=request.POST.get("asset"))
            choice = request.POST.get("condition")
            if choice in Asset.Condition.values:
                asset.condition = choice
                asset.save(update_fields=["condition", "updated_at"])
                messages.success(request, f"{asset.tag} condition updated.")
        elif op == "unavailable":
            asset = get_object_or_404(Asset, pk=request.POST.get("asset"))
            asset.status = Asset.Status.UNAVAILABLE
            asset.unavailable_reason = AssetUnavailableReason.objects.filter(pk=request.POST.get("reason") or 0).first()
            asset.save(update_fields=["status", "unavailable_reason", "updated_at"])
            messages.success(request, f"{asset.tag} marked not available.")
        elif op == "assign-request":
            item = get_object_or_404(AssetRequest, pk=request.POST.get("request"), status=AssetRequest.Status.PENDING)
            asset = Asset.objects.filter(pk=request.POST.get("asset"), status=Asset.Status.IN_STOCK, category=item.category).first()
            if asset is None:
                messages.error(request, "Choose an available asset in that category.")
            else:
                _assign(asset, item.employee, item.reason)
                item.status = AssetRequest.Status.APPROVED
                item.save(update_fields=["status", "updated_at"])
                messages.success(request, f"{asset.tag} assigned to {item.employee.full_name}.")
        elif op == "reject-request":
            item = get_object_or_404(AssetRequest, pk=request.POST.get("request"), status=AssetRequest.Status.PENDING)
            item.status = AssetRequest.Status.REJECTED
            item.save(update_fields=["status", "updated_at"])
            messages.success(request, "Request closed.")
        elif op == "acknowledge":
            assignment = get_object_or_404(AssetAssignment, pk=request.POST.get("assignment"), acknowledged_on__isnull=True, returned_on__isnull=True)
            assignment.acknowledged_on = timezone.localdate()
            assignment.save(update_fields=["acknowledged_on", "updated_at"])
            messages.success(request, f"{assignment.asset.tag} acknowledged.")
        elif op == "category":
            name = (request.POST.get("name") or "").strip()
            if name:
                AssetCategory.objects.get_or_create(name=name[:80])
                messages.success(request, f"{name} added.")
        elif op == "type":
            category = get_object_or_404(AssetCategory, pk=request.POST.get("category"))
            name = (request.POST.get("name") or "").strip()
            if name:
                AssetType.objects.get_or_create(category=category, name=name[:80], defaults={"description": (request.POST.get("description") or "")[:240]})
                messages.success(request, f"{name} added.")
        elif op == "series":
            title = (request.POST.get("title") or "").strip()
            if title:
                AssetIdSeries.objects.create(
                    title=title[:80],
                    prefix=(request.POST.get("prefix") or "")[:12],
                    suffix=(request.POST.get("suffix") or "")[:12],
                digits=max(1, int(request.POST.get("digits") or 4)),
                next_number=max(1, int(request.POST.get("next_number") or 1)),
                    is_active=request.POST.get("is_active") == "on",
                )
                messages.success(request, f"{title} added.")
        elif op == "reason":
            name = (request.POST.get("name") or "").strip()
            if name:
                AssetUnavailableReason.objects.get_or_create(name=name[:40], defaults={"description": (request.POST.get("description") or "")[:240]})
                messages.success(request, f"{name} added.")
        elif op == "condition-option":
            name = (request.POST.get("name") or "").strip()
            if name:
                AssetConditionOption.objects.get_or_create(name=name[:40], defaults={"description": (request.POST.get("description") or "")[:240]})
                messages.success(request, f"{name} added.")
        elif op == "requestable":
            asset_type = get_object_or_404(AssetType, pk=request.POST.get("asset_type"))
            asset_type.requestable = request.POST.get("allowed") == "yes"
            asset_type.save(update_fields=["requestable", "updated_at"])
        home_url = reverse("assets:register") if home == "assets" else reverse("people:org_assets")
        if label_tag:
            origin = "&from=assets" if home == "assets" else ""
            return redirect(f"{reverse('people:asset_labels')}?tag={label_tag}{origin}")
        query = request.GET.urlencode()
        return redirect(f"{home_url}?{query}" if query else home_url)

    assets = Asset.objects.select_related("category", "asset_type", "location", "unavailable_reason")
    scope = data_scope(request.user)
    people_ids = None if scope == "all" else list(visible_people(request.user).values_list("pk", flat=True))
    if people_ids is not None:
        held_ids = AssetAssignment.objects.filter(returned_on__isnull=True, employee_id__in=people_ids).values("asset_id")
        assets = assets.filter(pk__in=held_ids)
    owned = assets.all()
    query = (request.GET.get("q") or "").strip()
    if query:
        assets = assets.filter(Q(name__icontains=query) | Q(tag__icontains=query) | Q(category__name__icontains=query))
    category_id = request.GET.get("category") or ""
    if category_id:
        assets = assets.filter(category_id=category_id)
    type_id = request.GET.get("type") or ""
    if type_id:
        assets = assets.filter(asset_type_id=type_id)
    condition = request.GET.get("condition") or ""
    if condition:
        assets = assets.filter(condition=condition)
    status = request.GET.get("status") or ""
    if status:
        assets = assets.filter(status=status)
    active_assignments = AssetAssignment.objects.filter(returned_on__isnull=True).select_related("asset__category", "asset__asset_type", "employee__department", "employee__location")
    if people_ids is not None:
        active_assignments = active_assignments.filter(employee_id__in=people_ids)
    if people_ids is None:
        categories = AssetCategory.objects.annotate(type_count=Count("types"), asset_count=Count("assets"))
    else:
        categories = AssetCategory.objects.annotate(type_count=Count("types"), asset_count=Count("assets", filter=Q(assets__in=owned), distinct=True))
    selected_category = categories.filter(pk=request.GET.get("folder") or 0).first() or categories.first()
    bars = []
    max_count = 1
    for category in AssetCategory.objects.all():
        stock = category.assets.filter(status=Asset.Status.IN_STOCK)
        if people_ids is not None:
            stock = stock.filter(pk__in=assets.values("pk"))
        counts = {key: stock.filter(condition=key).count() for key in ("excellent", "good", "poor")}
        total = sum(counts.values())
        max_count = max(max_count, total)
        bars.append({"name": category.name, "total": total, **counts})
    assigned_bars = []
    assigned_max = 1
    for category in AssetCategory.objects.all():
        held = AssetAssignment.objects.filter(returned_on__isnull=True, asset__category=category)
        if people_ids is not None:
            held = held.filter(employee_id__in=people_ids)
        counts = {key: held.filter(asset__condition=key).count() for key in ("excellent", "good", "poor")}
        total = sum(counts.values())
        assigned_max = max(assigned_max, total)
        assigned_bars.append({"name": category.name, "total": total, **counts})
    holders = []
    holder_qs = Employee.objects.filter(asset_assignments__returned_on__isnull=True).distinct().select_related("department", "location")
    if people_ids is not None:
        holder_qs = holder_qs.filter(pk__in=people_ids)
    for employee in holder_qs:
        held = [row for row in active_assignments if row.employee_id == employee.id]
        if query and query.lower() not in employee.full_name.lower() and query.lower() not in employee.employee_code.lower():
            continue
        holders.append({"employee": employee, "assets": held})
    requests = AssetRequest.objects.select_related("employee__department", "employee__location", "category")
    if people_ids is not None:
        requests = requests.filter(employee_id__in=people_ids)
    if query:
        requests = requests.filter(Q(employee__first_name__icontains=query) | Q(employee__last_name__icontains=query) | Q(reason__icontains=query))
    request_state = request.GET.get("state") or "pending"
    return render(request, "assets/org_assets.html", {
        "page_title": "Assets",
        "crumbs": ["Assets"] if home == "assets" else ["Org", "Assets"],
        "asset_home": home,
        "tabs": [{"key": key, "label": label, "href": f"?tab={key}", "active": tab == key} for key, label in TABS],
        "tab": tab,
        "tab_menu": True,
        "setting_tabs": [{"key": key, "label": label, "href": f"?tab=settings&setting={key}", "active": setting == key} for key, label in SETTING_TABS],
        "setting": setting,
        "manage": manage,
        "assets": assets,
        "stock": Asset.objects.filter(status=Asset.Status.IN_STOCK).select_related("category"),
        "assignments": active_assignments,
        "categories": categories,
        "selected_category": selected_category,
        "types": AssetType.objects.filter(category=selected_category).annotate(asset_count=Count("assets")) if selected_category else [],
        "conditions": Asset.Condition.choices,
        "condition_options": AssetConditionOption.objects.all(),
        "reasons": AssetUnavailableReason.objects.all(),
        "series": AssetIdSeries.objects.all(),
        "locations": Location.objects.all(),
        "bars": bars,
        "max_count": max_count,
        "assigned_bars": assigned_bars,
        "assigned_max": assigned_max,
        "total": owned.count(),
        "available": owned.filter(status=Asset.Status.IN_STOCK).count(),
        "assigned_count": owned.filter(status=Asset.Status.ASSIGNED).count(),
        "unavailable": owned.filter(status=Asset.Status.UNAVAILABLE).count(),
        "holders": holders,
        "pending_requests": requests.filter(status=AssetRequest.Status.PENDING),
        "closed_requests": requests.exclude(status=AssetRequest.Status.PENDING),
        "request_state": request_state,
        "pending_acks": active_assignments.filter(acknowledged_on__isnull=True),
        "done_acks": AssetAssignment.objects.filter(acknowledged_on__isnull=False).select_related("asset", "employee").filter(employee_id__in=people_ids) if people_ids is not None else AssetAssignment.objects.filter(acknowledged_on__isnull=False).select_related("asset", "employee"),
        "query": query,
        "category_id": category_id,
        "type_id": type_id,
        "condition": condition,
        "status": status,
        "report_rows": [
            {
                "name": category.name,
                "total": owned.filter(category=category).count(),
                "available": owned.filter(category=category, status=Asset.Status.IN_STOCK).count(),
                "assigned": owned.filter(category=category, status=Asset.Status.ASSIGNED).count(),
            }
            for category in AssetCategory.objects.all()
        ],
    })
