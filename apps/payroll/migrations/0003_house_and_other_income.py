import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("payroll", "0002_my_pay"),
        ("people", "0003_profilechangerequest"),
    ]

    operations = [
        migrations.CreateModel(
            name="HouseResidence",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("fiscal_year", models.CharField(max_length=9)),
                ("kind", models.CharField(max_length=20)),
                ("address_line", models.CharField(max_length=160)),
                ("city", models.CharField(blank=True, max_length=80)),
                ("annual_amount", models.DecimalField(decimal_places=2, default=0, max_digits=12)),
                ("holder_name", models.CharField(blank=True, max_length=80)),
                ("employee", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="house_residences", to="people.employee")),
            ],
            options={"ordering": ["kind", "id"]},
        ),
        migrations.CreateModel(
            name="OtherSourceIncome",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
                ("updated_at", models.DateTimeField(auto_now=True)),
                ("fiscal_year", models.CharField(max_length=9)),
                ("particulars", models.CharField(max_length=120)),
                ("amount", models.DecimalField(decimal_places=2, default=0, max_digits=12)),
                ("tds_amount", models.DecimalField(decimal_places=2, default=0, max_digits=12)),
                ("employee", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="other_source_incomes", to="people.employee")),
            ],
            options={"ordering": ["id"]},
        ),
    ]
