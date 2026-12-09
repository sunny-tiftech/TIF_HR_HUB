from django import template
from django.utils.safestring import mark_safe

from apps.core.money import dmy, dmy_hm, inr

register = template.Library()

ICONS = {
    "home": '<path d="M4 11.5 12 4l8 7.5"/><path d="M7 10.5V20h10v-9.5"/>',
    "inbox": '<path d="M3 12h4l2 3h6l2-3h4"/><path d="M4 6h16v12H4z"/>',
    "chat": '<path d="M5 6h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H9l-4 3v-3H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2z"/>',
    "user": '<circle cx="12" cy="8" r="3"/><path d="M5 19c1.5-3 3.8-4.5 7-4.5S17.5 16 19 19"/>',
    "team": '<circle cx="8" cy="9" r="2.4"/><circle cx="16" cy="9" r="2.4"/><path d="M3.5 18c.8-2.4 2.4-3.5 4.5-3.5s3.7 1.1 4.5 3.5M12 18c.8-2.4 2.4-3.5 4.5-3.5 2 0 3.6 1.1 4.5 3.5"/>',
    "org": '<path d="M4 7h6v5H4zM14 7h6v5h-6zM9 16h6v4H9z"/><path d="M7 12v2.5h10V12M12 14.5V16"/>',
    "clock": '<circle cx="12" cy="12" r="8"/><path d="M12 8v5l3 2"/>',
    "pay": '<rect x="3" y="6" width="18" height="12" rx="2"/><path d="M3 10h18"/>',
    "trend": '<path d="M4 16l5-5 3 3 7-7"/><path d="M14 7h5v5"/>',
    "spark": '<path d="M12 3l1.6 5.2L19 10l-5.4 1.8L12 17l-1.6-5.2L5 10l5.4-1.8z"/>',
    "hire": '<circle cx="10" cy="8" r="3"/><path d="M4.5 19c.8-3 2.8-4.5 5.5-4.5 1.2 0 2.3.3 3.2.8"/><path d="M17 11v6M14 14h6"/>',
    "learn": '<path d="M3 8l9-4 9 4-9 4-9-4z"/><path d="M7 10.5V16c2 1.5 8 1.5 10 0v-5.5"/>',
    "grid": '<rect x="4" y="4" width="6" height="6"/><rect x="14" y="4" width="6" height="6"/><rect x="4" y="14" width="6" height="6"/><rect x="14" y="14" width="6" height="6"/>',
    "box": '<path d="M3 8l9-4 9 4-9 4-9-4z"/><path d="M3 8v8l9 4 9-4V8"/><path d="M12 12v8"/>',
    "life": '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 4v2M12 18v2M4 12h2M18 12h2"/>',
    "receipt": '<path d="M7 3h10v18l-2-1.5L13 21l-2-1.5L9 21l-2-1.5z"/><path d="M9 8h6M9 12h6"/>',
    "chart": '<path d="M4 19V5M4 19h16"/><path d="M8 15v-4M12 15V8M16 15v-6"/>',
    "gear": '<circle cx="12" cy="12" r="3"/><path d="M12 3.5v2.2M12 18.3v2.2M3.5 12h2.2M18.3 12h2.2M5.8 5.8l1.6 1.6M16.6 16.6l1.6 1.6M18.2 5.8l-1.6 1.6M7.4 16.6l-1.6 1.6"/>',
}


@register.simple_tag
def icon(name):
    body = ICONS.get(name, ICONS["home"])
    return mark_safe(
        f'<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{body}</svg>'
    )


@register.filter
def rupee(value):
    return inr(value)


@register.filter
def contains_text(value, needle):
    return bool(needle) and str(needle).lower() in str(value or "").lower()


@register.filter
def avatar_color(value):
    colors = ["#14b8a6", "#22c55e", "#f59e0b", "#3b82f6", "#8b5cf6", "#0ea5e9", "#ec4899", "#6366f1"]
    try:
        number = int(value)
    except (TypeError, ValueError):
        number = sum(ord(char) for char in str(value or ""))
    return colors[number % len(colors)]


@register.filter
def initials(value):
    parts = str(value or "").split()
    letters = "".join(part[0] for part in parts[:2] if part)
    return letters.upper() or "•"


@register.filter
def pretty_date(value):
    return dmy(value)


@register.filter
def pretty_when(value):
    return dmy_hm(value)


@register.filter
def get_item(mapping, key):
    if mapping is None:
        return None
    return mapping.get(key)
