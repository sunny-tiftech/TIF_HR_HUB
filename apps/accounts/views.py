import json
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit
from urllib.request import Request, urlopen

from django.conf import settings
from django.contrib import messages
from django.contrib.auth import get_user_model, login, update_session_auth_hash
from django.contrib.auth.decorators import login_required
from django.contrib.auth.password_validation import validate_password
from django.contrib.auth.views import LoginView
from django.core.exceptions import ValidationError
from django.core import signing
from django.http import HttpResponseRedirect
from django.shortcuts import redirect, render
from django.urls import reverse
from django.views.decorators.http import require_GET

from apps.core.middleware import preview_token_for

GOOGLE_AUTH = "https://accounts.google.com/o/oauth2/v2/auth"
GOOGLE_TOKEN = "https://oauth2.googleapis.com/token"
GOOGLE_USERINFO = "https://openidconnect.googleapis.com/v1/userinfo"
STATE_SALT = "google-login"


def _with_preview(user, url):
    parts = urlsplit(url)
    query = dict(parse_qsl(parts.query, keep_blank_values=True))
    query["t"] = preview_token_for(user.pk)
    return HttpResponseRedirect(urlunsplit((parts.scheme, parts.netloc, parts.path, urlencode(query), parts.fragment)))


def _safe_next(raw):
    if raw and raw.startswith("/") and not raw.startswith("//"):
        return raw
    return reverse(settings.LOGIN_REDIRECT_URL)


LOCK_AFTER = 5
LOCK_SECONDS = 15 * 60


def _lock_key(email):
    return f"login-fail:{(email or '').strip().lower()}"


class EmailLoginView(LoginView):
    template_name = "accounts/login.html"
    redirect_authenticated_user = True

    def dispatch(self, request, *args, **kwargs):
        from apps.people.services import close_finished_exits

        close_finished_exits()
        return super().dispatch(request, *args, **kwargs)

    def post(self, request, *args, **kwargs):
        from django.core.cache import cache

        email = (request.POST.get("username") or "").strip().lower()
        if cache.get(_lock_key(email)):
            messages.error(request, "Too many wrong passwords. Wait 15 minutes, or use Forgot password.")
            return redirect("accounts:login")
        return super().post(request, *args, **kwargs)

    def form_invalid(self, form):
        from django.core.cache import cache

        email = (self.request.POST.get("username") or "").strip().lower()
        key = _lock_key(email)
        count = cache.get(f"{key}:n", 0) + 1
        cache.set(f"{key}:n", count, LOCK_SECONDS)
        if count >= LOCK_AFTER:
            cache.set(key, True, LOCK_SECONDS)
            messages.error(self.request, "Too many wrong passwords. This email is locked for 15 minutes.")
        return super().form_invalid(form)

    def form_valid(self, form):
        from django.core.cache import cache

        email = (self.request.POST.get("username") or "").strip().lower()
        cache.delete(_lock_key(email))
        cache.delete(f"{_lock_key(email)}:n")
        response = super().form_valid(form)
        if not isinstance(response, HttpResponseRedirect):
            return response
        return _with_preview(self.request.user, response.url)


def _deliver_reset(request, user):
    token = signing.dumps({"uid": user.pk}, salt="password-reset")
    link = request.build_absolute_uri(reverse("accounts:reset", args=[token]))
    if not settings.EMAIL_HOST:
        return link
    from django.core.mail import send_mail

    body = (
        "Use this link to choose a new TIF HR HUB password. It expires in one hour.\n\n"
        f"{link}\n\n"
        "If you did not ask for this, you can ignore the message."
    )
    try:
        send_mail("Reset your TIF HR HUB password", body, settings.DEFAULT_FROM_EMAIL, [user.email], fail_silently=False)
    except Exception:
        return link
    return ""


def forgot_password(request):
    from django.contrib.auth import get_user_model

    context = {"title": "Reset password", "sent": False, "reset_link": "", "mailed": False}
    if request.method == "POST":
        email = (request.POST.get("email") or "").strip().lower()
        user = get_user_model().objects.filter(email__iexact=email, is_active=True).first()
        context["sent"] = True
        context["email"] = email
        if user:
            leftover = _deliver_reset(request, user)
            context["reset_link"] = leftover
            context["mailed"] = not leftover
    return render(request, "accounts/forgot.html", context)


def reset_password(request, token):
    from django.contrib.auth import get_user_model

    try:
        payload = signing.loads(token, salt="password-reset", max_age=60 * 60)
    except signing.BadSignature:
        messages.error(request, "That reset link has expired. Ask for a new one.")
        return redirect("accounts:forgot")
    user = get_user_model().objects.filter(pk=payload.get("uid"), is_active=True).first()
    if user is None:
        messages.error(request, "That account cannot be reset.")
        return redirect("accounts:login")
    if request.method == "POST":
        password = request.POST.get("password") or ""
        if len(password) < 8:
            messages.error(request, "Use at least 8 characters.")
        else:
            user.set_password(password)
            user.save(update_fields=["password"])
            messages.success(request, "Password updated. Sign in with the new one.")
            return redirect("accounts:login")
    return render_auth(request, "Choose a new password", "accounts/reset.html")


def render_auth(request, title, template):
    from django.shortcuts import render

    return render(request, template, {"title": title})


@require_GET
def google_login(request):
    client_id = settings.GOOGLE_OAUTH_CLIENT_ID
    if not client_id or not settings.GOOGLE_OAUTH_CLIENT_SECRET:
        messages.error(request, "Google sign-in is not set up yet. Add the Google client id and secret, then try again.")
        return redirect("accounts:login")
    state = signing.dumps(request.GET.get("next") or "", salt=STATE_SALT)
    query = urlencode({
        "client_id": client_id,
        "redirect_uri": request.build_absolute_uri(reverse("accounts:google_callback")),
        "response_type": "code",
        "scope": "openid email profile",
        "state": state,
        "prompt": "select_account",
    })
    return redirect(f"{GOOGLE_AUTH}?{query}")


@require_GET
def google_callback(request):
    if request.GET.get("error"):
        messages.error(request, "Google sign-in was cancelled.")
        return redirect("accounts:login")
    try:
        next_url = signing.loads(request.GET.get("state", ""), salt=STATE_SALT, max_age=600)
    except signing.BadSignature:
        messages.error(request, "Google sign-in expired. Start again from the login page.")
        return redirect("accounts:login")
    code = request.GET.get("code")
    if not code:
        messages.error(request, "Google did not return a sign-in code.")
        return redirect("accounts:login")
    try:
        profile = _google_profile(request, code)
    except (HTTPError, URLError, TimeoutError, ValueError):
        messages.error(request, "Google sign-in could not be completed.")
        return redirect("accounts:login")
    if not profile.get("email") or not profile.get("email_verified"):
        messages.error(request, "Google did not confirm an email address for this account.")
        return redirect("accounts:login")
    user = get_user_model().objects.filter(email__iexact=profile["email"], is_active=True).first()
    if user is None:
        messages.error(request, "No employee account uses this Google email.")
        return redirect("accounts:login")
    login(request, user, backend="django.contrib.auth.backends.ModelBackend")
    return _with_preview(user, _safe_next(next_url))


@login_required
def change_password(request):
    if request.method == "POST":
        current = request.POST.get("current") or ""
        password = request.POST.get("password") or ""
        confirm = request.POST.get("confirm") or ""
        if not request.user.check_password(current):
            messages.error(request, "Current password is not correct.")
        elif password != confirm:
            messages.error(request, "The new passwords do not match.")
        else:
            try:
                validate_password(password, request.user)
            except ValidationError as exc:
                messages.error(request, " ".join(exc.messages))
            else:
                request.user.set_password(password)
                request.user.save(update_fields=["password"])
                update_session_auth_hash(request, request.user)
                messages.success(request, "Password updated.")
                return redirect("me:profile")
    return render(request, "accounts/password.html", {"page_title": "Change password", "crumbs": ["Account", "Change password"]})


def _google_profile(request, code):
    body = urlencode({
        "code": code,
        "client_id": settings.GOOGLE_OAUTH_CLIENT_ID,
        "client_secret": settings.GOOGLE_OAUTH_CLIENT_SECRET,
        "redirect_uri": request.build_absolute_uri(reverse("accounts:google_callback")),
        "grant_type": "authorization_code",
    }).encode()
    token_request = Request(GOOGLE_TOKEN, data=body, method="POST")
    with urlopen(token_request, timeout=15) as response:
        token = json.loads(response.read().decode())
    info_request = Request(GOOGLE_USERINFO, headers={"Authorization": f"Bearer {token['access_token']}"})
    with urlopen(info_request, timeout=15) as response:
        return json.loads(response.read().decode())
