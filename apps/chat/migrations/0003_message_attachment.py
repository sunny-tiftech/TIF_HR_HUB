from django.db import migrations, models

import apps.chat.models


class Migration(migrations.Migration):

    dependencies = [
        ("chat", "0002_company_scope"),
    ]

    operations = [
        migrations.AddField(
            model_name="message",
            name="attachment",
            field=models.FileField(blank=True, upload_to=apps.chat.models.chat_upload_to),
        ),
        migrations.AddField(
            model_name="message",
            name="attachment_name",
            field=models.CharField(blank=True, max_length=180),
        ),
        migrations.AlterField(
            model_name="message",
            name="body",
            field=models.TextField(blank=True, max_length=2000),
        ),
    ]
