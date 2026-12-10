from pathlib import Path

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.http import FileResponse, HttpResponseForbidden, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.utils import timezone
from django.utils.http import content_disposition_header

from apps.chat.models import IMAGE_EXTENSIONS, Conversation, Message
from apps.chat.services import (
    ChatUploadError,
    inbox_rows,
    mark_read,
    member_or_none,
    open_direct,
    other_person,
    post_message,
    search_people,
)
from apps.core.access import current_employee
from apps.people.models import Employee

IMAGE_TYPES = {
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".gif": "image/gif",
    ".webp": "image/webp",
}


def _stamp(message, me):
    local = timezone.localtime(message.created_at)
    suffix = Path(message.attachment_name).suffix.lower() if message.attachment_name else ""
    return {
        "id": message.id,
        "body": message.body,
        "mine": message.sender_id == me.id,
        "sender": message.sender.full_name,
        "time": local.strftime("%I:%M %p").lstrip("0"),
        "attachment_url": reverse("chat:file", args=[message.pk]) if message.attachment else "",
        "attachment_name": message.attachment_name,
        "image": suffix in IMAGE_EXTENSIONS,
    }


def _page(request, me, conversation=None, compose=False):
    other = other_person(conversation, me) if conversation else None
    messages = []
    if conversation:
        messages = [_stamp(item, me) for item in conversation.messages.select_related("sender")]
    return render(
        request,
        "chat/home.html",
        {
            "page_title": other.full_name if other else "Chat",
            "rows": inbox_rows(me),
            "conversation": conversation,
            "other": other,
            "thread": messages,
            "compose": compose,
            "people": search_people(me, request.GET.get("q")) if compose else [],
            "query": request.GET.get("q", ""),
        },
    )


@login_required
def home(request):
    me = current_employee(request.user)
    if me is None:
        return render(request, "chat/home.html", {"page_title": "Chat", "rows": [], "missing_profile": True})
    return _page(request, me, compose=request.GET.get("compose") == "1")


@login_required
def thread(request, pk):
    me = current_employee(request.user)
    conversation = get_object_or_404(Conversation, pk=pk)
    membership = member_or_none(conversation, me) if me else None
    if membership is None:
        return render(request, "403.html", {"page_title": "No access"}, status=403)
    if request.method == "POST":
        try:
            message = post_message(conversation, me, request.POST.get("body", ""), request.FILES.get("attachment"))
        except ChatUploadError as exc:
            messages.error(request, str(exc))
            return redirect("chat:thread", pk=conversation.pk)
        if message is None:
            messages.error(request, "Write a message or choose a file.")
        return redirect("chat:thread", pk=conversation.pk)
    mark_read(membership)
    return _page(request, me, conversation)


@login_required
def start(request, employee_id):
    me = current_employee(request.user)
    other = get_object_or_404(Employee, pk=employee_id)
    if me is None or me.pk == other.pk:
        return redirect("chat:home")
    try:
        conversation = open_direct(me, other)
    except ValueError:
        return redirect("chat:home")
    return redirect("chat:thread", pk=conversation.pk)


@login_required
def poll(request, pk):
    me = current_employee(request.user)
    conversation = get_object_or_404(Conversation, pk=pk)
    membership = member_or_none(conversation, me) if me else None
    if membership is None:
        return JsonResponse({"messages": []}, status=403)
    try:
        after = int(request.GET.get("after") or 0)
    except ValueError:
        after = 0
    fresh = conversation.messages.select_related("sender").filter(id__gt=after)
    if fresh.exists():
        mark_read(membership)
    return JsonResponse({"messages": [_stamp(item, me) for item in fresh]})


@login_required
def file(request, pk):
    me = current_employee(request.user)
    message = get_object_or_404(Message.objects.select_related("conversation"), pk=pk)
    if me is None or member_or_none(message.conversation, me) is None or not message.attachment:
        return HttpResponseForbidden()
    suffix = Path(message.attachment_name).suffix.lower()
    inline = suffix in IMAGE_EXTENSIONS
    response = FileResponse(message.attachment.open("rb"), content_type=IMAGE_TYPES.get(suffix, "application/octet-stream"))
    response["Content-Disposition"] = content_disposition_header(not inline, message.attachment_name or "attachment")
    response["X-Content-Type-Options"] = "nosniff"
    return response
