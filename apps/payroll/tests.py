from datetime import date
from decimal import Decimal

from django.contrib.auth import get_user_model
from django.test import TestCase

from apps.organization.models import BusinessUnit, CostCenter, Department, Designation, Location
from apps.payroll.models import IncomeTaxSlab, PayGroup, PayrollCycle, PayrollInput, SalaryComponent, SalaryStructure, StatutoryConfig
from apps.payroll.services import annual_income_tax, assign_salary, compute_pay, split_ctc
from apps.people.models import Employee


class PayrollMathTests(TestCase):
    def test_ctc_split_adds_back_to_monthly_ctc(self):
        parts = split_ctc(Decimal("1200000"))
        total = parts["basic"] + parts["hra"] + parts["medical"] + parts["conveyance"] + parts["special"]
        self.assertEqual(total, parts["monthly_ctc"])
        self.assertEqual(parts["monthly_ctc"], Decimal("100000.00"))
        self.assertEqual(parts["basic"], Decimal("50000.00"))

    def test_new_regime_tax_for_known_income(self):
        for order, cap, rate in [(1, 400000, 0), (2, 800000, 5), (3, 1200000, 10), (4, 1600000, 15), (5, 2000000, 20), (6, 2400000, 25), (7, 999999999, 30)]:
            IncomeTaxSlab.objects.create(regime="new", fiscal_year="2026-27", upto_amount=cap, rate_percent=rate, sort_order=order)
        StatutoryConfig.objects.create(fiscal_year="2026-27")
        self.assertEqual(annual_income_tax(Decimal("1101000"), "2026-27"), Decimal("52104.00"))

    def test_monthly_pay_without_lop(self):
        StatutoryConfig.objects.create(fiscal_year="2026-27")
        for order, cap, rate in [(1, 400000, 0), (2, 800000, 5), (3, 1200000, 10), (4, 1600000, 15), (5, 2000000, 20), (6, 2400000, 25), (7, 999999999, 30)]:
            IncomeTaxSlab.objects.create(regime="new", fiscal_year="2026-27", upto_amount=cap, rate_percent=rate, sort_order=order)
        for code, name, kind, order in [
            ("basic", "Basic", "earning", 1),
            ("hra", "HRA", "earning", 2),
            ("special", "Special", "earning", 3),
            ("pf_er", "PF employer", "employer", 4),
            ("pf_ee", "PF", "deduction", 5),
            ("pt", "PT", "deduction", 6),
            ("tds", "TDS", "deduction", 7),
        ]:
            SalaryComponent.objects.create(code=code, name=name, kind=kind, display_order=order, is_taxable=True)
        structure = SalaryStructure.objects.create(name="Standard")
        group = PayGroup.objects.create(name="Monthly", state_for_pt="Telangana", is_default=True)
        unit = BusinessUnit.objects.create(name="Product", code="PROD")
        dept = Department.objects.create(name="Engineering", code="ENG", business_unit=unit)
        title = Designation.objects.create(name="Engineer")
        location = Location.objects.create(name="Hyderabad", code="HYD", city="Hyderabad", state="Telangana")
        cost = CostCenter.objects.create(name="Eng", code="CC")
        user = get_user_model().objects.create_user("pay@tiftechnologies.com", password="Welcome@123")
        employee = Employee.objects.create(
            user=user, employee_code="TIF900", first_name="Pay", last_name="Test", work_email="pay@tiftechnologies.com",
            date_of_joining=date(2026, 4, 1), department=dept, designation=title, location=location,
            business_unit=unit, cost_center=cost,
        )
        assign_salary(employee, structure, group, Decimal("1200000"), date(2026, 4, 1))
        cycle = PayrollCycle.objects.create(pay_group=group, year=2026, month=11, start_date=date(2026, 11, 1), end_date=date(2026, 11, 30), working_days=22, status="current")
        payroll_input = PayrollInput.objects.create(cycle=cycle, employee=employee, lop_days=0)
        result = compute_pay(employee, cycle, payroll_input)
        self.assertEqual(result["gross"], Decimal("100000.00"))
        self.assertGreater(result["net"], Decimal("90000"))
        self.assertLess(result["net"], result["gross"])
