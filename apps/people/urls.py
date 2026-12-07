from django.urls import path

from apps.assets import org_views as org_assets
from apps.people import views

app_name = "people"

urlpatterns = [
    path("people/", views.directory, name="directory"),
    path("people/new/", views.employee_new, name="new"),
    path("people/<str:code>/", views.employee_detail, name="employee"),
    path("people/<str:code>/documents/", views.upload_document, name="upload_document"),
    path("people/<str:code>/uan/", views.save_uan, name="save_uan"),
    path("chart/", views.org_chart, name="org_chart"),
    path("departments/", views.departments, name="departments"),
    path("units/", views.units, name="units"),
    path("locations/", views.locations, name="locations"),
    path("titles/", views.titles, name="titles"),
    path("onboarding/", views.onboarding, name="onboarding"),
    path("exits/", views.exits, name="exits"),
    path("exits/<int:pk>/decide/", views.decide_exit, name="decide_exit"),
    path("documents/", views.documents, name="documents"),
    path("assets/", org_assets.workspace, name="org_assets"),
    path("assets/labels/", org_assets.labels, name="asset_labels"),
    path("documents/<int:pk>/", views.document_file, name="document_file"),
]
