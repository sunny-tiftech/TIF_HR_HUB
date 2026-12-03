from django.contrib.auth.decorators import login_required
from django.db.models import Count, Sum
from django.shortcuts import render

from apps.assets.models import Asset
from apps.attendance.models import AttendanceDay
from apps.core.access import require
from apps.core.money import inr
from apps.core.present import plain, qtabs, status
from apps.expenses.models import ExpenseItem
from apps.helpdesk.models import Ticket
from apps.hiring.models import Candidate
from apps.leave.models import LeaveBalance
from apps.payroll.models import Payslip
from apps.people.models import Employee


@login_required
def library(request):
    require(request, "reports.view")
    tabs, current = qtabs(request, "reports:library", [
        ("headcount", "Headcount"),
        ("attendance", "Attendance"),
        ("leave", "Leave"),
        ("payroll", "Payroll"),
        ("expenses", "Expenses"),
        ("helpdesk", "Helpdesk"),
        ("assets", "Assets"),
        ("hiring", "Hiring"),
    ], "headcount")
    columns, rows, intro = [], [], ""
    if current == "headcount":
        intro = "Active headcount by department and location."
        columns = ["Department", "People"]
        rows = [{"cells": [plain(row["department__name"]), plain(row["c"])]} for row in Employee.objects.exclude(employment_status="exited").values("department__name").annotate(c=Count("id")).order_by("-c")]
        columns2 = ["Location", "People"]
        rows2 = [{"cells": [plain(row["location__name"]), plain(row["c"])]} for row in Employee.objects.exclude(employment_status="exited").values("location__name").annotate(c=Count("id"))]
    elif current == "attendance":
        intro = "Attendance days by status."
        columns = ["Status", "Days"]
        rows = [{"cells": [status(row["status"]), plain(row["c"])]} for row in AttendanceDay.objects.values("status").annotate(c=Count("id")).order_by("-c")]
        rows2, columns2 = [], []
    elif current == "leave":
        intro = "Leave balances still available this year."
        columns = ["Employee", "Type", "Available"]
        rows = [{"cells": [plain(b.employee.full_name), plain(b.leave_type.name), plain(b.available)]} for b in LeaveBalance.objects.select_related("employee", "leave_type").order_by("employee__employee_code")]
        rows2, columns2 = [], []
    elif current == "payroll":
        intro = "Finalized net pay by employee for the latest closed month."
        columns = ["Employee", "Month", "Gross", "Deductions", "Net"]
        slips = Payslip.objects.filter(status="finalized").select_related("employee", "cycle")
        rows = [{"cells": [plain(s.employee.full_name), plain(s.cycle.label), plain(inr(s.gross_earnings)), plain(inr(s.total_deductions)), plain(inr(s.net_pay))]} for s in slips]
        rows2, columns2 = [], []
    elif current == "expenses":
        intro = "Spend by category."
        columns = ["Category", "Amount", "Lines"]
        rows = [{"cells": [plain(row["category__name"]), plain(inr(row["total"] or 0)), plain(row["c"])]} for row in ExpenseItem.objects.values("category__name").annotate(total=Sum("amount"), c=Count("id"))]
        rows2, columns2 = [], []
    elif current == "helpdesk":
        intro = "Tickets by status."
        columns = ["Status", "Tickets"]
        rows = [{"cells": [status(row["status"]), plain(row["c"])]} for row in Ticket.objects.values("status").annotate(c=Count("id"))]
        rows2, columns2 = [], []
    elif current == "assets":
        intro = "Assets by status."
        columns = ["Status", "Assets", "Value"]
        rows = [{"cells": [status(row["status"]), plain(row["c"]), plain(inr(row["total"] or 0))]} for row in Asset.objects.values("status").annotate(c=Count("id"), total=Sum("value"))]
        rows2, columns2 = [], []
    else:
        intro = "Candidates by pipeline stage."
        columns = ["Stage", "Candidates"]
        rows = [{"cells": [plain(row["stage__name"]), plain(row["c"])]} for row in Candidate.objects.values("stage__name").annotate(c=Count("id")).order_by("stage__sort_order")]
        rows2, columns2 = [], []
    return render(request, "ui/module.html", {
        "page_title": "Reports",
        "crumbs": ["Reports", current.title()],
        "intro": intro,
        "tabs": tabs,
        "columns": columns,
        "page_obj": _page(rows),
        "extra_columns": columns2 if current == "headcount" else [],
        "extra_rows": rows2 if current == "headcount" else [],
        "stats": [],
        "filters": [],
        "header_actions": [],
        "empty": "No rows for this report yet.",
        "query_prefix": f"tab={current}",
    })


def _page(rows):
    class Page:
        def __init__(self, object_list):
            self.object_list = object_list
            self.paginator = type("P", (), {"num_pages": 1})()
            self.number = 1

        def __iter__(self):
            return iter(self.object_list)

        def has_other_pages(self):
            return False

    return Page(rows)
