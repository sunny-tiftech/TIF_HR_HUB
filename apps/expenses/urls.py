from django.urls import path

from apps.expenses import views

app_name = "expenses"

urlpatterns = [
    path("", views.mine, name="mine"),
    path("new/", views.new, name="new"),
    path("approvals/", views.approvals, name="approvals"),
    path("advances/", views.advances, name="advances"),
    path("advances/new/", views.advance_new, name="advance_new"),
    path("travel/", views.travel, name="travel"),
    path("travel/new/", views.travel_new, name="travel_new"),
    path("categories/", views.categories, name="categories"),
    path("policies/", views.policies, name="policies"),
    path("<int:pk>/", views.claim, name="claim"),
    path("<int:pk>/decide/", views.decide, name="decide"),
]
