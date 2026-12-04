from django.contrib import admin

from apps.engage.models import Badge, Poll, PollOption, Praise


class PollOptionInline(admin.TabularInline):
    model = PollOption
    extra = 2


@admin.register(Poll)
class PollAdmin(admin.ModelAdmin):
    list_display = ("question", "author", "closes_on", "posted_on_wall")
    list_filter = ("posted_on_wall", "closes_on")
    search_fields = ("question", "author__first_name", "author__last_name")
    inlines = [PollOptionInline]


@admin.register(Praise)
class PraiseAdmin(admin.ModelAdmin):
    list_display = ("author", "recipient", "badge", "created_at")
    search_fields = ("message", "author__first_name", "recipient__first_name")


@admin.register(Badge)
class BadgeAdmin(admin.ModelAdmin):
    search_fields = ("name",)
