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
