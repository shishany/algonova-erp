-- Phase 03 · role templates for the sample module's approvals. Forward-only.
begin;

insert into core.role_template (code, name_en, name_ar, description_en, description_ar) values
  ('purchasing_manager', 'Purchasing manager', 'مدير المشتريات', 'Approves purchase requests.', 'يعتمد طلبات الشراء.'),
  ('finance_director', 'Finance director', 'المدير المالي', 'Approves large purchase requests.', 'يعتمد طلبات الشراء الكبيرة.');

insert into core.role_template_permission (template_code, permission_key)
  select t.code, p.permission_key
  from (values ('purchasing_manager'), ('finance_director')) t (code)
  cross join core.role_template_permission p
  where p.template_code = 'staff_member';

commit;
