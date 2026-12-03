from django.contrib.auth.views import LogoutView
from django.urls import path

from apps.accounts.views import EmailLoginView, google_callback, google_login

app_name = "accounts"

urlpatterns = [
    path("login/", EmailLoginView.as_view(), name="login"),
    path("google/", google_login, name="google_login"),
    path("google/callback/", google_callback, name="google_callback"),
    path("logout/", LogoutView.as_view(), name="logout"),
]
