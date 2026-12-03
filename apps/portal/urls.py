from django.urls import path

from apps.portal import views

app_name = "portal"

urlpatterns = [
    path("", views.home, name="home"),
    path("welcome/", views.welcome, name="welcome"),
    path("support/", views.support, name="support"),
    path("celebrations/", views.celebrations, name="celebrations"),
    path("inbox/", views.inbox, name="inbox"),
]
