-- Phase 05 part 18 follow-up: ledger.revaluation_line.currency is a bare foreign key to core.currency
-- (not created through core.add_link, which indexes its own links automatically), so it was left
-- unindexed. Matches the convention used for every other bare currency FK in the schema
-- (see e.g. ap.bill, tax.register_row, masterdata.credit_limit). Additive and forward-only.
begin;

create index revaluation_line_currency_idx on ledger.revaluation_line (currency);

commit;
