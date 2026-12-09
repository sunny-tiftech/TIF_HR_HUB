from django.db import models

from apps.core.models import TimeStamped


class Conversation(TimeStamped):
    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    pair_key = models.CharField(max_length=80)

    class Meta:
        ordering = ["-updated_at"]
        constraints = [models.UniqueConstraint(fields=["company", "pair_key"], name="uniq_conversation_pair")]

    def __str__(self):
        return self.pair_key


class ConversationMember(models.Model):
    conversation = models.ForeignKey(Conversation, on_delete=models.CASCADE, related_name="members")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="chat_memberships")
    last_read_id = models.PositiveBigIntegerField(default=0)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["conversation", "employee"], name="uniq_chat_member"),
        ]

    def __str__(self):
        return f"{self.employee} in {self.conversation_id}"


class Message(TimeStamped):
    conversation = models.ForeignKey(Conversation, on_delete=models.CASCADE, related_name="messages")
    sender = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="chat_messages")
    body = models.TextField(max_length=2000)

    class Meta:
        ordering = ["id"]
        indexes = [models.Index(fields=["conversation", "id"])]

    def __str__(self):
        return f"{self.sender} · {self.body[:40]}"
