from django.urls import path

from apps.portal import me_views

app_name = "me"

urlpatterns = [
    path("attendance/", me_views.attendance, name="attendance"),
    path("leave/", me_views.leave, name="leave"),
    path("timesheet/", me_views.timesheet, name="timesheet"),
    path("finances/", me_views.finances, name="finances"),
    path("performance/", me_views.performance, name="performance"),
    path("expenses/", me_views.expenses, name="expenses"),
    path("documents/", me_views.documents, name="documents"),
    path("profile/", me_views.profile, name="profile"),
]
