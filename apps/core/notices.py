from django.conf import settings
from django.core.mail import send_mail

from apps.organization.models import EmailLog, EmailTemplate


DEFAULTS = {
    "leave": ("Leave decision", "Leave {status}: {employee}", "{employee}'s {leave_type} leave from {start} to {end} is now {status}."),
    "holiday": ("Holiday notice", "Holiday added: {name}", "{name} on {date} is on the holiday calendar."),
    "announcement": ("Announcement", "New announcement", "{author} posted: {body}"),
    "onboarding_reminder": (
        "Onboarding reminder",
        "Overdue: {task}",
        "{owner}, {task} for {employee} was due on {due} and is {days} days overdue.",
    ),
    "onboarding_escalation": (
        "Onboarding escalation",
        "Escalated: {task}",
        "{manager}, {task} for {employee} is {days} days overdue (due {due}) and is now escalated to you.",
    ),
}


class _Blank(dict):
    def __missing__(self, key):
        return ""


def ensure_templates():
    for code, (name, subject, body) in DEFAULTS.items():
        EmailTemplate.objects.get_or_create(code=code, defaults={"name": name, "subject": subject, "body": body})


def send_notice(code, to_email="", **context):
    ensure_templates()
    template = EmailTemplate.objects.filter(code=code).first()
    values = _Blank({key: "" if value is None else str(value) for key, value in context.items()})
    subject = (template.subject if template else code).format_map(values)[:160]
    body = (template.body if template else "").format_map(values)
    EmailLog.objects.create(template=template, code=code, to_email=to_email or "", subject=subject, body=body)
    host = getattr(settings, "EMAIL_HOST", "") or ""
    if host and to_email:
        try:
            send_mail(subject, body, getattr(settings, "DEFAULT_FROM_EMAIL", "hr@tiftechnologies.com"), [to_email], fail_silently=True)
        except Exception:
            pass
    return subject
