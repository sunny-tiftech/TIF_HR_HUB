from django.urls import path

from apps.learn import views

app_name = "learn"

urlpatterns = [
    path("", views.catalog, name="catalog"),
    path("mine/", views.mine, name="mine"),
    path("courses/<int:pk>/", views.course, name="course"),
]
