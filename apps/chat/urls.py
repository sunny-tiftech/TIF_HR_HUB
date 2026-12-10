from django.urls import path

from apps.chat import views

app_name = "chat"

urlpatterns = [
    path("", views.home, name="home"),
    path("with/<int:employee_id>/", views.start, name="start"),
    path("<int:pk>/", views.thread, name="thread"),
    path("<int:pk>/poll/", views.poll, name="poll"),
    path("file/<int:pk>/", views.file, name="file"),
]
