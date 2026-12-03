from django.urls import path

from apps.engage import views

app_name = "engage"

urlpatterns = [
    path("", views.wall, name="wall"),
    path("polls/", views.polls, name="polls"),
    path("praise/", views.praise, name="praise"),
    path("praise/new/", views.praise_new, name="praise_new"),
    path("surveys/", views.surveys, name="surveys"),
    path("surveys/<int:pk>/", views.survey_detail, name="survey"),
]
