from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):

    dependencies = [
        ("people", "0003_profilechangerequest"),
        ("performance", "0003_goal_kra_fields"),
    ]

    operations = [
        migrations.CreateModel(
            name="MeetingAction",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("title", models.CharField(max_length=200)),
                ("due_date", models.DateField(blank=True, null=True)),
                ("status", models.CharField(choices=[("open", "Open"), ("done", "Done")], default="open", max_length=20)),
                ("employee", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="meeting_actions", to="people.employee")),
                ("meeting", models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name="actions", to="performance.oneonone")),
            ],
            options={"ordering": ["due_date", "title"]},
        ),
        migrations.CreateModel(
            name="CompetencyRequest",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("requested_level", models.PositiveSmallIntegerField(default=1)),
                ("status", models.CharField(choices=[("pending", "Pending"), ("approved", "Approved"), ("rejected", "Rejected")], default="pending", max_length=20)),
                ("employee", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="competency_requests", to="people.employee")),
                ("reviewer", models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL, related_name="competency_reviews", to="people.employee")),
                ("skill", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="requests", to="performance.skill")),
            ],
            options={"ordering": ["-created_at"]},
        ),
    ]
