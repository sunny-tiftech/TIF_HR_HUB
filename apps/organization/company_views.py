from django.contrib import messages
from django.contrib.auth import get_user_model
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.shortcuts import redirect, render

from apps.core.tenancy import bypass_tenant
from apps.organization.models import Company
from apps.organization.provision import _code, provision_company
from apps.people.models import Employee

User = get_user_model()


def _platform(request):
    user = request.user
    if not (user.is_authenticated and user.is_superuser and not user.company_id):
        raise PermissionDenied("Only the platform super admin can open organizations.")


@login_required
def companies(request):
    _platform(request)
    if request.method == "POST":
        name = (request.POST.get("name") or "").strip()
        code = _code(request.POST.get("code") or name)
        legal_name = (request.POST.get("legal_name") or name).strip()
        admin_first = (request.POST.get("admin_first") or "").strip()
        admin_last = (request.POST.get("admin_last") or "").strip()
        admin_email = (request.POST.get("admin_email") or "").strip().lower()
        password = request.POST.get("password") or ""
        problems = []
        if not name or not code:
            problems.append("Organization name and code are required.")
        if not admin_first or not admin_last or not admin_email:
            problems.append("The legal-entity admin needs a first name, last name, and email.")
        if len(password) < 8:
            problems.append("The admin password needs at least 8 characters.")
        with bypass_tenant():
            if code and Company.objects.filter(code=code).exists():
                problems.append("That organization code is already in use.")
            if admin_email and User.objects.filter(email__iexact=admin_email).exists():
                problems.append("That email already has a login.")
        if problems:
            for problem in problems:
                messages.error(request, problem)
        else:
            company = provision_company(
                name=name,
                code=code,
                legal_name=legal_name,
                admin_email=admin_email,
                admin_first=admin_first,
                admin_last=admin_last,
                password=password,
            )
            messages.success(request, f"{company.name} is ready. {admin_email} can sign in to that organization only.")
            return redirect("organization:companies")
    with bypass_tenant():
        rows = []
        for company in Company.objects.order_by("name"):
            rows.append({
                "company": company,
                "people": Employee.objects.filter(company=company).count(),
                "admin": User.objects.filter(company=company, is_superuser=True).order_by("id").first(),
            })
    return render(request, "organization/companies.html", {
        "page_title": "Organizations",
        "crumbs": ["Platform", "Organizations"],
        "intro": "Each organization has its own login. That login sees only its people, holidays, leave, and payroll.",
        "rows": rows,
    })
