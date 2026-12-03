from django.urls import path

from apps.psa import views

app_name = "psa"

urlpatterns = [
    path("clients/", views.clients, name="clients"),
    path("clients/new/", views.client_new, name="client_new"),
    path("new/", views.project_new, name="project_new"),
    path("", views.projects, name="projects"),
    path("<int:pk>/", views.project_detail, name="project"),
    path("timesheets/", views.timesheets, name="timesheets"),
    path("approvals/", views.approvals, name="approvals"),
    path("timesheets/<int:pk>/decide/", views.decide, name="decide"),
]
