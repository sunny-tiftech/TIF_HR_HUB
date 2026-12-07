from django.contrib.auth.views import LogoutView
from django.urls import path

from apps.accounts.views import EmailLoginView, change_password, forgot_password, google_callback, google_login, reset_password

app_name = "accounts"

urlpatterns = [
    path("login/", EmailLoginView.as_view(), name="login"),
    path("forgot/", forgot_password, name="forgot"),
    path("reset/<str:token>/", reset_password, name="reset"),
    path("google/", google_login, name="google_login"),
    path("google/callback/", google_callback, name="google_callback"),
    path("password/", change_password, name="password"),
    path("logout/", LogoutView.as_view(), name="logout"),
]
