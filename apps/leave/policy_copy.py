"""Leave policy text copied from the shared Keka screenshots."""

LEGEND = (
    "- Consumed Leave Balance imported from Excel. "
    "# Carryover Leave Balance imported from Excel. "
    "## Carryover Leave Balance from year end processing. "
    "% Carryover Leave Balance from another leave type. "
    "^ Leave expired because of expiration policy. "
    "@ Earned Leave Carryover imported from Excel. "
    "$ Earned Leave Accrual Imported using Excel."
)

LEAVE_POLICY = {
    "casual": {
        "name": "Casual Leave",
        "color": "#7c6ad6",
        "summary": "Casual leave is the general leave. This leave is for an employee to attend to his/her personal tasks, etc. The leave has to be applied and approved at least 2 days in advance.",
        "available": "0.5",
        "quota_line": "You are allocated a total of 8 days of leave in a year beginning Jan 2026 till Dec 2026. You can consume this leave in the same year they are accrued/credited.",
        "extra_quota": "You are allowed to have more than annual quota of leave, if you are granted additional leave manually by your management.",
        "rows": [
            ("18 Sept 2026", "-1", "0.5"),
            ("17 Sept 2026", "-1", "1.5"),
            ("24 Jul 2026", "-1", "2.5"),
            ("23 Jul 2026", "-0.5", "3.5"),
            ("01 Jun 2026", "-1", "4"),
            ("30 May 2026", "-1", "5"),
            ("29 May 2026", "-1", "6"),
            ("15 Apr 2026", "-1", "7"),
            ("01 Jan 2026", "8", "8"),
        ],
        "apply_intro": "Casual Leave can be applied by you on your own or a manager can apply on your behalf.",
        "apply_note": "You can apply for full day, as well as half-day of Casual Leave.",
        "restrictions": [
            "For applying a leave duration of 1 or more days, you need to apply at least 2 calendar days before of which there have to be at least 1 working days.",
            "You are not allowed to apply past day leave. Your manager or HR manager can apply on your behalf.",
            "Casual Leave requires comment while applying leave.",
            "Casual Leave cannot be applied when in notice period.",
            "You can avail a maximum of 3 days of leave in a month.",
        ],
        "after_joining": "You are able to consume leave 0 days after joining date.",
        "year_end": [
            "At the end of leave calendar year which is (Dec 2026), the following policies apply.",
            "All Leave balances expire or get reset.",
            "Negative leave balances that may have accumulated for employees who have taken leave beyond their annual quota gets nullified and balance is reset to zero.",
        ],
    },
    "paid": {
        "name": "Paid Leave",
        "color": "#e06a7a",
        "summary": "This leave will be paid when not used.",
        "available": "23",
        "quota_line": "You are allocated a total of 18 days of leave in a year beginning Jan 2026 till Dec 2026. You can consume this leave in the same year they are accrued/credited.",
        "extra_quota": "You are allowed to have more than annual quota of leave, if you are granted additional leave manually by your management.",
        "rows": [
            ("01 Oct 2026", "4.5", "23"),
            ("01 Jul 2026", "4.5", "18.5"),
            ("01 Apr 2026", "4.5", "14"),
            ("01 Jan 2026 ##", "5", "9.5"),
            ("01 Jan 2026", "4.5", "4.5"),
        ],
        "accrual_note": "While your annual quota is 18, you are not eligible to consume all of those leave right away. Leave accrue at regular intervals as defined below. Accrued leave balance are the leave available for you to consume at any time.",
        "accrual_title": "Here's a view of your irregular accrual during 2023 (Expected Accrual)",
        "accrual_rows": [("First Quarter", "4.5"), ("Second Quarter", "4.5"), ("Third Quarter", "4.5"), ("Fourth Quarter", "4.5")],
        "accrual_plan": "As per your leave plan, Paid Leave accrues once every quarter on 1st. So your leave quota of 18 leave will be accrued once every quarter at the rate of 4.5 days.",
        "accrual_limit": "At any given time, you are limited to apply for those many leave that got accrued as of the date when a leave request is made and not on future day for which leave is applied. Ex:- If you are applying for a leave on March 01 for a leave on April 12th, leave accrued as of March 01 are considered.",
        "apply_intro": "Paid Leave can be applied by you on your own or a manager can apply on your behalf.",
        "apply_note": "You can apply for only full day of Paid Leave.",
        "restrictions": [
            "For applying a leave duration of 1 or more days, you need to apply at least 10 calendar days before of which there have to be at least 1 working days.",
            "You are not allowed to apply past day leave. Your manager or HR manager can apply on your behalf.",
            "Paid Leave cannot be applied when in notice period.",
        ],
        "after_joining": "You are able to consume leave 0 days after probation period. While you may not eligible to consume your leave during this period, your leave accrual happens as described in the previous section.",
        "year_end": [
            "At the end of leave calendar year which is (Dec 2026), the following policies apply.",
            "If the leave balance is more than 0 days, upto 5 days will be carried forward, and 0 days will be encashed.",
            "Negative leave balances that may have accumulated for employees who have taken leave beyond their annual quota gets nullified and balance is reset to zero.",
        ],
    },
    "maternity": {
        "name": "Maternity Leave",
        "color": "#9b4d96",
        "summary": "Statutory maternity leave of 26 weeks (182 days) under the Maternity Benefit Act, for eligible women. A woman with two or more surviving children is entitled to 12 weeks.",
        "available": "182",
        "quota_line": "Eligible women are allocated 182 days (26 weeks) of maternity leave. It is not credited to men.",
        "apply_intro": "Maternity Leave can be applied by you or by your manager.",
        "apply_note": "Maternity leave is taken in full days.",
        "restrictions": [
            "Available only to women employees.",
            "26 weeks for women with fewer than two surviving children, and 12 weeks thereafter.",
            "Maternity Leave requires a comment while applying.",
        ],
        "after_joining": "You can apply once you are eligible under the Maternity Benefit Act.",
    },
    "comp_off": {
        "name": "Comp-off",
        "color": "#5b4bd6",
        "summary": "Comp-off is not a yearly quota. Days are added to this balance only when HR grants them after you work a weekly off or holiday.",
        "available": "0",
        "quota_line": "There is no annual quota. Granted days show as accrued on the Comp-off balance and can be applied until they are used.",
        "apply_intro": "Comp-off can be applied by you or by your manager, up to the days HR has granted.",
        "apply_note": "You can apply for a full day or a half day when the balance allows it.",
        "restrictions": [
            "You cannot apply more days than the Comp-off balance.",
            "A grant expires 90 days after the day you worked.",
        ],
        "after_joining": "The balance stays at zero until HR grants comp-off.",
    },
    "paternity": {
        "name": "Paternity Leave",
        "color": "#7dae2f",
        "summary": "Male Employees will be granted paternity leave for 5 working days. The leave should be availed within three weeks' time of the birth of the child. This will be applicable up to a maximum of two confinements.",
        "available": "5",
        "quota_line": "You are allocated a total of 5 days of leave in a year beginning Jan 2026 till Dec 2026. You can consume this leave in the same year they are accrued/credited.",
        "rows": [("01 Jan 2026", "5", "5")],
        "apply_intro": "Paternity Leave can be applied by you on your own or a manager can apply on your behalf.",
        "apply_note": "You can apply for full day, as well as half-day of Paternity Leave.",
        "restrictions": [
            "For applying a leave duration of 1 or more days, you need to apply at least 30 calendar days before of which there have to be at least 22 working days.",
            "You can apply leave for a past day, but not beyond last 28 calendar days back.",
            "Paternity Leave requires comment while applying leave.",
            "Paternity Leave cannot be applied when in notice period.",
            "Paternity Leave cannot be applied more than 2 times (Leave Requests) in entire tenure.",
        ],
        "after_joining": "You are able to consume leave 0 days after joining date.",
    },
    "sick": {
        "name": "Sick Leave",
        "color": "#3aa6c9",
        "summary": "This is when an employee falls sick.",
        "available": "5",
        "quota_line": "You are allocated a total of 7 days of leave in a year beginning Jan 2026 till Dec 2026. You can consume this leave in the same year they are accrued/credited.",
        "extra_quota": "You are allowed to have more than annual quota of leave, if you are granted additional leave manually by your management.",
        "rows": [
            ("21 Sept 2026", "-1", "5"),
            ("12 Jan 2026", "-1", "6"),
            ("01 Jan 2026", "7", "7"),
        ],
        "apply_intro": "Sick Leave can be applied by you on your own or a manager can apply on your behalf.",
        "apply_note": "You can apply for full day, as well as half-day of Sick Leave.",
        "restrictions": [
            "For applying a leave duration of 1 or more days, you need to apply at least 0 calendar days before of which there have to be at least 0 working days.",
            "You can apply leave for a past day, but not beyond last 2 calendar days back.",
            "Sick Leave requires comment while applying leave.",
            "Sick Leave requires document proof, if leave request exceeds 2 calendar days.",
            "Sick Leave cannot be applied when in notice period.",
            "You can avail a maximum of 2 days of leave in a month.",
        ],
        "after_joining": "You are able to consume leave 0 days after joining date.",
        "year_end": [
            "At the end of leave calendar year which is (Dec 2026), the following policies apply.",
            "All Leave balances expire or get reset.",
            "Negative leave balances that may have accumulated for employees who have taken leave beyond their annual quota gets nullified and balance is reset to zero.",
        ],
    },
    "unpaid": {
        "name": "Unpaid Leave",
        "color": "#9d2430",
        "summary": "Loss of pay.",
        "empty": "No data to display.",
        "quota_line": "You have no upper limit on available annual leave quota.",
        "apply_intro": "Unpaid Leave can be applied by you on your own or a manager can apply on your behalf.",
        "apply_note": "You can apply for full day, as well as half-day of Unpaid Leave.",
        "restrictions": [
            "You are not allowed to apply past day leave. Your manager or HR manager can apply on your behalf.",
            "Unpaid Leave requires comment while applying leave.",
        ],
        "after_joining": "You are able to consume leave 0 days after joining date.",
    },
}
