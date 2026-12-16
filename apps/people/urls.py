from django.urls import path

from apps.assets import org_views as org_assets
from apps.people import views

app_name = "people"

urlpatterns = [
    path("people/", views.directory, name="directory"),
    path("people/new/", views.employee_new, name="new"),
    path("people/new/title/", views.add_job_title, name="add_title"),
    path("people/<str:code>/", views.employee_detail, name="employee"),
    path("people/<str:code>/documents/", views.upload_document, name="upload_document"),
    path("people/<str:code>/uan/", views.save_uan, name="save_uan"),
    path("people/<str:code>/about/", views.save_summary, name="save_summary"),
    path("people/<str:code>/education/", views.save_education, name="save_education"),
    path("people/<str:code>/assets/<int:pk>/acknowledge/", views.acknowledge_asset, name="acknowledge_asset"),
    path("people/<str:code>/assets/damage/", views.add_damage_charge, name="add_damage_charge"),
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
