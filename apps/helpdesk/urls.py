from django.urls import path

from apps.helpdesk import views

app_name = "helpdesk"

urlpatterns = [
    path("", views.mine, name="mine"),
    path("all/", views.all_tickets, name="all"),
    path("categories/", views.categories, name="categories"),
    path("new/", views.new, name="new"),
    path("<str:number>/", views.ticket, name="ticket"),
]
