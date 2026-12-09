from django.urls import reverse

from apps.core.access import current_employee, data_scope, has_perm, perm_codes
from apps.core.navigation import NAV
def _href(child):
    url = reverse(child["url"])
    if child.get("query"):
        return f"{url}?{child['query']}"
    return url


def _child_active(request, child, siblings):
    match = request.resolver_match
    if not match or match.view_name != child["url"]:
        return False
    query = child.get("query")
    if query:
        return _query_matches(request, query, default=child.get("default", False))
    return not any(
        other.get("query") and other["url"] == child["url"] and _query_matches(request, other["query"])
        for other in siblings
    )


def _query_matches(request, query, default=False):
    key, _, val = query.partition("=")
    current = request.GET.get(key)
    if current is None:
        return default
    return current == val


def _module_active(request, item):
    match = request.resolver_match
    if not match:
        return False
    if match.view_name in item.get("match_views", []):
        return True
    if match.namespace in item.get("match_namespaces", []):
        return True
    return match.view_name == item["url"]


def shell(request):
    employee = current_employee(request.user) if request.user.is_authenticated else None
    codes = perm_codes(request.user) if request.user.is_authenticated else set()
    scope = data_scope(request.user) if request.user.is_authenticated else "own"
    has_team = bool(employee and employee.direct_reports.exists()) if employee else False
    company = request.user.company if request.user.is_authenticated else None
    if request.user.is_authenticated and request.user.is_superuser and not request.user.company_id:
        href = reverse("organization:companies")
        entry = {
            "code": "platform",
            "label": "Organizations",
            "icon": "org",
            "href": href,
            "active": True,
            "children": [{"label": "Companies", "href": href, "active": True}],
        }
        return {
            "navigation": [entry],
            "active_module": entry,
            "company": None,
            "me": None,
            "inbox_count": 0,
            "chat_count": 0,
            "chat_rows": [],
            "perm_codes": codes,
            "can": lambda code: True,
        }
    navigation = []
    active = None
    for item in NAV:
        if item.get("perm") and item["perm"] not in codes and not request.user.is_superuser:
            continue
        if scope in item.get("hide_scopes", []):
            continue
        if item.get("require_team") and not has_team:
            continue
        children = []
        for child in item["children"]:
            needed = child.get("perm")
            if needed and needed not in codes and not getattr(request.user, "is_superuser", False):
                continue
            current = _child_active(request, child, item["children"])
            children.append({**child, "href": _href(child), "active": current})
        module_on = _module_active(request, item)
        entry = {**item, "href": reverse(item["url"]), "active": module_on, "children": children}
        navigation.append(entry)
        if module_on:
            active = entry
    inbox_count = 0
    chat_count = 0
    if request.user.is_authenticated:
        from apps.portal.inbox import pending_count
        from apps.chat.services import inbox_rows

        inbox_count = pending_count(request.user, employee)
        chat_rows = inbox_rows(employee) if employee else []
        chat_count = sum(row["unread"] for row in chat_rows)
    return {
        "navigation": navigation,
        "active_module": active,
        "company": company,
        "me": employee,
        "inbox_count": inbox_count,
        "chat_count": chat_count,
        "chat_rows": chat_rows if request.user.is_authenticated else [],
        "perm_codes": codes,
        "can": lambda code: has_perm(request.user, code),
    }
