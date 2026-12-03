from django.urls import path

from apps.portal import report_views

app_name = "reports"

urlpatterns = [
    path("", report_views.library, name="library"),
]
