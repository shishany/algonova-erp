-- Payment voucher print (report-designer.md, delivered templates): the permission to print a supplier payment.
-- Forward-only; no table changes.
begin;

insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ap.payment.print', 'ap', 'payment', 'print', 'Print payment vouchers', 'طباعة سندات الصرف')
on conflict (key) do nothing;

insert into core.role_template_permission (template_code, permission_key)
  select t.code, 'ap.payment.print' from (values ('company_administrator'), ('accountant'), ('finance_manager')) t (code)
  on conflict do nothing;

-- Roles that already exist in a company copied their template earlier; give them the new permission too.
insert into core.role_permission (company_id, role_id, permission_key)
  select r.company_id, r.id, 'ap.payment.print'
    from core.role r where r.template_code in ('company_administrator', 'accountant', 'finance_manager')
  on conflict (company_id, role_id, permission_key) do nothing;

commit;
