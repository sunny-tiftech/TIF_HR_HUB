from django.urls import path

from apps.portal import settings_views

app_name = "settings"

urlpatterns = [
    path("", settings_views.organization, name="organization"),
    path("roles/", settings_views.roles, name="roles"),
    path("users/", settings_views.users, name="users"),
    path("leave/", settings_views.leave, name="leave"),
    path("attendance/", settings_views.attendance, name="attendance"),
    path("payroll/", settings_views.payroll, name="payroll"),
    path("festivals/", settings_views.festivals, name="festivals"),
    path("emails/", settings_views.emails, name="emails"),
    path("documents/", settings_views.documents, name="documents"),
]
