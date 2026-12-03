from django.urls import path

from apps.hiring import views

app_name = "hiring"

urlpatterns = [
    path("", views.overview, name="overview"),
    path("jobs/", views.jobs, name="jobs"),
    path("jobs/new/", views.job_new, name="job_new"),
    path("jobs/<int:pk>/", views.job_detail, name="job"),
    path("candidates/", views.candidates, name="candidates"),
    path("candidates/new/", views.candidate_new, name="candidate_new"),
    path("candidates/<int:pk>/move/", views.move, name="move"),
    path("interviews/", views.interviews, name="interviews"),
    path("offers/", views.offers, name="offers"),
    path("offers/<int:pk>/", views.offer_action, name="offer_action"),
    path("pool/", views.pool, name="pool"),
]
