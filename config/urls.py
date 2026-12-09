from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.shortcuts import render
from django.urls import include, path
from django.views.generic import RedirectView


def permission_denied(request, exception):
    return render(request, "403.html", {"page_title": "No access"}, status=403)


def page_not_found(request, exception):
    return render(request, "404.html", {"page_title": "Not found"}, status=404)


handler403 = permission_denied
handler404 = page_not_found

urlpatterns = [
    path("favicon.ico", RedirectView.as_view(url="/static/brand/favicon.ico", permanent=False)),
    path("admin/", admin.site.urls),
    path("accounts/", include("apps.accounts.urls")),
    path("me/", include("apps.portal.me_urls")),
    path("team/", include("apps.portal.team_urls")),
    path("org/", include("apps.people.urls")),
    path("platform/", include("apps.organization.urls")),
    path("time/", include("apps.attendance.urls")),
    path("leave/", include("apps.leave.urls")),
    path("payroll/", include("apps.payroll.urls")),
    path("performance/", include("apps.performance.urls")),
    path("engage/", include("apps.engage.urls")),
    path("chat/", include("apps.chat.urls")),
    path("hire/", include("apps.hiring.urls")),
    path("learn/", include("apps.learn.urls")),
    path("projects/", include("apps.psa.urls")),
    path("assets/", include("apps.assets.urls")),
    path("helpdesk/", include("apps.helpdesk.urls")),
    path("expenses/", include("apps.expenses.urls")),
    path("reports/", include("apps.portal.report_urls")),
    path("settings/", include("apps.portal.settings_urls")),
    path("", include("apps.portal.urls")),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)

admin.site.site_header = "TIF HR HUB"
admin.site.site_title = "TIF HR HUB"
