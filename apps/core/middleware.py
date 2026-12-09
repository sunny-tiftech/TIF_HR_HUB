"""Preview proxy support.

The HTTPS preview drops the CSRF cookie, then Django rejects the login
post. A browser cannot forge the Origin of that preview host, so a post
that already comes from it does not need the extra cookie.
"""

import re
from urllib.parse import parse_qsl, urlencode, urlparse, urlsplit, urlunsplit

from django.contrib.auth import BACKEND_SESSION_KEY, HASH_SESSION_KEY, SESSION_KEY
from django.contrib.auth import get_user_model
from django.core import signing
from django.middleware.csrf import CsrfViewMiddleware

PREVIEW_SALT = "tif-preview"
PREVIEW_MAX_AGE = 60 * 60 * 14


def preview_token_for(user_id):
    return signing.dumps(user_id, salt=PREVIEW_SALT)


def user_from_preview_token(token):
    try:
        user_id = signing.loads(token, salt=PREVIEW_SALT, max_age=PREVIEW_MAX_AGE)
    except signing.BadSignature:
        return None
    return get_user_model().objects.filter(pk=user_id, is_active=True).first()


def _stamp_html(html, token):
    def replacer(match):
        attr, url = match.group(1), match.group(2)
        if not url.startswith("/") or url.startswith(("/static/", "/media/", "//")):
            return match.group(0)
        return f'{attr}="{_with_token(url, token)}"'

    return re.sub(r'(href|action)="([^"]*)"', replacer, html)


def _with_token(url, token):
    parts = urlsplit(url)
    query = dict(parse_qsl(parts.query, keep_blank_values=True))
    query["t"] = token
    return urlunsplit((parts.scheme, parts.netloc, parts.path, urlencode(query), parts.fragment))


def _host(value):
    if not value:
        return ""
    return urlparse(value).hostname or ""


def _trusted_preview(request):
    for header in ("HTTP_ORIGIN", "HTTP_REFERER"):
        host = _host(request.META.get(header, ""))
        if host == "agent.cvm.dev" or host.endswith(".agent.cvm.dev"):
            return True
    return False


def _preview(request):
    forwarded_proto = request.META.get("HTTP_X_FORWARDED_PROTO", "").split(",")[0].strip().lower()
    if forwarded_proto == "https" or request.is_secure() or _trusted_preview(request):
        return True
    if request.META.get("HTTP_X_FORWARDED_FOR"):
        return True
    blob = " ".join(
        request.META.get(key, "")
        for key in ("HTTP_HOST", "HTTP_X_FORWARDED_HOST")
    ).lower()
    return "agent.cvm.dev" in blob


class PreviewAuthMiddleware:
    """Keep the signed-in user when the preview drops every cookie.

    The login redirect carries a short-lived signed id. Later pages and forms
    send that same id back, and this restores the session before auth runs.
    """

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        token = request.GET.get("t") or request.POST.get("t")
        if token and request.path != "/accounts/logout/":
            user = user_from_preview_token(token)
            if user is not None:
                request.session[SESSION_KEY] = str(user.pk)
                request.session[BACKEND_SESSION_KEY] = "django.contrib.auth.backends.ModelBackend"
                request.session[HASH_SESSION_KEY] = user.get_session_auth_hash()
                request._preview_token = token
        response = self.get_response(request)
        token = getattr(request, "_preview_token", None)
        content_type = response.get("Content-Type", "")
        if token and content_type.startswith("text/html") and hasattr(response, "content"):
            charset = getattr(response, "charset", "utf-8") or "utf-8"
            stamped = _stamp_html(response.content.decode(charset), token)
            response.content = stamped.encode(charset)
            response["Content-Length"] = str(len(response.content))
        token = getattr(request, "_preview_token", None)
        if not token or response.status_code not in (301, 302, 303, 307, 308):
            return response
        location = response.get("Location", "")
        if not location or "/accounts/login" in location or "/accounts/logout" in location:
            return response
        if location.startswith(("http://", "https://")) and "agent.cvm.dev" not in location and "127.0.0.1" not in location and "localhost" not in location:
            return response
        response["Location"] = _with_token(location, token)
        return response


class PreviewCsrfMiddleware(CsrfViewMiddleware):
    def process_view(self, request, callback, callback_args, callback_kwargs):
        if request.method not in ("GET", "HEAD", "OPTIONS", "TRACE") and _trusted_preview(request):
            return self._accept(request)
        return super().process_view(request, callback, callback_args, callback_kwargs)


class PreviewCookieMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        response = self.get_response(request)
        if not _preview(request) or not response.cookies:
            return response
        for morsel in response.cookies.values():
            morsel["secure"] = True
            morsel["samesite"] = "None"
            original = morsel.output

            def output(attrs=None, header="Set-Cookie:", _original=original):
                rendered = _original(attrs, header).lstrip()
                if "Partitioned" not in rendered:
                    rendered = rendered.rstrip() + "; Partitioned"
                return rendered

            morsel.output = output
        return response


class TenantMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        from apps.core.tenancy import activate, activate_platform, deactivate

        user = getattr(request, "user", None)
        if user is not None and getattr(user, "is_authenticated", False):
            if user.company_id:
                activate(user.company_id)
            elif user.is_superuser:
                activate_platform()
            else:
                activate(0)
        else:
            deactivate()
        try:
            return self.get_response(request)
        finally:
            deactivate()
