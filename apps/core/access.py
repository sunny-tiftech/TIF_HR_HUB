from django.core.exceptions import PermissionDenied


def perm_codes(user):
    if not user.is_authenticated:
        return set()
    cached = getattr(user, "_hrms_perms", None)
    if cached is not None:
        return cached
    if user.is_superuser:
        from apps.accounts.models import Permission

        codes = set(Permission.objects.values_list("code", flat=True))
    else:
        from apps.accounts.models import Permission

        codes = set(
            Permission.objects.filter(role_permissions__role__user_roles__user=user)
            .values_list("code", flat=True)
            .distinct()
        )
    user._hrms_perms = codes
    return codes


def has_perm(user, code):
    return code in perm_codes(user)


def can_act(request, obj, *codes):
    if any(has_perm(request.user, code) for code in codes):
        return True
    me = current_employee(request.user)
    return bool(me and getattr(obj, "approver_id", None) == me.id)


def require(request, *codes):
    if not codes:
        return
    if any(has_perm(request.user, code) for code in codes):
        return
    raise PermissionDenied("Your role does not include this section.")


def role_codes(user):
    if not getattr(user, "is_authenticated", False):
        return set()
    cached = getattr(user, "_hrms_roles", None)
    if cached is not None:
        return cached
    from apps.accounts.models import UserRole

    codes = set(UserRole.objects.filter(user=user).values_list("role__code", flat=True))
    user._hrms_roles = codes
    return codes


def data_scope(user):
    """own for an employee login, team for a manager, all for an admin."""
    if not getattr(user, "is_authenticated", False):
        return "own"
    if user.is_superuser:
        return "all"
    roles = role_codes(user)
    if roles & {"global_admin", "hr_manager", "executive", "payroll_admin", "finance"}:
        return "all"
    if "manager" in roles:
        return "team"
    return "own"


def visible_people(user):
    from django.db.models import Q

    from apps.people.models import Employee

    scope = data_scope(user)
    if scope == "all":
        return Employee.objects.all()
    me = current_employee(user)
    if me is None:
        return Employee.objects.none()
    if scope == "team":
        return Employee.objects.filter(Q(pk=me.pk) | Q(manager=me))
    return Employee.objects.filter(pk=me.pk)


def current_employee(user):
    if not getattr(user, "is_authenticated", False):
        return None
    cached = getattr(user, "_hrms_employee", None)
    if cached is not None or getattr(user, "_hrms_employee_set", False):
        return cached
    from apps.people.models import Employee

    employee = (
        Employee.objects.filter(user=user)
        .select_related("department", "designation", "location", "manager")
        .first()
    )
    user._hrms_employee = employee
    user._hrms_employee_set = True
    return employee
