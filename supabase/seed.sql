-- Local seed data (phase 02): the three Algonova companies, one main branch each, and their roles from the templates.
-- Runs after the migrations on `supabase db reset`. Fixed ids keep tests and screenshots stable. No users, no secrets:
-- staff accounts are created by `pnpm db:create-staff`.
begin;

insert into core.company (id, code, name_en, name_ar, legal_name_en, legal_name_ar, country, base_currency, default_language, source, parent_company_id)
values
  ('00000000-0000-4000-8000-0000000000a1', 'ALG-SA', 'Algonova — Saudi Arabia', 'Algonova — السعودية',
   'Algonova Saudi Arabia', 'Algonova السعودية', 'SA', 'SAR', 'ar', 'seed', null),
  ('00000000-0000-4000-8000-0000000000a2', 'ALG-JO', 'Algonova — Jordan', 'Algonova — الأردن',
   'Algonova Jordan', 'Algonova الأردن', 'JO', 'JOD', 'ar', 'seed', '00000000-0000-4000-8000-0000000000a1'),
  ('00000000-0000-4000-8000-0000000000a3', 'ALG-OM', 'Algonova — Oman', 'Algonova — عُمان',
   'Algonova Oman', 'Algonova عُمان', 'OM', 'OMR', 'ar', 'seed', '00000000-0000-4000-8000-0000000000a1');

insert into core.branch (company_id, code, name_en, name_ar, is_main, city, time_zone, source) values
  ('00000000-0000-4000-8000-0000000000a1', 'RUH', 'Riyadh main branch', 'الفرع الرئيسي — الرياض', true, 'Riyadh', 'Asia/Riyadh', 'seed'),
  ('00000000-0000-4000-8000-0000000000a2', 'AMM', 'Amman main branch', 'الفرع الرئيسي — عمّان', true, 'Amman', 'Asia/Amman', 'seed'),
  ('00000000-0000-4000-8000-0000000000a3', 'MCT', 'Muscat main branch', 'الفرع الرئيسي — مسقط', true, 'Muscat', 'Asia/Muscat', 'seed');

select core.copy_role_template(c.id, t.code)
from core.company c cross join core.role_template t;

commit;
