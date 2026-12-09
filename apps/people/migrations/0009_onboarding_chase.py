from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("people", "0008_profile_sections"),
    ]

    operations = [
        migrations.AddField(
            model_name="onboardingtask",
            name="escalated_on",
            field=models.DateField(blank=True, null=True),
        ),
        migrations.AddField(
            model_name="onboardingtask",
            name="reminded_on",
            field=models.DateField(blank=True, null=True),
        ),
    ]
