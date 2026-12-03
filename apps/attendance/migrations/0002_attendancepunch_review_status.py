from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("attendance", "0001_initial"),
    ]

    operations = [
        migrations.AddField(
            model_name="attendancepunch",
            name="review_status",
            field=models.CharField(default="approved", max_length=20),
        ),
    ]
