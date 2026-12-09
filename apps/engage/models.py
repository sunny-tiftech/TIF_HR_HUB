from django.db import models

from apps.core.models import TimeStamped


class Post(TimeStamped):
    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="posts")
    body = models.TextField()
    is_pinned = models.BooleanField(default=False)

    class Meta:
        ordering = ["-is_pinned", "-created_at"]


class PostComment(TimeStamped):
    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name="comments")
    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="post_comments")
    body = models.TextField()


class PostReaction(models.Model):
    class Kind(models.TextChoices):
        LIKE = "like", "Like"
        CELEBRATE = "celebrate", "Celebrate"
        SUPPORT = "support", "Support"

    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name="reactions")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="reactions")
    kind = models.CharField(max_length=20, choices=Kind.choices, default=Kind.LIKE)

    class Meta:
        constraints = [models.UniqueConstraint(fields=["post", "employee"], name="uniq_post_reaction")]


class Badge(models.Model):
    name = models.CharField(max_length=40, unique=True)
    description = models.CharField(max_length=160)

    def __str__(self):
        return self.name


class Praise(TimeStamped):
    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="praise_given")
    recipient = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="praise_received")
    badge = models.ForeignKey(Badge, null=True, blank=True, on_delete=models.SET_NULL, related_name="praises")
    message = models.TextField()


class Poll(TimeStamped):
    author = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="polls")
    question = models.CharField(max_length=200)
    closes_on = models.DateField()
    posted_on_wall = models.BooleanField(default=True)

    def __str__(self):
        return self.question


class PollOption(models.Model):
    poll = models.ForeignKey(Poll, on_delete=models.CASCADE, related_name="options")
    label = models.CharField(max_length=120)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order"]


class PollVote(models.Model):
    poll = models.ForeignKey(Poll, on_delete=models.CASCADE, related_name="votes")
    option = models.ForeignKey(PollOption, on_delete=models.CASCADE, related_name="votes")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="poll_votes")

    class Meta:
        constraints = [models.UniqueConstraint(fields=["poll", "employee"], name="uniq_poll_vote")]


class Survey(TimeStamped):
    class Status(models.TextChoices):
        DRAFT = "draft", "Draft"
        OPEN = "open", "Open"
        CLOSED = "closed", "Closed"

    company = models.ForeignKey("organization.Company", null=True, blank=True, on_delete=models.PROTECT, related_name="+")
    title = models.CharField(max_length=160)
    description = models.TextField(blank=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.OPEN)
    closes_on = models.DateField()


class SurveyQuestion(models.Model):
    survey = models.ForeignKey(Survey, on_delete=models.CASCADE, related_name="questions")
    prompt = models.CharField(max_length=240)
    sort_order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering = ["sort_order"]


class SurveyResponse(TimeStamped):
    survey = models.ForeignKey(Survey, on_delete=models.CASCADE, related_name="responses")
    employee = models.ForeignKey("people.Employee", on_delete=models.CASCADE, related_name="survey_responses")

    class Meta:
        constraints = [models.UniqueConstraint(fields=["survey", "employee"], name="uniq_survey_response")]


class SurveyAnswer(models.Model):
    response = models.ForeignKey(SurveyResponse, on_delete=models.CASCADE, related_name="answers")
    question = models.ForeignKey(SurveyQuestion, on_delete=models.CASCADE, related_name="answers")
    score = models.PositiveSmallIntegerField()
    comment = models.CharField(max_length=240, blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(fields=["response", "question"], name="uniq_survey_answer")
        ]
