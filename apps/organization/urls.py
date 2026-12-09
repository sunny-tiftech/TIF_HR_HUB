from django.urls import path

from apps.organization import company_views

app_name = "organization"

urlpatterns = [
    path("companies/", company_views.companies, name="companies"),
]
