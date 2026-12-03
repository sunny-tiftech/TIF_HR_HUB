from django import forms

from apps.core.forms import StyledForm
from apps.leave.models import LeaveRequest, LeaveType


class LeaveApplyForm(StyledForm):
    leave_type = forms.ModelChoiceField(
        queryset=LeaveType.objects.filter(code__in=["casual", "paid", "paternity", "sick", "unpaid"]),
        empty_label="Select",
        label="Select type of leave you want to apply",
    )
    start_date = forms.DateField(widget=forms.DateInput(attrs={"type": "date", "class": "input"}))
    end_date = forms.DateField(widget=forms.DateInput(attrs={"type": "date", "class": "input"}))
    session = forms.ChoiceField(choices=LeaveRequest.Session.choices)
    reason = forms.CharField(widget=forms.Textarea(attrs={"rows": 4, "class": "input"}))
