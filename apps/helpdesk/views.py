from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse

from apps.core.access import current_employee, has_perm, require
from apps.core.present import plain, render_module, status
from apps.helpdesk.models import Ticket, TicketCategory, TicketComment


def _rows(tickets):
    return [{"cells": [plain(t.number, reverse("helpdesk:ticket", args=[t.number])), plain(t.subject), plain(t.requester.full_name), plain(t.category.name), plain(t.get_priority_display()), status(t.status)]} for t in tickets]


@login_required
def mine(request):
    employee = current_employee(request.user)
    tickets = Ticket.objects.filter(requester=employee).select_related("requester", "category") if employee else Ticket.objects.none()
    return render_module(request, title="My tickets", nav="helpdesk", crumbs=["Helpdesk", "My tickets"], columns=["Number", "Subject", "Requester", "Category", "Priority", "Status"], rows=_rows(tickets), intro="Requests you have raised.", actions=[{"label": "New ticket", "href": reverse("helpdesk:new")}])


@login_required
def all_tickets(request):
    require(request, "helpdesk.manage")
    tickets = Ticket.objects.select_related("requester", "category", "assignee")
    return render_module(request, title="All tickets", nav="helpdesk", crumbs=["Helpdesk", "All tickets"], columns=["Number", "Subject", "Requester", "Category", "Priority", "Status"], rows=_rows(tickets), intro="Every helpdesk ticket, with its category and SLA owner.")


@login_required
def categories(request):
    require(request, "helpdesk.manage")
    rows = [{"cells": [plain(c.name), plain(f"{c.sla_hours} h"), plain(c.tickets.count())]} for c in TicketCategory.objects.all()]
    return render_module(request, title="Helpdesk categories", nav="helpdesk", crumbs=["Helpdesk", "Categories"], columns=["Category", "SLA", "Tickets"], rows=rows, intro="Categories and the hours they promise.")


@login_required
def new(request):
    employee = current_employee(request.user)
    if request.method == "POST" and employee:
        number = f"TKT-{Ticket.objects.count() + 1001}"
        while Ticket.objects.filter(number=number).exists():
            number = f"TKT-{Ticket.objects.count() + 1100}"
        ticket = Ticket.objects.create(
            number=number,
            requester=employee,
            category_id=request.POST.get("category"),
            subject=request.POST.get("subject", "Request"),
            description=request.POST.get("description", ""),
            priority=request.POST.get("priority", "medium"),
        )
        messages.success(request, f"{ticket.number} is open.")
        return redirect("helpdesk:ticket", number=ticket.number)
    return render(request, "ui/form.html", {"page_title": "New ticket", "crumbs": ["Helpdesk", "New"], "submit_label": "Raise ticket", "cancel_href": reverse("helpdesk:mine"), "manual": True, "fields": [
        {"name": "category", "label": "Category", "options": [(c.pk, c.name) for c in TicketCategory.objects.all()]},
        {"name": "priority", "label": "Priority", "options": list(Ticket.Priority.choices)},
        {"name": "subject", "label": "Subject"},
        {"name": "description", "label": "What do you need?", "textarea": True},
    ]})


@login_required
def ticket(request, number):
    item = get_object_or_404(Ticket.objects.select_related("requester", "assignee", "category"), number=number)
    me = current_employee(request.user)
    if not has_perm(request.user, "helpdesk.manage") and not (me and me.id in (item.requester_id, item.assignee_id)):
        require(request, "helpdesk.manage")
    if request.method == "POST" and me:
        if request.POST.get("body"):
            TicketComment.objects.create(ticket=item, author=me, body=request.POST.get("body"), is_internal=bool(request.POST.get("internal")) and has_perm(request.user, "helpdesk.manage"))
        posted_status = request.POST.get("status")
        if posted_status in Ticket.Status.values and has_perm(request.user, "helpdesk.manage") and posted_status != item.status:
            item.status = posted_status
            item.save(update_fields=["status", "updated_at"])
        messages.success(request, "Ticket updated.")
        return redirect("helpdesk:ticket", number=number)
    comments = item.comments.select_related("author")
    if not has_perm(request.user, "helpdesk.manage"):
        comments = comments.filter(is_internal=False)
    return render(request, "helpdesk/ticket.html", {"page_title": item.number, "ticket": item, "comments": comments, "crumbs": ["Helpdesk", item.number], "manage": has_perm(request.user, "helpdesk.manage"), "status_choices": Ticket.Status.choices})
