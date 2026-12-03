from decimal import Decimal

GROUP_LIMIT = {"80c": Decimal("150000")}

DECLARATION_TABS = [
    ("summary", "My Declarations"),
    ("80c", "1.5 Lac Deductions"),
    ("other", "Other Deductions"),
    ("allowance", "Tax Saving Allowances"),
    ("house", "House Property"),
    ("income", "Income & TDS/TCS From Other Sources"),
]

ITEMS = [
    {"code": "80c-ppf", "group": "80c", "section": "80C", "name": "PPF", "limit": None, "auto": False},
    {"code": "80c-scss", "group": "80c", "section": "80C", "name": "Senior Citizen Savings Scheme", "limit": None, "auto": False},
    {"code": "80c-hl-principal", "group": "80c", "section": "80C", "name": "Housing Loan (Principal)", "limit": None, "auto": False},
    {"code": "80c-mf", "group": "80c", "section": "80C", "name": "Mutual Fund", "limit": None, "auto": False},
    {"code": "80c-nsc", "group": "80c", "section": "80C", "name": "National Saving Certificate", "limit": None, "auto": False},
    {"code": "80c-lic", "group": "80c", "section": "80C", "name": "Life Insurance Policy", "limit": None, "auto": False},
    {"code": "80c-tuition", "group": "80c", "section": "80C", "name": "Education Tuition Fees", "limit": None, "auto": False},
    {"code": "80c-fd", "group": "80c", "section": "80C", "name": "Schedule Bank FD", "limit": None, "auto": False},
    {"code": "80c-post", "group": "80c", "section": "80C", "name": "Post Office Time Deposit", "limit": None, "auto": False},
    {"code": "80c-annuity", "group": "80c", "section": "80C", "name": "Deferred Annuity", "limit": None, "auto": False},
    {"code": "80c-super", "group": "80c", "section": "80C", "name": "Super Annuation", "limit": None, "auto": False},
    {"code": "80c-nabard", "group": "80c", "section": "80C", "name": "NABARD notified bonds", "limit": None, "auto": False},
    {"code": "80c-ssy", "group": "80c", "section": "80C", "name": "Sukanya Samriddhi Yojna", "limit": None, "auto": False},
    {"code": "80c-other", "group": "80c", "section": "80C", "name": "Other", "limit": None, "auto": False},
    {"code": "via-80ccd1b", "group": "other", "section": "80CCD(1B)", "name": "NPS Employee Contribution", "limit": Decimal("50000"), "auto": False},
    {"code": "via-80ccd2", "group": "other", "section": "80CCD(2)", "name": "NPS Employer Contribution", "limit": None, "auto": True},
    {"code": "via-80d-self", "group": "other", "section": "80D", "name": "Medical Insurance Premium", "limit": Decimal("25000"), "auto": False},
    {"code": "via-80d-check", "group": "other", "section": "80D", "name": "Preventive Health Check-up", "limit": Decimal("5000"), "auto": False},
    {"code": "via-80d-parents", "group": "other", "section": "80D", "name": "Parents Medical Insurance Premium", "limit": Decimal("25000"), "auto": False},
    {"code": "via-80d-parents-check", "group": "other", "section": "80D", "name": "Parents Preventive Health Check-up", "limit": Decimal("5000"), "auto": False},
    {"code": "via-80dd", "group": "other", "section": "80DD", "name": "Medical Expenditure for a Handicapped Relative", "limit": Decimal("125000"), "auto": False},
    {"code": "via-80ddb", "group": "other", "section": "80DDB", "name": "Medical Expenditure on Self or Dependent", "limit": Decimal("100000"), "auto": False},
    {"code": "via-80e", "group": "other", "section": "80E", "name": "Repayment of Interest on Higher Education Loan", "limit": None, "auto": False},
    {"code": "via-80ee", "group": "other", "section": "80EE", "name": "Home Loan Interest for First Time Home Owners", "limit": Decimal("50000"), "auto": False},
    {"code": "via-80eea", "group": "other", "section": "80EEA", "name": "Interest on loan for acquiring residential house property", "limit": Decimal("150000"), "auto": False},
    {"code": "via-80eeb", "group": "other", "section": "80EEB", "name": "Interest on loan for acquiring Electric Vehicle", "limit": Decimal("150000"), "auto": False},
    {"code": "via-80g-100", "group": "other", "section": "80G", "name": "Donations towards Social Causes (100% deduction)", "limit": None, "auto": False},
    {"code": "via-80g-50", "group": "other", "section": "80G", "name": "Donations towards Social Causes (50% deduction)", "limit": None, "auto": False},
    {"code": "via-80gga", "group": "other", "section": "80GGA", "name": "Donation for Research or Rural development", "limit": None, "auto": False},
    {"code": "via-80ggc", "group": "other", "section": "80GGC", "name": "Donations to political parties", "limit": None, "auto": False},
    {"code": "via-80gqb", "group": "other", "section": "80QQB", "name": "Royalty on book", "limit": Decimal("300000"), "auto": False},
    {"code": "via-80rrb", "group": "other", "section": "80RRB", "name": "Royalty on patent", "limit": Decimal("300000"), "auto": False},
    {"code": "via-80tta", "group": "other", "section": "80TTA", "name": "Savings account interest", "limit": Decimal("10000"), "auto": False},
    {"code": "via-80ttb", "group": "other", "section": "80TTB", "name": "Savings account interest (Senior Citizens)", "limit": Decimal("50000"), "auto": False},
    {"code": "via-80u", "group": "other", "section": "80U", "name": "Deduction with respect to Person suffering from Physical Disability", "limit": Decimal("125000"), "auto": False},
]

ITEM_BY_CODE = {item["code"]: item for item in ITEMS}


def items_for(group):
    return [item for item in ITEMS if item["group"] == group]
