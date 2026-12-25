-- Phase 05 · multi-currency revaluation (catalogue #37; general-ledger.md §3.6 rule 3, §10 check 7).
-- At period end the foreign-currency balances of the control and bank accounts are revalued at the period-end rate;
-- the difference posts to the unrealised difference account and is reversed on the first day of the next period.
-- This migration adds the run record and its lines (what was carried, at which rate, the difference) and the rights.
-- The entries themselves are posted by the posting service, never here. Additive and forward-only.
begin;

create table ledger.revaluation_run (
  as_of date not null,
  rate_type text not null,
  state text not null default 'posted' check (state in ('posted', 'reversed')),
  total_difference numeric(19, 4) not null default 0,
  reversal_date date not null,
  reversed_at timestamptz,
  memo text
);
select core.add_standard_columns('ledger.revaluation_run', 'ledger.revaluation');
-- One run per company and period end; a late entry is picked up by the next period's run.
create unique index revaluation_run_as_of on ledger.revaluation_run (company_id, as_of) where active;

-- One ledger entry per module group (a control account accepts postings only from its own module), and its reversal.
create table ledger.revaluation_entry (
  run_id uuid not null,
  module_group text not null check (module_group in ('ledger', 'ar', 'ap', 'assets', 'banks')),
  entry_id uuid not null,
  reversal_entry_id uuid
);
select core.add_standard_columns('ledger.revaluation_entry', 'ledger.revaluation');
select core.add_link('ledger.revaluation_entry', 'run_id', 'ledger.revaluation_run');
select core.add_link('ledger.revaluation_entry', 'entry_id', 'ledger.entry');
select core.add_link('ledger.revaluation_entry', 'reversal_entry_id', 'ledger.entry');

create table ledger.revaluation_line (
  run_id uuid not null,
  account_id uuid not null,
  party_id uuid,
  currency char(3) not null references core.currency (code),
  balance_tx numeric(19, 4) not null,
  carried_base numeric(19, 4) not null,
  rate numeric(18, 9) not null check (rate > 0),
  rate_kind text not null,
  rate_date date not null,
  revalued_base numeric(19, 4) not null,
  difference numeric(19, 4) not null
);
select core.add_standard_columns('ledger.revaluation_line', 'ledger.revaluation');
select core.add_link('ledger.revaluation_line', 'run_id', 'ledger.revaluation_run');
select core.add_link('ledger.revaluation_line', 'account_id', 'ledger.account');
select core.add_link('ledger.revaluation_line', 'party_id', 'masterdata.party');

-- A run, its entries and its lines are never edited; only the reversal bookkeeping (state, reversal entry) may change.
create or replace function ledger.tg_revaluation_run_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.as_of, new.rate_type, new.total_difference, new.reversal_date, new.company_id)
     is distinct from (old.as_of, old.rate_type, old.total_difference, old.reversal_date, old.company_id) then
    raise exception 'A revaluation run is never edited' using errcode = '42501';
  end if;
  return new;
end $$;
create or replace function ledger.tg_revaluation_entry_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.run_id, new.module_group, new.entry_id, new.company_id)
     is distinct from (old.run_id, old.module_group, old.entry_id, old.company_id) then
    raise exception 'A revaluation entry is never edited' using errcode = '42501';
  end if;
  return new;
end $$;
create or replace function ledger.tg_revaluation_line_guard() returns trigger language plpgsql set search_path = '' as $$
begin
  if (new.run_id, new.account_id, new.currency, new.balance_tx, new.carried_base, new.rate, new.revalued_base, new.difference)
     is distinct from (old.run_id, old.account_id, old.currency, old.balance_tx, old.carried_base, old.rate, old.revalued_base, old.difference) then
    raise exception 'A revaluation line is never edited' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger revaluation_run_guard before update on ledger.revaluation_run for each row execute function ledger.tg_revaluation_run_guard();
create trigger revaluation_entry_guard before update on ledger.revaluation_entry for each row execute function ledger.tg_revaluation_entry_guard();
create trigger revaluation_line_guard before update on ledger.revaluation_line for each row execute function ledger.tg_revaluation_line_guard();

-- ---------------------------------------------------------------------------------------------------------------
-- Permissions and role templates (additive).
insert into core.permission (key, module, object, action, name_en, name_ar) values
  ('ledger.revaluation.view', 'ledger', 'revaluation', 'view', 'View currency revaluations', 'عرض إعادة تقييم العملات'),
  ('ledger.revaluation.create', 'ledger', 'revaluation', 'create', 'Run and reverse currency revaluations', 'تشغيل وعكس إعادة تقييم العملات'),
  -- Needed by the reversal command to mark a run reversed; the guard triggers keep the figures themselves unchangeable.
  ('ledger.revaluation.edit', 'ledger', 'revaluation', 'edit', 'Mark currency revaluations as reversed', 'تعليم إعادة تقييم العملات كمعكوسة')
on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'company_administrator', key from core.permission where key like 'ledger.revaluation.%' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'finance_manager', key from core.permission where key like 'ledger.revaluation.%' on conflict do nothing;
insert into core.role_template_permission (template_code, permission_key)
  select 'auditor', key from core.permission where key = 'ledger.revaluation.view' on conflict do nothing;

commit;
