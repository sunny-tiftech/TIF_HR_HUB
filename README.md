# TIF HR HUB

HR portal for **TIF Technologies**. Employees, managers, and HR use the same login for attendance, leave, payroll, performance, hiring, expenses, projects, assets, and helpdesk.

The menus follow the modules a Keka-style HR suite exposes: Home, Inbox, Me, My Team, Org, Time (leave and attendance), Payroll, Performance, Engage, Hire, Learn, Projects, Assets, Helpdesk, Expenses, Reports, and Settings. Each area has its own submenu, and the busy screens (inbox, attendance, leave, finances, payroll run, employee profile, reports) have internal tabs.

Records live in **MySQL** as normal rows: a payslip is a header plus component lines, a leave balance is its own row per person and year, and a salary is a structure plus amount lines. Nothing is stored as a JSON document.

This environment did not sign in to the company Keka tenant. Google sign-in needs the account holder's own session, and the portal was not given a way to change that account. The sample workforce is fictional.

## Run it

MySQL 8, then:

```sql
CREATE DATABASE tif_hrms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'tifhrms'@'127.0.0.1' IDENTIFIED BY 'tifhrms_local';
GRANT ALL PRIVILEGES ON tif_hrms.* TO 'tifhrms'@'127.0.0.1';
```

```bash
cd tif_hrms
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py seed_hrms
python manage.py runserver 0.0.0.0:8747
```

Open http://127.0.0.1:8747

| Person | Email | Role | What they see |
| --- | --- | --- | --- |
| Platform super admin | platform@hrms.local | Platform | Organizations only. Password `Platform@123` |
| Sunny Rao | sunny@tiftechnologies.com | Global Admin | Every menu for TIF Technologies |
| Meera Iyer | meera.iyer@tiftechnologies.com | Executive | People, payroll view, performance, hiring, reports |
| Rohan Gupta | rohan.gupta@tiftechnologies.com | HR Manager | People, leave, attendance, hiring, settings. No payroll run |
| Priya Nair | priya.nair@tiftechnologies.com | Payroll Admin | Payroll run and settings |
| Dev Patel | dev.patel@tiftechnologies.com | Finance | Expenses, payroll view, reports |
| Aisha Khan | aisha.khan@tiftechnologies.com | Manager | Her team, approvals, no payroll run |
| Kabir Shah | kabir.shah@tiftechnologies.com | Employee | Me, inbox, directory |

Password for the sample people: `Welcome@123`. Settings → Users adds a login and changes its role. A legal-entity login is bound to one organization. The platform login has no organization; it creates organizations and their first admin. Existing rows are attached to TIF Technologies by `python manage.py migrate`, and the same data change is in `scripts/link_tif_technologies.sql`.

## Mail

Password reset and leave, holiday, and announcement notices use the mail settings in `.env`. Copy the keys from `.env.example`. Leave `EMAIL_HOST` empty and the reset link stays on the forgot-password page. Fill in the host, port, username, and password to send mail. For Gmail, use `smtp.gmail.com`, port `587`, `EMAIL_USE_TLS=1`, and an app password.

`python manage.py test apps.payroll` checks the CTC split and income-tax slabs. Monthly tax is an estimate under the new regime for FY 2026-27. It is not a Form 16.
