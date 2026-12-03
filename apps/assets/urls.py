from django.urls import path

from apps.assets import views

app_name = "assets"

urlpatterns = [
    path("", views.register, name="register"),
    path("assignments/", views.assignments, name="assignments"),
    path("categories/", views.categories, name="categories"),
    path("requests/", views.requests, name="requests"),
    path("requests/new/", views.request_new, name="request_new"),
    path("requests/<int:pk>/decide/", views.decide, name="decide"),
]
