from django.urls import path

from apps.attendance import views

app_name = "attendance"

urlpatterns = [
    path("", views.overview, name="overview"),
    path("logs/", views.logs, name="logs"),
    path("shifts/", views.shifts, name="shifts"),
    path("assignments/", views.assignments, name="assignments"),
    path("weekly-offs/", views.weekly_offs, name="weekly_offs"),
    path("regularization/", views.regularization, name="regularization"),
    path("remote/", views.remote, name="remote"),
    path("partial/", views.partial, name="partial"),
    path("overtime/", views.overtime, name="overtime"),
    path("penalization/", views.penalization, name="penalization"),
    path("holidays/", views.holidays, name="holidays"),
    path("capture/", views.capture, name="capture"),
    path("clock/", views.clock, name="clock"),
    path("regularization/new/", views.request_regularization, name="request_regularization"),
    path("remote/new/", views.request_remote, name="request_remote"),
    path("partial/new/", views.request_partial, name="request_partial"),
    path("overtime/new/", views.request_overtime, name="request_overtime"),
    path("regularization/<int:pk>/decide/", views.decide_regularization, name="decide_regularization"),
    path("remote/<int:pk>/decide/", views.decide_remote, name="decide_remote"),
    path("partial/<int:pk>/decide/", views.decide_partial, name="decide_partial"),
    path("overtime/<int:pk>/decide/", views.decide_overtime, name="decide_overtime"),
]
