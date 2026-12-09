import 'server-only';
import { getPool, withActor, type Actor } from '@algonova/kernel';
import { listBell, type BellItem } from '@algonova/notify';
import { ENTITY as REQUEST_ENTITY, purchaseRequest } from '@algonova/sample-purchasing';
import { queryRecords, registry, resolveForActor, type ResolvedScreen } from '@algonova/metadata';
import type { Locale } from '@algonova/i18n/config';

export { REQUEST_ENTITY };

export interface Option {
  code: string;
  label: string;
}
export interface RequestsPage {
  screen: ResolvedScreen;
  form: ResolvedScreen;
  rows: Record<string, unknown>[];
  lists: Record<string, Option[]>;
  counts: Record<string, number>;
}

function optionsOf(key: string, locale: Locale): Option[] {
  return (registry.valueLists.get(key)?.values ?? [])
    .slice()
    .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
    .map((v) => ({ code: v.code, label: v.label[locale] }));
}

/** Everything the purchase request screens need, resolved from definitions for this person, company and language. */
export async function loadRequests(actor: Actor, companyId: string, locale: Locale): Promise<RequestsPage> {
  const { screen, rows, statusCounts } = await queryRecords(
    actor,
    companyId,
    'sample.purchase_request.list',
    locale,
  );
  const form = await resolveForActor(actor, companyId, 'sample.purchase_request.object', locale);
  const lists: Record<string, Option[]> = {};
  for (const f of [...screen.fields, ...form.fields])
    if (f.valueList) lists[f.valueList] = optionsOf(f.valueList, locale);
  return { screen, form, rows: JSON.parse(JSON.stringify(rows)), lists, counts: statusCounts };
}

export interface TaskRow {
  id: string;
  title: string;
  dueAt: string | null;
  documentId: string;
  documentType: string;
  amount: string | null;
  currency: string | null;
  stepKey: string;
}

/** The signed-in person's open approval tasks (row-level security shows only what they may see). */
export async function listMyTasks(actor: Actor, companyId: string, locale: Locale): Promise<TaskRow[]> {
  return withActor(getPool(), actor, companyId, async (client) => {
    const r = await client.query(
      `select t.id, t.title_en, t.title_ar, t.due_at, t.step_key, i.document_id, i.document_type, i.context
         from workflow.task t join workflow.instance i on i.company_id = t.company_id and i.id = t.instance_id
        where t.company_id = $1 and t.assignee_user = auth.uid() and t.status in ('open', 'claimed') and t.active
        order by t.due_at nulls last, t.created_at`,
      [companyId],
    );
    return r.rows.map((x) => ({
      id: x.id,
      title: locale === 'ar' ? x.title_ar || x.title_en : x.title_en || x.title_ar,
      dueAt: x.due_at ? new Date(x.due_at).toISOString() : null,
      documentId: x.document_id,
      documentType: x.document_type,
      amount: x.context?.fields?.netAmount ?? null,
      currency: x.context?.currency ?? null,
      stepKey: x.step_key,
    }));
  });
}

/** The record behind a task, as the person may see it (hidden fields are absent). */
export async function previewRecord(actor: Actor, companyId: string, id: string, locale: Locale) {
  const { screen, rows } = await queryRecords(actor, companyId, 'sample.purchase_request.list', locale, {
    id,
  });
  return { fields: screen.fields, row: rows[0] ? JSON.parse(JSON.stringify(rows[0])) : null };
}

export async function loadBell(
  actor: Actor,
  companyId: string,
): Promise<{ items: BellItem[]; unread: number }> {
  return listBell(actor, companyId, 20);
}

export const requestFields = purchaseRequest.fields;
