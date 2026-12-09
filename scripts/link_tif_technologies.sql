-- Link every existing row to TIF Technologies and add the platform login.
--
-- Run this only after the company columns exist:
--   python manage.py migrate
-- The migration organization.0005_link_tif_technologies already applies the same
-- data change. These statements are safe to run again: they fill only rows
-- whose company is still empty, and they insert the platform login only when
-- that email is missing.
--
-- Platform login (no organization): platform@hrms.local / Platform@123
-- TIF legal-entity admin stays sunny@tiftechnologies.com on TIF Technologies.

UPDATE organization_company
SET code = 'tif-technologies',
    name = IF(name IS NULL OR name = '', 'TIF Technologies', name)
WHERE id = (
    SELECT id FROM (
        SELECT id FROM organization_company ORDER BY id LIMIT 1
    ) AS first_company
)
  AND (code IS NULL OR code = '');

UPDATE accounts_user
SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1)
WHERE company_id IS NULL
  AND email <> 'platform@hrms.local';

UPDATE assets_assetcategory SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE chat_conversation SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE engage_survey SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE expenses_expensecategory SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE helpdesk_ticketcategory SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE hiring_candidate SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE hiring_jobopening SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE learn_coursecategory SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE leave_leavetype SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_businessunit SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_capturesetting SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_companydocument SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_costcenter SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_department SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_designation SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_emailtemplate SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_holidaycalendar SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_location SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_overtimepolicy SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_penalizationpolicy SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_shift SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE organization_weeklyoffpattern SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_incometaxslab SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_paygroup SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_professionaltaxslab SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_salarycomponent SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_salarystructure SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE payroll_statutoryconfig SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE people_employee SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE performance_reviewcycle SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE performance_skill SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;
UPDATE psa_client SET company_id = (SELECT id FROM organization_company WHERE code = 'tif-technologies' ORDER BY id LIMIT 1) WHERE company_id IS NULL;

INSERT INTO accounts_user (
    password,
    last_login,
    is_superuser,
    username,
    first_name,
    last_name,
    is_staff,
    is_active,
    date_joined,
    email,
    company_id
)
SELECT
    'pbkdf2_sha256$870000$SI7tUBMlg1fkmBh0ul6qpC$aWyRpEQAPcBk7gdLP162XnUucN4gqpK7Db8oW5QE4DQ=',
    NULL,
    1,
    'platform@hrms.local',
    'Platform',
    'Admin',
    1,
    1,
    UTC_TIMESTAMP(),
    'platform@hrms.local',
    NULL
WHERE NOT EXISTS (
    SELECT 1 FROM accounts_user WHERE email = 'platform@hrms.local'
);
