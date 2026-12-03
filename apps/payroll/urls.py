from django.urls import path

from apps.payroll import my_pay, views

app_name = "payroll"

urlpatterns = [
    path("summary/", my_pay.summary, name="summary"),
    path("my-pay/", my_pay.my_pay, name="my_pay"),
    path("manage-tax/", my_pay.manage_tax, name="manage_tax"),
    path("slip/<int:year>/<int:month>/", my_pay.slip_sheet, name="slip_sheet"),
    path("form16/<str:fiscal>/", my_pay.form16_sheet, name="form16_sheet"),
    path("", views.run, name="run"),
    path("cycle/<int:pk>/", views.cycle, name="cycle"),
    path("cycle/<int:pk>/action/", views.cycle_action, name="cycle_action"),
    path("groups/", views.groups, name="groups"),
    path("components/", views.components, name="components"),
    path("structures/", views.structures, name="structures"),
    path("salaries/", views.salaries, name="salaries"),
    path("bonuses/", views.bonuses, name="bonuses"),
    path("revisions/", views.revisions, name="revisions"),
    path("loans/", views.loans, name="loans"),
    path("adhoc/", views.adhoc, name="adhoc"),
    path("payslips/", views.payslips, name="payslips"),
    path("payslips/<int:pk>/", views.payslip_detail, name="payslip"),
    path("settlements/", views.settlements, name="settlements"),
    path("statutory/", views.statutory, name="statutory"),
]
