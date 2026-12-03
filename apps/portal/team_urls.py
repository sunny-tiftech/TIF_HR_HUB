from django.urls import path

from apps.portal import team_views

app_name = "team"

urlpatterns = [
    path("", team_views.summary, name="summary"),
    path("attendance/", team_views.attendance, name="attendance"),
    path("leave/", team_views.leave, name="leave"),
    path("timesheets/", team_views.timesheets, name="timesheets"),
    path("expenses/", team_views.expenses, name="expenses"),
    path("profile-changes/", team_views.profile_changes, name="profile_changes"),
    path("performance/", team_views.performance, name="performance"),
]
