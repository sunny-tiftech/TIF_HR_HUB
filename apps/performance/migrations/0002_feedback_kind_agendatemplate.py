import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("people", "0001_initial"),
        ("performance", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="feedback",
            name="kind",
            field=models.CharField(choices=[("praise", "Praise"), ("feedback", "Feedback")], default="feedback", max_length=20),
        ),
        migrations.CreateModel(
            name="AgendaTemplate",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("title", models.CharField(max_length=140)),
                ("body", models.TextField(blank=True)),
                ("owner", models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.CASCADE, related_name="agenda_templates", to="people.employee")),
            ],
            options={"abstract": False},
        ),
    ]
