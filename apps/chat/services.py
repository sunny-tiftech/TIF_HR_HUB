import re
from pathlib import Path

from django.db import IntegrityError, transaction
from django.db.models import Q
from django.utils.html import strip_tags

from apps.chat.models import FILE_EXTENSIONS, Conversation, ConversationMember, Message
from apps.people.models import Employee

REACHABLE = (
    Employee.Status.ACTIVE,
    Employee.Status.PROBATION,
    Employee.Status.NOTICE,
)


MAX_ATTACHMENT_BYTES = 8 * 1024 * 1024


class ChatUploadError(ValueError):
    pass


def clean_body(raw):
    text = " ".join(strip_tags(raw or "").split())
    return text[:2000]


def prepare_upload(upload):
    if upload is None or not getattr(upload, "name", ""):
        return None
    original = Path(upload.name).name
    suffix = Path(original).suffix.lower()
    if suffix not in FILE_EXTENSIONS:
        raise ChatUploadError("Use an image, PDF, spreadsheet, or document.")
    if upload.size > MAX_ATTACHMENT_BYTES:
        raise ChatUploadError("Attachments must be 8 MB or smaller.")
    if not upload.size:
        raise ChatUploadError("That file is empty.")
    stem = re.sub(r"[^A-Za-z0-9._ -]", "", Path(original).stem).strip(" .") or "file"
    upload.name = f"{stem[:80]}{suffix}"
    return upload.name


def preview_text(message):
    if message.body:
        return message.body
    if message.attachment_name:
        return message.attachment_name
    return "Attachment"


def reachable_people(me):
    return (
        Employee.objects.filter(employment_status__in=REACHABLE)
        .exclude(pk=me.pk)
        .select_related("designation", "department")
        .order_by("first_name", "last_name")
    )


def open_direct(me, other):
    if me.pk == other.pk:
        raise ValueError("A person cannot chat with themselves.")
    if other.employment_status not in REACHABLE:
        raise ValueError("That person is no longer on chat.")
    key = f"{min(me.pk, other.pk)}:{max(me.pk, other.pk)}"
    try:
        with transaction.atomic():
            conversation, created = Conversation.objects.get_or_create(pair_key=key)
            if created:
                ConversationMember.objects.bulk_create(
                    [
                        ConversationMember(conversation=conversation, employee=me),
                        ConversationMember(conversation=conversation, employee=other),
                    ]
                )
    except IntegrityError:
        conversation = Conversation.objects.get(pair_key=key)
    return conversation


def member_or_none(conversation, employee):
    return ConversationMember.objects.filter(conversation=conversation, employee=employee).first()


def other_person(conversation, me):
    return (
        Employee.objects.filter(chat_memberships__conversation=conversation)
        .exclude(pk=me.pk)
        .select_related("designation", "department")
        .first()
    )


def inbox_rows(me):
    memberships = (
        ConversationMember.objects.filter(employee=me)
        .select_related("conversation")
        .order_by("-conversation__updated_at")
    )
    rows = []
    for membership in memberships:
        conversation = membership.conversation
        last = conversation.messages.select_related("sender").order_by("-id").first()
        other = other_person(conversation, me)
        if other is None or last is None:
            continue
        unread = conversation.messages.exclude(sender=me).filter(id__gt=membership.last_read_id).count()
        rows.append(
            {
                "conversation": conversation,
                "other": other,
                "preview": preview_text(last),
                "when": last.created_at,
                "unread": unread,
                "mine": last.sender_id == me.id,
            }
        )
    return rows


def unread_total(employee):
    if employee is None:
        return 0
    total = 0
    for membership in ConversationMember.objects.filter(employee=employee):
        total += (
            Message.objects.filter(conversation_id=membership.conversation_id, id__gt=membership.last_read_id)
            .exclude(sender=employee)
            .count()
        )
    return total


def mark_read(membership):
    latest = membership.conversation.messages.order_by("-id").values_list("id", flat=True).first() or 0
    if latest != membership.last_read_id:
        membership.last_read_id = latest
        membership.save(update_fields=["last_read_id"])


def post_message(conversation, sender, raw, upload=None):
    body = clean_body(raw)
    saved_name = prepare_upload(upload)
    if not body and not saved_name:
        return None
    message = Message(conversation=conversation, sender=sender, body=body, attachment_name=saved_name or "")
    if saved_name:
        message.attachment = upload
    message.save()
    Conversation.objects.filter(pk=conversation.pk).update(updated_at=message.created_at)
    ConversationMember.objects.filter(conversation=conversation, employee=sender).update(last_read_id=message.id)
    return message


def search_people(me, needle):
    people = reachable_people(me)
    needle = (needle or "").strip()
    if needle:
        people = people.filter(
            Q(first_name__icontains=needle)
            | Q(last_name__icontains=needle)
            | Q(work_email__icontains=needle)
            | Q(employee_code__icontains=needle)
            | Q(designation__name__icontains=needle)
        )
    return people[:40]


def ensure_sample():
    aisha = Employee.objects.filter(work_email="aisha.khan@tiftechnologies.com").first()
    kabir = Employee.objects.filter(work_email="kabir.shah@tiftechnologies.com").first()
    sunny = Employee.objects.filter(work_email="sunny@tiftechnologies.com").first()
    if not (aisha and kabir and sunny):
        return
    if Message.objects.filter(body="Kabir, can you join the standup at 10:30?").exists():
        return
    standup = open_direct(aisha, kabir)
    post_message(standup, aisha, "Kabir, can you join the standup at 10:30?")
    post_message(standup, kabir, "Yes, I will be there. I have the payslip notes ready.")
    review = open_direct(sunny, aisha)
    post_message(review, sunny, "Please review Kabir's leave before Friday.")
    post_message(review, aisha, "I will look at it this afternoon.")
