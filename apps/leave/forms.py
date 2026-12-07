from django import forms

from apps.core.forms import StyledForm
from apps.leave.models import LeaveRequest, LeaveType


class LeaveApplyForm(StyledForm):
    leave_type = forms.ModelChoiceField(
        queryset=LeaveType.objects.none(),
        empty_label="Select",
        label="Select type of leave you want to apply",
    )
    start_date = forms.DateField(widget=forms.DateInput(attrs={"type": "date", "class": "input"}))
    end_date = forms.DateField(widget=forms.DateInput(attrs={"type": "date", "class": "input"}))
    session = forms.ChoiceField(choices=LeaveRequest.Session.choices)
    reason = forms.CharField(widget=forms.Textarea(attrs={"rows": 4, "class": "input"}))

    def __init__(self, *args, employee=None, **kwargs):
        super().__init__(*args, **kwargs)
        from apps.leave.services import ensure_statutory_types

        ensure_statutory_types()
        codes = ["casual", "paid", "sick", "unpaid", "comp_off"]
        gender = getattr(employee, "gender", "")
        if gender == "female":
            codes.append("maternity")
        elif gender == "male":
            codes.append("paternity")
        self.fields["leave_type"].queryset = LeaveType.objects.filter(code__in=codes).order_by("name")

    def clean_reason(self):
        reason = (self.cleaned_data.get("reason") or "").strip()
        if sum(char.isalnum() for char in reason) < 3:
            raise forms.ValidationError("Write a short reason. A dot or a blank line is not enough.")
        return reason

    def clean(self):
        cleaned = super().clean()
        start = cleaned.get("start_date")
        end = cleaned.get("end_date")
        if start and end and end < start:
            self.add_error("end_date", "The end date has to be on or after the start date.")
        return cleaned
