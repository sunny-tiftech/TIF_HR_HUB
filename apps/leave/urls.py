from django.urls import path

from apps.leave import views

app_name = "leave"

urlpatterns = [
    path("types/", views.types, name="types"),
    path("balances/", views.balances, name="balances"),
    path("requests/", views.requests, name="requests"),
    path("apply/", views.apply, name="apply"),
    path("<int:pk>/decide/", views.decide, name="decide"),
    path("grant/", views.grant, name="grant"),
]
