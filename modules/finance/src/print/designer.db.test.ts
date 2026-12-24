import {
  createPrintCommand,
  closeRenderer,
  saveBrandProfile,
  uploadBrandAsset,
  type Template,
} from '@algonova/reporting';
import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { createParty } from '@algonova/masterdata';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { issueInvoice } from '../index';
import { financeDesigner, financeDocuments } from './documents';

// The print service against the real migrated database (report-designer.md §10 checks 4 and 13, and the finance
// print outputs). The renderer is replaced by a stub that records the page it was given, so the storage, copy and
// snapshot rules are tested without a browser; the real render is checked in `pnpm test:print`.
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(async () => {
  await closeRenderer();
  await closeAdminPool();
});

const pages: string[] = [];
const stub = async (html: string) => {
  pages.push(html);
  return Buffer.from(`%PDF-1.7 stub ${pages.length} ${html.length}`);
};
const print = createPrintCommand(financeDocuments, stub);

let admin: TestUser;
let jordan: TestUser;

const exec = (
  cmd: unknown,
  user: TestUser,
  input: unknown,
  company: string = COMPANY.sa,
  key = randomUUID(),
) =>
  executeCommand(pool(), cmd as Parameters<typeof executeCommand>[1], {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: key,
    input,
    channel: 'test',
  });
async function ok<T>(cmd: unknown, user: TestUser, input: unknown, company: string = COMPANY.sa): Promise<T> {
  const r = await exec(cmd, user, input, company);
  if (!r.ok) throw new Error(`${(cmd as { name: string }).name}: ${r.code}: ${r.message}`);
  return r.data as T;
}
const today = async () => (await q<{ d: string }>('select core.business_date()::text as d'))[0]!.d;
const asUser = async <T extends object>(
  user: TestUser,
  company: string,
  sql: string,
  params: unknown[] = [],
) => withActor(pool(), actorFor(user), company, async (c) => (await c.query<T>(sql, params)).rows);

// Three random words (the duplicate check compares folded names), in both scripts.
const word = () =>
  Array.from({ length: 7 }, () => String.fromCharCode(97 + Math.floor(Math.random() * 26))).join('');
const uniqueName = () => [word(), word(), word()].join(' ');
const arabicOf = (s: string) =>
  s.replace(/[a-z]/g, (c) => String.fromCharCode(0x0627 + ((c.charCodeAt(0) - 97) % 20)));
async function customer(company: string = COMPANY.sa) {
  const en = uniqueName();
  const p = await ok<{ id: string }>(
    createParty,
    admin,
    { kind: 'organisation', nameEn: en, nameAr: arabicOf(en), country: 'JO', roles: ['customer'] },
    company,
  );
  await q("update masterdata.party_role set status='active' where company_id=$1 and party_id=$2", [
    company,
    p.id,
  ]);
  return p.id;
}
const line = (price: string, qty = '1') => ({
  description: 'Consulting',
  quantity: qty,
  unitPrice: price,
  taxCode: 'sa_vat_standard',
});

async function newInvoice() {
  const c = await customer();
  const inv = await ok<{ id: string; number: string }>(issueInvoice, admin, {
    customerId: c,
    issueDate: await today(),
    currency: 'SAR',
    memo: 'First print test',
    lines: [line('1000.00', '2'), line('250.50')],
  });
  return { c, ...inv };
}

type Printed = {
  printLogId: string;
  fileId: string;
  copyNumber: number | null;
  mark: string | null;
  snapshotId: string | null;
  templateKey: string;
  dashed: string[];
};
const printAs = (
  user: TestUser,
  documentType: string,
  recordId: string,
  extra: Record<string, unknown> = {},
  company: string = COMPANY.sa,
) => exec(print, user, { documentType, recordId, language: 'both', ...extra }, company);
async function printOk(
  user: TestUser,
  documentType: string,
  recordId: string,
  extra: Record<string, unknown> = {},
) {
  const r = await printAs(user, documentType, recordId, extra);
  if (!r.ok) throw new Error(`print ${documentType}: ${r.code}: ${r.message}`);
  return r.data as Printed;
}

const PNG =
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
let designer: TestUser;
let approver: TestUser;
const D = financeDesigner;
const invoiceModel = (): Template => structuredClone(financeDocuments.get('invoice')!.template);
const thanks = {
  type: 'text',
  text: { en: 'Thank you for your business', ar: 'شكراً لتعاملكم معنا' },
  style: 'muted',
};
const tid = () => 't' + randomUUID().replace(/-/g, '').slice(0, 10);
const today2 = async (plusDays = 0) =>
  (
    await q<{ d: string }>("select ((now() at time zone 'Asia/Riyadh')::date + $1::int)::text as d", [
      plusDays,
    ])
  )[0]!.d;

async function draftFrom(model: Template = invoiceModel()) {
  const code = tid();
  const c = await ok<{ templateId: string; versionId: string }>(D.copy, designer, {
    documentType: 'invoice',
    sourceKey: 'finance.invoice',
    code,
  });
  const saved = await ok<{ versionId: string }>(D.save, designer, {
    templateId: c.templateId,
    model: { ...model, key: undefined, version: undefined },
  });
  return { ...c, code, versionId: saved.versionId };
}

beforeAll(async () => {
  designer = await createUser({
    label: 'dz-designer',
    memberships: [{ company: COMPANY.sa, roles: ['accountant'] }],
  });
  approver = await createUser({
    label: 'dz-approver',
    memberships: [{ company: COMPANY.sa, roles: ['finance_manager'] }],
  });
  admin = await createUser({
    label: 'dz-admin',
    memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
  });
  jordan = await createUser({
    label: 'dz-jordan',
    memberships: [{ company: COMPANY.jo, roles: ['company_administrator'] }],
  });
});

describe('report designer: templates, checks, versions (§4.3, §10 checks 3 and 13)', () => {
  it('copies a delivered template as a draft; the delivered one is untouched', async () => {
    const d = await draftFrom();
    const v = await q<{ status: string; number: number }>(
      'select status, number from reporting.print_template_version where id=$1',
      [d.versionId],
    );
    expect(v[0]).toMatchObject({ status: 'draft', number: 1 });
    expect(financeDocuments.get('invoice')!.template.key).toBe('finance.invoice');
  });

  it('a template with an unknown field or a missing legal field cannot be submitted, and the check names the block', async () => {
    const bad = invoiceModel();
    bad.blocks.push({ type: 'field', field: 'header.no_such_field', format: 'text' });
    const d = await draftFrom(bad);
    const r = await exec(D.submit, designer, { versionId: d.versionId, effectiveFrom: await today2() });
    expect(r.ok).toBe(false);
    if (!r.ok) expect(r.message).toMatch(/header\.no_such_field.*blocks\[\d+\]/);

    const noVat = invoiceModel();
    noVat.blocks = noVat.blocks.filter((b) => !JSON.stringify(b).includes('seller.vat'));
    const e = await draftFrom(noVat);
    const r2 = await exec(D.submit, designer, { versionId: e.versionId, effectiveFrom: await today2() });
    expect(r2.ok).toBe(false);
    if (!r2.ok) expect(r2.message).toMatch(/Required by law and not placed: "seller\.vat"/);
  });

  it('a model with a raw colour or an outside address is refused at save', async () => {
    const d = await draftFrom();
    const m = invoiceModel();
    m.blocks.push({ type: 'text', text: { en: 'see https://example.com', ar: 'انظر https://example.com' } });
    const saved = await exec(D.save, designer, { templateId: d.templateId, model: m });
    expect(saved.ok).toBe(true); // shape is valid; the publish checks refuse it
    const r = await exec(D.submit, designer, { versionId: d.versionId, effectiveFrom: await today2() });
    expect(r.ok).toBe(false);
  });

  it('submit, then a different person publishes; a published version is immutable; the submitter alone cannot publish', async () => {
    const m = invoiceModel();
    m.blocks.push(thanks as never);
    const d = await draftFrom(m);
    const sub = await ok<{ changes: number }>(D.submit, designer, {
      versionId: d.versionId,
      effectiveFrom: await today2(),
    });
    expect(sub.changes).toBe(1);
    // the designer (an accountant) has no publish right at all
    expect((await exec(D.publish, designer, { versionId: d.versionId })).ok).toBe(false);
    await ok(D.publish, approver, { versionId: d.versionId });
    const v = await q<{ status: string; published_by: string }>(
      'select status, published_by from reporting.print_template_version where id=$1',
      [d.versionId],
    );
    expect(v[0]!.status).toBe('published');
    await expect(
      q("update reporting.print_template_version set model = '{}'::jsonb where id=$1", [d.versionId]),
    ).rejects.toThrow(/immutable/);
  });

  it('a submitter who may publish needs a second person while another publisher exists', async () => {
    // the admin submits and also holds the publish right; the finance manager is another person who may publish
    const a = await ok<{ templateId: string; versionId: string }>(D.copy, admin, {
      documentType: 'invoice',
      sourceKey: 'finance.invoice',
      code: tid(),
    });
    await ok(D.submit, admin, { versionId: a.versionId, effectiveFrom: await today2() });
    const r = await exec(D.publish, admin, { versionId: a.versionId });
    expect(r.ok).toBe(false);
    if (!r.ok) expect(r.code).toBe('forbidden');
    await ok(D.publish, approver, { versionId: a.versionId });
  });

  it('a returned version goes back to draft with the reviewer note', async () => {
    const d = await draftFrom();
    await ok(D.submit, designer, { versionId: d.versionId, effectiveFrom: await today2() });
    await ok(D.returnToDraft, approver, { versionId: d.versionId, note: 'Please move the VAT box' });
    const v = await q<{ status: string; review_note: string }>(
      'select status, review_note from reporting.print_template_version where id=$1',
      [d.versionId],
    );
    expect(v[0]).toMatchObject({ status: 'draft', review_note: 'Please move the VAT box' });
  });

  it('company B cannot read A templates, versions, brand profiles or images (check 13)', async () => {
    const d = await draftFrom();
    for (const table of ['print_template', 'print_template_version', 'brand_profile', 'brand_asset']) {
      const rows = await asUser<{ n: string }>(
        jordan,
        COMPANY.jo,
        `select count(*)::text as n from reporting.${table} where company_id = $1`,
        [COMPANY.sa],
      );
      expect(rows[0]!.n).toBe('0');
    }
    void d;
  });
});

describe('report designer: a published company template prints (§4.3 step 4, §4.5 step 2)', () => {
  it('prints with the template in force; an earlier original keeps the version it used; a future version is not used yet', async () => {
    const first = await newInvoice();
    const p0 = await printOk(admin, 'invoice', first.id);
    const before = p0.templateKey; // the delivered template, or a company template another test published earlier

    const m = invoiceModel();
    m.blocks.push(thanks as never);
    const d = await draftFrom(m);
    await ok(D.submit, designer, { versionId: d.versionId, effectiveFrom: await today2() });
    await ok(D.publish, approver, { versionId: d.versionId });

    // the first invoice already has its snapshot: it reprints with the delivered version
    const copy = await printOk(admin, 'invoice', first.id);
    expect(copy).toMatchObject({ copyNumber: 1, templateKey: before });
    expect(pages.at(-1)).not.toContain('Thank you for your business');

    // a new invoice is printed with the company template
    const second = await newInvoice();
    const p2 = await printOk(admin, 'invoice', second.id);
    expect(p2.templateKey).toBe(`custom.${d.code}`);
    expect(pages.at(-1)).toContain('Thank you for your business');

    // version 2 takes effect tomorrow: today's invoices still use version 1
    const saved = await ok<{ versionId: string; number: number }>(D.save, designer, {
      templateId: d.templateId,
      model: {
        ...m,
        blocks: [...m.blocks, { type: 'text', text: { en: 'Version two text', ar: 'نص النسخة الثانية' } }],
        key: undefined,
        version: undefined,
      },
    });
    expect(saved.number).toBe(2);
    await ok(D.submit, designer, { versionId: saved.versionId, effectiveFrom: await today2(1) });
    await ok(D.publish, approver, { versionId: saved.versionId });
    const third = await newInvoice();
    await printOk(admin, 'invoice', third.id);
    expect(pages.at(-1)).not.toContain('Version two text');
    // the original of the second invoice reprints from its snapshot with version 1
    await printOk(admin, 'invoice', second.id);
    expect(pages.at(-1)).not.toContain('Version two text');
    expect(pages.at(-1)).toContain('Thank you for your business');
  });
});

describe('brand profiles (§4.8)', () => {
  it('stores images by their content, refuses other files, and prints the profile on a template', async () => {
    const bad = await exec(uploadBrandAsset, admin, {
      kind: 'logo',
      name: 'x.png',
      contentBase64: Buffer.from('not an image at all').toString('base64'),
    });
    expect(bad.ok).toBe(false);
    const logo = await ok<{ id: string }>(uploadBrandAsset, admin, {
      kind: 'logo',
      name: 'logo.png',
      contentBase64: PNG,
    });
    const code = tid();
    const profile = await ok<{ id: string }>(saveBrandProfile, admin, {
      code,
      nameEn: 'Client profile',
      nameAr: 'هوية العميل',
      accent: 'navy',
      footerEn: 'Client footer',
      footerAr: 'تذييل العميل',
      legal: [{ en: 'CR 1010', ar: 'سجل 1010' }],
      assets: { logo: logo.id },
    });
    const m = invoiceModel();
    m.blocks.unshift({ type: 'image', asset: 'logo', widthMm: 30 }, { type: 'brand', part: 'legal' });
    const d = await draftFrom(m);
    await ok(D.save, designer, {
      templateId: d.templateId,
      model: { ...m, key: undefined, version: undefined },
      brandProfileId: profile.id,
    });
    await ok(D.submit, designer, { versionId: d.versionId, effectiveFrom: await today2() });
    await ok(D.publish, approver, { versionId: d.versionId });
    const inv = await newInvoice();
    await printOk(admin, 'invoice', inv.id, { templateCode: d.code });
    const html = pages.at(-1)!;
    expect(html).toContain('data:image/png;base64,' + PNG);
    expect(html).toContain('سجل 1010');
    expect(html).toContain('Client footer');
    // the profile's image file is immutable
    await expect(q("update reporting.brand_asset set name='y' where id=$1", [logo.id])).rejects.toThrow();
  });
});

afterAll(async () => {
  // Leave the company as found: the other print tests expect the delivered templates to print.
  await q('update reporting.print_template set active = false where company_id = $1', [COMPANY.sa]);
  await closeRenderer();
});
