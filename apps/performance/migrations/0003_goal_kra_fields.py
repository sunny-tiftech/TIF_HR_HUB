from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("performance", "0002_feedback_kind_agendatemplate"),
    ]

    operations = [
        migrations.AddField(model_name="goal", name="kra_type", field=models.CharField(choices=[("individual", "Individual"), ("department", "Department"), ("company", "Company")], default="individual", max_length=20)),
        migrations.AddField(model_name="goal", name="timeframe_year", field=models.PositiveSmallIntegerField(default=2026)),
        migrations.AddField(model_name="goal", name="include_in_reviews", field=models.BooleanField(default=True)),
        migrations.AddField(model_name="goal", name="progress_type", field=models.CharField(choices=[("percentage", "Percentage"), ("number", "Number"), ("completed", "Completed")], default="percentage", max_length=20)),
        migrations.AddField(model_name="goal", name="start_value", field=models.DecimalField(decimal_places=2, default=0, max_digits=10)),
        migrations.AddField(model_name="goal", name="end_value", field=models.DecimalField(decimal_places=2, default=100, max_digits=10)),
        migrations.AddField(model_name="goal", name="direction", field=models.CharField(choices=[("increase", "Increase from"), ("decrease", "Decrease from")], default="increase", max_length=20)),
        migrations.AddField(model_name="goal", name="auto_update", field=models.BooleanField(default=False)),
        migrations.AddField(model_name="goal", name="tags", field=models.CharField(blank=True, max_length=200)),
        migrations.AddField(model_name="goal", name="is_private", field=models.BooleanField(default=False)),
    ]
