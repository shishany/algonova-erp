import 'server-only';
import { financeDesigner, financeDocuments } from '@algonova/finance';
import { getPool, withActor, type Actor } from '@algonova/kernel';
import {
  type Brand,
  type CheckIssue,
  type ChangedBlock,
  type ContractField,
  type StoredModel,
  type Template,
  checkTemplate,
  fromModel,
  toModel,
} from '@algonova/reporting';

// Reads for the report designer screens (report-designer.md §4.3, §4.8). Every read runs with the caller's rights;
// writes are commands in the page actions. Plain data only.

type Bi = { en: string; ar: string };

export interface DeliveredRow {
  key: string;
  version: number;
  documentType: string;
  kind: string;
  title: Bi;
  current: boolean;
}
export interface CompanyTemplateRow {
  id: string;
  version: number;
  code: string;
  documentType: string;
  title: Bi;
  copiedFrom: string | null;
  active: boolean;
  latest: {
    id: string;
    number: number;
    status: 'draft' | 'submitted' | 'published';
    effectiveFrom: string | null;
  };
  inForce: number | null;
}
export interface Library {
  delivered: DeliveredRow[];
  company: CompanyTemplateRow[];
  documentTypes: string[];
}

export function deliveredTemplates(): DeliveredRow[] {
  const out: DeliveredRow[] = [];
  for (const k of financeDocuments.keys()) {
    const type = financeDocuments.get(k);
    if (!type) continue;
    for (const [i, t] of [type.template, ...(type.history ?? [])].entries())
      out.push({
        key: t.key,
        version: t.version,
        documentType: type.key,
        kind: t.kind,
        title: t.title,
        current: i === 0,
      });
  }
  return out;
}

export async function loadLibrary(actor: Actor, companyId: string): Promise<Library> {
  const company = await withActor(getPool(), actor, companyId, async (c) => {
    const r = await c.query<{
      id: string;
      version: number;
      code: string;
      document_type: string;
      title_en: string;
      title_ar: string;
      copied_from: string | null;
      active: boolean;
      vid: string;
      vnumber: number;
      vstatus: 'draft' | 'submitted' | 'published';
      veffective: string | null;
      in_force: number | null;
    }>(
      `select t.id, t.version, t.code, t.document_type, t.title_en, t.title_ar, t.copied_from, t.active,
              lv.id as vid, lv.number as vnumber, lv.status as vstatus, lv.effective_from::text as veffective,
              (select v.number from reporting.print_template_version v
                where v.company_id = t.company_id and v.template_id = t.id and v.status = 'published'
                  and v.effective_from <= (now() at time zone 'Asia/Riyadh')::date
                order by v.effective_from desc, v.number desc limit 1) as in_force
         from reporting.print_template t
         join lateral (select * from reporting.print_template_version v where v.company_id = t.company_id and v.template_id = t.id
                        order by v.number desc limit 1) lv on true
        where t.company_id = $1 order by t.code`,
      [companyId],
    );
    return r.rows.map(
      (x): CompanyTemplateRow => ({
        id: x.id,
        version: x.version,
        code: x.code,
        documentType: x.document_type,
        title: { en: x.title_en, ar: x.title_ar },
        copiedFrom: x.copied_from,
        active: x.active,
        latest: { id: x.vid, number: x.vnumber, status: x.vstatus, effectiveFrom: x.veffective },
        inForce: x.in_force,
      }),
    );
  });
  return { delivered: deliveredTemplates(), company, documentTypes: financeDocuments.keys() };
}

export interface ContractFieldRow {
  path: string;
  label: Bi;
  type: ContractField['type'];
  requiredByLaw: boolean;
  /** Set for a list: the fields of one row, as paths relative to the row. */
  item?: Array<{ path: string; label: Bi; type: ContractField['type'] }>;
}

export function contractRows(documentType: string): ContractFieldRow[] {
  const type = financeDocuments.get(documentType);
  if (!type) return [];
  return type.contract.fields.map((f) => ({
    path: f.key,
    label: f.label,
    type: f.type,
    requiredByLaw: Boolean(f.requiredByLaw),
    ...(f.item ? { item: f.item.map((i) => ({ path: i.key, label: i.label, type: i.type })) } : {}),
  }));
}

export interface VersionRow {
  id: string;
  number: number;
  rowVersion: number;
  status: 'draft' | 'submitted' | 'published';
  effectiveFrom: string | null;
  submittedAt: string | null;
  publishedAt: string | null;
  reviewNote: string | null;
  changes: ChangedBlock[] | null;
  against: string | null;
}

export interface DesignerData {
  template: {
    id: string;
    version: number;
    code: string;
    documentType: string;
    title: Bi;
    copiedFrom: string | null;
    active: boolean;
    brandProfileId: string | null;
  };
  versions: VersionRow[];
  /** The version the designer opens: the newest one. */
  current: VersionRow;
  model: StoredModel;
  contract: ContractFieldRow[];
  issues: CheckIssue[];
  brands: Array<{ id: string; code: string; nameEn: string; nameAr: string }>;
  /** The reader may publish templates. */
  canPublish: boolean;
  canDesign: boolean;
  userId: string;
}

export async function loadDesigner(
  actor: Actor,
  companyId: string,
  id: string,
): Promise<DesignerData | null> {
  return withActor(getPool(), actor, companyId, async (c) => {
    const t = (
      await c.query<{
        id: string;
        version: number;
        code: string;
        document_type: string;
        title_en: string;
        title_ar: string;
        copied_from: string | null;
        active: boolean;
        brand_profile_id: string | null;
      }>('select * from reporting.print_template where company_id=$1 and id=$2', [companyId, id])
    ).rows[0];
    if (!t) return null;
    const vs = (
      await c.query<{
        id: string;
        number: number;
        version: number;
        status: VersionRow['status'];
        effective_from: string | null;
        submitted_at: string | null;
        published_at: string | null;
        review_note: string | null;
        change_summary: { changes: ChangedBlock[]; against: string } | null;
        model: unknown;
      }>(
        `select id, number, version, status, effective_from::text, submitted_at::text, published_at::text, review_note, change_summary, model
           from reporting.print_template_version where company_id=$1 and template_id=$2 order by number desc`,
        [companyId, id],
      )
    ).rows;
    const latest = vs[0];
    if (!latest) return null;
    const type = financeDocuments.get(t.document_type);
    const model = toModel(fromModel(t.code, latest.number, latest.model));
    const issues = type
      ? financeDesigner.check(model, type, latest.number)
      : ([{ code: 'invalid_model', message: 'Unknown document type' }] as CheckIssue[]);
    const brands = (
      await c.query<{ id: string; code: string; name_en: string; name_ar: string }>(
        'select id, code, name_en, name_ar from reporting.brand_profile where company_id=$1 and active order by code',
        [companyId],
      )
    ).rows.map((b) => ({ id: b.id, code: b.code, nameEn: b.name_en, nameAr: b.name_ar }));
    const perm = async (key: string) =>
      (await c.query<{ ok: boolean }>('select core.has_permission($1, $2) as ok', [companyId, key])).rows[0]
        ?.ok === true;
    const row = (v: (typeof vs)[number]): VersionRow => ({
      id: v.id,
      number: v.number,
      rowVersion: v.version,
      status: v.status,
      effectiveFrom: v.effective_from,
      submittedAt: v.submitted_at,
      publishedAt: v.published_at,
      reviewNote: v.review_note,
      changes: v.change_summary?.changes ?? null,
      against: v.change_summary?.against ?? null,
    });
    return {
      template: {
        id: t.id,
        version: t.version,
        code: t.code,
        documentType: t.document_type,
        title: { en: t.title_en, ar: t.title_ar },
        copiedFrom: t.copied_from,
        active: t.active,
        brandProfileId: t.brand_profile_id,
      },
      versions: vs.map(row),
      current: row(latest),
      model,
      contract: contractRows(t.document_type),
      issues,
      brands,
      canPublish: await perm('reporting.template.publish'),
      canDesign: await perm('reporting.template.design'),
      userId: actor.userId,
    };
  });
}

export interface BrandRow {
  id: string;
  version: number;
  code: string;
  nameEn: string;
  nameAr: string;
  accent: Brand['accent'];
  text: Brand['text'];
  footerEn: string;
  footerAr: string;
  legal: Bi[];
  bank: Bi[];
  assets: Partial<Record<'logo' | 'logo_white' | 'mark' | 'stamp' | 'signature', string>>;
  active: boolean;
}

export async function loadBrands(actor: Actor, companyId: string): Promise<BrandRow[]> {
  return withActor(getPool(), actor, companyId, async (c) => {
    const r = await c.query<{
      id: string;
      version: number;
      code: string;
      name_en: string;
      name_ar: string;
      accent_token: Brand['accent'];
      text_token: Brand['text'];
      footer_en: string | null;
      footer_ar: string | null;
      legal: { lines?: Bi[] };
      bank: { lines?: Bi[] };
      logo_id: string | null;
      logo_white_id: string | null;
      mark_id: string | null;
      stamp_id: string | null;
      signature_id: string | null;
      active: boolean;
    }>('select * from reporting.brand_profile where company_id=$1 order by code', [companyId]);
    return r.rows.map((p) => ({
      id: p.id,
      version: p.version,
      code: p.code,
      nameEn: p.name_en,
      nameAr: p.name_ar,
      accent: p.accent_token,
      text: p.text_token,
      footerEn: p.footer_en ?? '',
      footerAr: p.footer_ar ?? '',
      legal: p.legal.lines ?? [],
      bank: p.bank.lines ?? [],
      assets: {
        ...(p.logo_id ? { logo: p.logo_id } : {}),
        ...(p.logo_white_id ? { logo_white: p.logo_white_id } : {}),
        ...(p.mark_id ? { mark: p.mark_id } : {}),
        ...(p.stamp_id ? { stamp: p.stamp_id } : {}),
        ...(p.signature_id ? { signature: p.signature_id } : {}),
      },
      active: p.active,
    }));
  });
}

/** A template of the delivered library or a stored version, for the preview and difference images. */
export async function templateForPreview(
  actor: Actor,
  companyId: string,
  id: string,
  versionId: string | null,
): Promise<{ template: Template; documentType: string; brand: Brand | null; brandId: string | null } | null> {
  return withActor(getPool(), actor, companyId, async (c) => {
    const r = await c.query<{
      code: string;
      document_type: string;
      number: number;
      model: unknown;
      brand: Brand | null;
      brand_profile_id: string | null;
    }>(
      `select t.code, t.document_type, v.number, v.model, v.brand, t.brand_profile_id
         from reporting.print_template t join reporting.print_template_version v on v.company_id=t.company_id and v.template_id=t.id
        where t.company_id=$1 and t.id=$2 and ($3::uuid is null or v.id=$3) order by v.number desc limit 1`,
      [companyId, id, versionId],
    );
    const x = r.rows[0];
    if (!x) return null;
    return {
      template: fromModel(x.code, x.number, x.model),
      documentType: x.document_type,
      brand: x.brand,
      brandId: x.brand_profile_id,
    };
  });
}

export { checkTemplate };
