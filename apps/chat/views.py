from django.contrib.auth.decorators import login_required
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.utils import timezone

from apps.chat.models import Conversation, Message
from apps.chat.services import inbox_rows, mark_read, member_or_none, open_direct, other_person, post_message, search_people
from apps.core.access import current_employee
from apps.people.models import Employee


def _stamp(message, me):
    local = timezone.localtime(message.created_at)
    return {
        "id": message.id,
        "body": message.body,
        "mine": message.sender_id == me.id,
        "sender": message.sender.full_name,
        "time": local.strftime("%I:%M %p").lstrip("0"),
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
        post_message(conversation, me, request.POST.get("body", ""))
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
