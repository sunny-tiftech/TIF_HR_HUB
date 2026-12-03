from django import forms

from apps.core.forms import StyledForm, StyledModelForm
from apps.organization.models import BusinessUnit, CostCenter, Department, Designation, Location
from apps.people.models import Employee


class EmployeeCreateForm(StyledForm):
    employee_code = forms.CharField(max_length=16)
    first_name = forms.CharField(max_length=80)
    last_name = forms.CharField(max_length=80)
    work_email = forms.EmailField()
    phone = forms.CharField(max_length=20, required=False)
    gender = forms.ChoiceField(choices=Employee.Gender.choices)
    date_of_joining = forms.DateField(widget=forms.DateInput(attrs={"type": "date", "class": "input"}))
    employment_status = forms.ChoiceField(choices=Employee.Status.choices)
    employment_type = forms.ChoiceField(choices=Employee.Kind.choices)
    department = forms.ModelChoiceField(queryset=Department.objects.all())
    designation = forms.ModelChoiceField(queryset=Designation.objects.all())
    location = forms.ModelChoiceField(queryset=Location.objects.all())
    business_unit = forms.ModelChoiceField(queryset=BusinessUnit.objects.all())
    cost_center = forms.ModelChoiceField(queryset=CostCenter.objects.all())
    manager = forms.ModelChoiceField(queryset=Employee.objects.all(), required=False)
    annual_ctc = forms.DecimalField(min_value=0, decimal_places=2, max_digits=12, help_text="Annual CTC in rupees")


class ProfileForm(StyledModelForm):
    class Meta:
        model = Employee
        fields = ["phone", "personal_email"]
