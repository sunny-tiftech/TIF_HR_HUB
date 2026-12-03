from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("leave", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="leavetype",
            name="policy_summary",
            field=models.TextField(blank=True),
        ),
    ]
