from django.contrib import admin

from apps.chat.models import Conversation, ConversationMember, Message


class MemberInline(admin.TabularInline):
    model = ConversationMember
    extra = 0


class MessageInline(admin.TabularInline):
    model = Message
    extra = 0
    fields = ("sender", "body", "attachment_name", "created_at")
    readonly_fields = ("created_at",)


@admin.register(Conversation)
class ConversationAdmin(admin.ModelAdmin):
    list_display = ("pair_key", "updated_at")
    inlines = [MemberInline, MessageInline]


@admin.register(Message)
class MessageAdmin(admin.ModelAdmin):
    list_display = ("sender", "conversation", "created_at")
    search_fields = ("body", "sender__first_name", "sender__last_name")
