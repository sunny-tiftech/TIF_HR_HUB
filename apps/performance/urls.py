from django.urls import path

from apps.performance import views

app_name = "performance"

urlpatterns = [
    path("", views.overview, name="overview"),
    path("kras/", views.kras, name="kras"),
    path("meetings/", views.meetings_hub, name="meetings"),
    path("salary/", views.salary, name="salary"),
    path("competencies/", views.competencies, name="competencies"),
    path("goals/", views.goals, name="goals"),
    path("goals/new/", views.goal_new, name="goal_new"),
    path("cycles/", views.cycles, name="cycles"),
    path("reviews/", views.reviews, name="reviews"),
    path("feedback/", views.feedback, name="feedback"),
    path("plans/", views.plans, name="plans"),
    path("skills/", views.skills, name="skills"),
    path("career/", views.career, name="career"),
    path("growth/", views.growth, name="growth"),
]
