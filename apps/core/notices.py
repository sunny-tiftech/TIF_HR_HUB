from django.conf import settings
from django.core.mail import send_mail
from django.utils.html import escape

from apps.organization.models import EmailLog, EmailTemplate


DEFAULTS = {
    "probation_reminder": (
        "Probation Reminder",
        "Probation reminder for {employee} ({code})",
        "{employee}'s probation period ends within a week.",
    ),
    "attendance_adjustment": (
        "{request_type} Request {status_title}",
        "{request_type} request {status} for {employee}",
        "{request_type} request of {employee} has been {status} by {approver}.",
    ),
    "remote_work": (
        "Work From Home Request {status_title}",
        "Work from home request {status} for {employee}",
        "Work From Home request of {employee} has been {status} by {approver}.",
    ),
    "exit_initiated": (
        "Employee Exit Process Initiated",
        "Exit process has been initiated for {employee}",
        "Exit process is initiated for {employee}.",
    ),
    "reportee_assigned": (
        "Reportee Assigned",
        "Reportee assigned: {employee}",
        "You are assigned as reporting manager to {employee}.",
    ),
    "leave": (
        "Leave Request {status_title}",
        "Leave request {status} for {employee}",
        "{leave_type} request of {employee} has been {status} by {approver}.",
    ),
    "holiday": (
        "Holiday Added",
        "Holiday added: {name}",
        "{name} on {date} has been added to the holiday calendar.",
    ),
    "announcement": (
        "Announcement",
        "New announcement",
        "{author} posted an announcement.",
    ),
    "onboarding_reminder": (
        "Onboarding Reminder",
        "Overdue: {task}",
        "{task} for {employee} was due on {due} and is {days} days overdue.",
    ),
    "onboarding_escalation": (
        "Onboarding Escalation",
        "Escalated: {task}",
        "{task} for {employee} is {days} days overdue (due {due}) and is now escalated to you.",
    ),
    "password_reset": (
        "Reset your password",
        "Reset your TIF HR HUB password",
        "Use the link below to choose a new password. It expires in one hour. If you did not ask for this, you can ignore the message.",
    ),
}

LEGACY_BODIES = {
    "leave": "{employee}'s {leave_type} leave from {start} to {end} is now {status}.",
    "holiday": "{name} on {date} is on the holiday calendar.",
    "announcement": "{author} posted: {body}",
    "onboarding_reminder": "{owner}, {task} for {employee} was due on {due} and is {days} days overdue.",
    "onboarding_escalation": "{manager}, {task} for {employee} is {days} days overdue (due {due}) and is now escalated to you.",
}

LABELS = {
    "probation_reminder": "Probation reminder",
    "attendance_adjustment": "Attendance adjustment",
    "remote_work": "Work from home",
    "exit_initiated": "Exit process",
    "reportee_assigned": "Reportee assigned",
    "leave": "Leave decision",
    "holiday": "Holiday",
    "announcement": "Announcement",
    "onboarding_reminder": "Onboarding reminder",
    "onboarding_escalation": "Onboarding escalation",
    "password_reset": "Password reset",
}

SAMPLES = {
    "probation_reminder": {
        "greeting": "Aisha Khan",
        "employee": "Harsh Vardhan",
        "code": "TIF015",
        "link": "https://hr.tiftechnologies.com/org/people/TIF015/",
        "link_lead": "to see employee details",
    },
    "attendance_adjustment": {
        "employee": "Kabir Shah",
        "status": "approved",
        "status_title": "Approved",
        "approver": "Aisha Khan",
        "request_type": "Attendance Adjustment",
        "detail_heading": "Attendance Request Details",
        "lines": [
            ("Date", "04 Dec 2026"),
            ("Attendance Request Type", "Attendance Adjustment"),
            ("Status", "Approved"),
            ("Approved By", "Aisha Khan"),
            ("Attendance Note", "Forgot to clock out"),
        ],
        "note": "Any penalization that might have happened due to attendance discrepancies (Tracking Policy) will be cancelled and leave will be credited back.",
    },
    "remote_work": {
        "employee": "Neha Reddy",
        "status": "approved",
        "status_title": "Approved",
        "approver": "Aisha Khan",
        "detail_heading": "Attendance Request Details",
        "lines": [
            ("Duration", "02 Dec 2026 - 02 Dec 2026 (1 day)"),
            ("Attendance Request Type", "Work From Home"),
            ("Status", "Approved"),
            ("Approved By", "Aisha Khan"),
            ("Attendance Note", "Client visit in Bengaluru"),
        ],
    },
    "exit_initiated": {
        "employee": "Fatima Ali",
        "lines": [("Exit Date", "15 Dec 2026"), ("Assets", "NOT ASSIGNED")],
    },
    "reportee_assigned": {
        "greeting": "Aisha Khan",
        "employee": "Vikram Joshi",
        "link": "https://hr.tiftechnologies.com/org/people/TIF010/",
        "link_lead": "to see your reportee details",
    },
    "leave": {
        "employee": "Neha Reddy",
        "leave_type": "Casual Leave",
        "status": "approved",
        "status_title": "Approved",
        "approver": "Rohan Gupta",
        "detail_heading": "Leave Request Details",
        "lines": [
            ("Duration", "05 Dec 2026 - 06 Dec 2026 (2 days)"),
            ("Leave Type", "Casual Leave"),
            ("Status", "Approved"),
            ("Approved By", "Rohan Gupta"),
        ],
    },
    "holiday": {
        "name": "Republic Day",
        "date": "26 Jan 2027",
        "lines": [("Date", "26 Jan 2027"), ("Holiday", "Republic Day")],
    },
    "announcement": {"author": "Sunny Rao", "message": "Foundation Day is a holiday on 11 November. The Hyderabad office reopens on the 12th."},
    "onboarding_reminder": {"greeting": "Rohan Gupta", "employee": "Harsh Vardhan", "task": "Issue laptop", "due": "09 Nov 2026", "days": "3"},
    "onboarding_escalation": {"greeting": "Sunny Rao", "employee": "Harsh Vardhan", "task": "Issue laptop", "due": "09 Nov 2026", "days": "8", "manager": "Sunny Rao"},
    "password_reset": {
        "greeting": "Kabir Shah",
        "link": "https://hr.tiftechnologies.com/accounts/reset/sample/",
        "link_lead": "to choose a new password",
    },
}


class _Blank(dict):
    def __missing__(self, key):
        return ""


def ensure_templates():
    for code, (name, subject, body) in DEFAULTS.items():
        template, created = EmailTemplate.objects.get_or_create(
            code=code, defaults={"name": name, "subject": subject, "body": body}
        )
        legacy = LEGACY_BODIES.get(code)
        if not created and legacy and template.body == legacy:
            template.name = name
            template.subject = subject
            template.body = body
            template.save(update_fields=["name", "subject", "body", "updated_at"])


def brand_logo_src():
    from django.templatetags.static import static

    return static("brand/logo-lockup-mail.png")


def company_signature():
    from apps.organization.models import Company

    company = Company.objects.order_by("id").first()
    if company is None:
        return "TIF Technologies"
    return company.name or company.legal_name or "TIF Technologies"


def _fill(text, values):
    return (text or "").format_map(values)


def _paragraphs(text):
    chunks = [part.strip() for part in (text or "").split("\n")]
    return [part for part in chunks if part]


def letter_html(*, title, greeting, paragraphs, link="", link_lead="", lines=None, detail_heading="", note="", message="", company=""):
    company = company or company_signature()
    hello = f"Hi, {greeting}" if greeting else "Hi,"
    parts = [
        "<div style=\"margin:0 auto;max-width:640px;padding:24px 12px;font-family:Arial,Helvetica,sans-serif;color:#222;background:#fff;\">",
        "<div style=\"border:1px solid #e4e4e4;padding:36px 40px 28px;\">",
        f"<h1 style=\"margin:0 0 28px;text-align:center;font-size:22px;line-height:1.3;font-weight:700;text-decoration:underline;\">{escape(title)}</h1>",
        f"<p style=\"margin:0 0 16px;font-size:15px;line-height:1.55;\">{escape(hello)}</p>",
    ]
    for paragraph in paragraphs:
        parts.append(f"<p style=\"margin:0 0 16px;font-size:15px;line-height:1.55;\">{escape(paragraph)}</p>")
    if message:
        parts.append(f"<p style=\"margin:0 0 16px;font-size:15px;line-height:1.55;\">{escape(message)}</p>")
    if link:
        lead = escape(link_lead or "to open it in TIF HR HUB")
        parts.append(
            "<p style=\"margin:0 0 16px;font-size:15px;line-height:1.55;\">Please "
            f"<a href=\"{escape(link)}\" style=\"color:#1a73e8;\">click here</a> {lead}.</p>"
        )
    rows = list(lines or [])
    if detail_heading or rows:
        if detail_heading:
            parts.append(f"<p style=\"margin:28px 0 8px;font-size:16px;font-weight:700;\">{escape(detail_heading)}</p>")
            parts.append("<hr style=\"border:none;border-top:1px solid #222;margin:0 0 16px;\">")
        for label, value in rows:
            parts.append(
                f"<p style=\"margin:0 0 12px;font-size:15px;line-height:1.5;\">{escape(label)} : {escape(value)}</p>"
            )
        if detail_heading:
            parts.append("<hr style=\"border:none;border-top:1px solid #222;margin:8px 0 16px;\">")
    if note:
        parts.append(f"<p style=\"margin:0 0 16px;font-size:15px;line-height:1.55;\">Note : {escape(note)}</p>")
    parts.append(f"<p style=\"margin:28px 0 0;font-size:15px;line-height:1.55;\">Regards,<br>{escape(company)}</p>")
    parts.append("</div>")
    parts.append(
        "<table role=\"presentation\" cellpadding=\"0\" cellspacing=\"0\" align=\"center\" "
        "style=\"margin:22px auto 0;border-collapse:separate;\">"
        "<tr><td style=\"background:#12385f;border-radius:12px;padding:8px 14px;line-height:0;\">"
        f"<img src=\"{escape(brand_logo_src())}\" alt=\"TIF HR HUB\" width=\"220\" "
        "style=\"height:auto;max-width:220px;border:0;display:block;\">"
        "</td></tr></table>"
    )
    parts.append("</div>")
    return "".join(parts)


def letter_text(*, title, greeting, paragraphs, link="", link_lead="", lines=None, detail_heading="", note="", message="", company=""):
    company = company or company_signature()
    hello = f"Hi, {greeting}" if greeting else "Hi,"
    blocks = [title, "", hello, ""]
    blocks.extend(paragraphs)
    if message:
        blocks.extend(["", message])
    if link:
        blocks.extend(["", f"Please open this link {link_lead or 'to continue'}: {link}"])
    rows = list(lines or [])
    if detail_heading:
        blocks.extend(["", detail_heading])
    for label, value in rows:
        blocks.append(f"{label} : {value}")
    if note:
        blocks.extend(["", f"Note : {note}"])
    blocks.extend(["", "Regards,", company])
    return "\n".join(blocks)


def _compose(template, context, **layout):
    values = _Blank({key: "" if value is None else str(value) for key, value in context.items()})
    title = _fill(template.name if template else "", values) or "Notice"
    subject = _fill(template.subject if template else title, values)[:160]
    intro = _fill(template.body if template else "", values)
    company = company_signature()
    payload = dict(
        title=title,
        greeting=context.get("greeting") or "",
        paragraphs=_paragraphs(intro),
        link=context.get("link") or "",
        link_lead=context.get("link_lead") or "",
        lines=layout.get("lines") or context.get("lines") or [],
        detail_heading=layout.get("detail_heading") or context.get("detail_heading") or "",
        note=layout.get("note") if layout.get("note") is not None else context.get("note") or "",
        message=context.get("message") or "",
        company=company,
    )
    return subject, letter_html(**payload), letter_text(**payload)


def preview_letter(template):
    sample = dict(SAMPLES.get(template.code, {}))
    lines = sample.pop("lines", None)
    detail_heading = sample.pop("detail_heading", "")
    note = sample.pop("note", "")
    _subject, html, _text = _compose(template, sample, lines=lines, detail_heading=detail_heading, note=note)
    return html


def send_notice(code, to_email="", **context):
    ensure_templates()
    template = EmailTemplate.objects.filter(code=code).first()
    lines = context.pop("lines", None)
    detail_heading = context.pop("detail_heading", "")
    note = context.pop("note", "")
    subject, html, text = _compose(template, context, lines=lines, detail_heading=detail_heading, note=note)
    EmailLog.objects.create(template=template, code=code, to_email=to_email or "", subject=subject, body=text)
    host = getattr(settings, "EMAIL_HOST", "") or ""
    if host and to_email:
        company = company_signature()
        raw_from = getattr(settings, "DEFAULT_FROM_EMAIL", "hr@tiftechnologies.com")
        sender = raw_from if "<" in raw_from else f"{company} <{raw_from}>"
        try:
            send_mail(subject, text, sender, [to_email], html_message=html, fail_silently=True)
        except Exception:
            pass
    return subject
