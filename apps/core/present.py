from datetime import date, datetime
from urllib.parse import urlencode

from django.core.paginator import Paginator
from django.shortcuts import render
from django.utils import timezone

from apps.core.access import current_employee
from apps.core.money import dmy


def render_module(
    request,
    *,
    title,
    nav,
    crumbs,
    columns,
    rows,
    intro="",
    tabs=None,
    stats=None,
    filters=None,
    actions=None,
    empty="Nothing here yet.",
    per_page=25,
    add_form=None,
    add_title="",
    open_form=False,
):
    params = request.GET.copy()
    params.pop("page", None)
    paginator = Paginator(rows, per_page)
    page = paginator.get_page(request.GET.get("page") or 1)
    return render(
        request,
        "ui/module.html",
        {
            "page_title": title,
            "nav": nav,
            "crumbs": crumbs,
            "intro": intro,
            "tabs": tabs or [],
            "stats": stats or [],
            "filters": filters or [],
            "header_actions": actions or [],
            "add_form": add_form or [],
            "add_title": add_title,
            "open_form": open_form,
            "columns": columns,
            "page_obj": page,
            "empty": empty,
            "query_prefix": urlencode(params),
            "me": current_employee(request.user),
        },
    )


def qtabs(request, url_name, pairs, default, args=None):
    from django.urls import reverse

    current = request.GET.get("tab", default)
    base = reverse(url_name, args=args or [])
    tabs = [
        {"key": key, "label": label, "href": f"{base}?tab={key}", "active": current == key}
        for key, label in pairs
    ]
    return tabs, current


def plain(text, href=None):
    if text in (None, ""):
        shown = "—"
    elif isinstance(text, datetime):
        local = timezone.localtime(text) if timezone.is_aware(text) else text
        shown = local.strftime("%d %b %Y %H:%M")
    elif isinstance(text, date):
        shown = dmy(text)
    else:
        shown = str(text)
    return {"text": shown, "href": href}


def pill(text, tone="neutral"):
    return {"text": str(text).replace("_", " "), "tone": tone}


TONE = {
    "approved": "good",
    "present": "good",
    "finalized": "good",
    "paid": "good",
    "released": "good",
    "accepted": "good",
    "completed": "good",
    "active": "good",
    "assigned": "good",
    "hired": "good",
    "resolved": "good",
    "closed": "good",
    "wfh": "info",
    "on_duty": "info",
    "open": "info",
    "in_progress": "info",
    "process": "info",
    "pending": "warn",
    "draft": "warn",
    "current": "warn",
    "hold": "warn",
    "held": "warn",
    "on_hold": "warn",
    "notice": "warn",
    "probation": "warn",
    "screening": "warn",
    "interview": "info",
    "offer": "info",
    "rejected": "bad",
    "absent": "bad",
    "void": "bad",
    "declined": "bad",
    "exited": "bad",
    "cancelled": "bad",
    "overdue": "bad",
    "escalated": "bad",
}


def status(value):
    key = str(value or "")
    return pill(key, TONE.get(key, "neutral"))
