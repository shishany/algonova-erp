import { createHash } from 'node:crypto';
import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import type pg from 'pg';
import { z } from 'zod';
import { checkTemplate, type CheckIssue } from './check';
import { COLOUR_TOKENS, type Block, type Brand, type Template, templateSchema } from './model';
import type { DocumentRegistry, DocumentType } from './print';

// The designer's side of the service (report-designer.md §4.3, §4.8): company templates copied from the delivered ones,
// edited as drafts, checked, submitted with a change summary, and published as immutable versions with an effective-from
// date (Riyadh); brand profiles with their image files. Every write is a command.

type Q = Pick<pg.PoolClient, 'query'>;

export const CUSTOM_PREFIX = 'custom.';
export const customKey = (code: string) => `${CUSTOM_PREFIX}${code}`;
export const isCustomKey = (key: string) => key.startsWith(CUSTOM_PREFIX);

const first = <T>(rows: T[], what = 'row'): T => {
  const row = rows[0];
  if (row === undefined) throw new CommandError('not_found', `The ${what} does not exist or is not visible`);
  return row;
};

const bilingual = z.object({ en: z.string().trim().min(1).max(300), ar: z.string().trim().min(1).max(300) });

/** The stored model: a template without its key and version, which the version row carries. */
export type StoredModel = Omit<Template, 'key' | 'version'>;

export function toModel(t: Template): StoredModel {
  const { key: _k, version: _v, ...rest } = t;
  return rest;
}
export function fromModel(code: string, number: number, model: unknown): Template {
  return templateSchema.parse({ ...(model as object), key: customKey(code), version: number });
}

// ---------------------------------------------------------------------------------------------------------------
// Visual and structural difference (§4.3 step 4): the list of changed blocks. The page images are drawn on demand from
// the two models and the sample data (see the web route); nothing about the image is stored.
export interface ChangedBlock {
  path: string;
  change: 'added' | 'removed' | 'changed';
  blockType: string;
}

export function diffModels(oldModel: StoredModel | null, next: StoredModel): ChangedBlock[] {
  const out: ChangedBlock[] = [];
  const walk = (a: Block[] | undefined, b: Block[] | undefined, prefix: string) => {
    const n = Math.max(a?.length ?? 0, b?.length ?? 0);
    for (let i = 0; i < n; i++) {
      const x = a?.[i];
      const y = b?.[i];
      const path = `${prefix}[${i}]`;
      if (!x && y) out.push({ path, change: 'added', blockType: y.type });
      else if (x && !y) out.push({ path, change: 'removed', blockType: x.type });
      else if (x && y) {
        if (x.type !== y.type) out.push({ path, change: 'changed', blockType: y.type });
        else if ((x.type === 'group' || x.type === 'condition') && y.type === x.type) {
          const own = (k: Block) => JSON.stringify({ ...k, children: undefined });
          if (own(x) !== own(y)) out.push({ path, change: 'changed', blockType: y.type });
          walk(x.children, y.children, `${path}.children`);
        } else if (JSON.stringify(x) !== JSON.stringify(y))
          out.push({ path, change: 'changed', blockType: y.type });
      }
    }
  };
  walk(oldModel?.blocks, next.blocks, 'blocks');
  const meta = (m: StoredModel | null) =>
    JSON.stringify({ page: m?.page, footer: m?.footer, title: m?.title, kind: m?.kind });
  if (oldModel && meta(oldModel) !== meta(next))
    out.push({ path: 'page', change: 'changed', blockType: 'page' });
  return out;
}

// ---------------------------------------------------------------------------------------------------------------
// Brand profiles (§4.8).
export interface BrandProfileRow {
  id: string;
  code: string;
  name_en: string;
  name_ar: string;
  accent_token: Brand['accent'];
  text_token: Brand['text'];
  footer_en: string | null;
  footer_ar: string | null;
  legal: { lines?: Array<{ en: string; ar: string }> };
  bank: { lines?: Array<{ en: string; ar: string }> };
  logo_id: string | null;
  logo_white_id: string | null;
  mark_id: string | null;
  stamp_id: string | null;
  signature_id: string | null;
}

export async function resolveBrand(c: Q, companyId: string, profileId: string | null): Promise<Brand | null> {
  if (!profileId) return null;
  const r = await c.query<BrandProfileRow>(
    'select * from reporting.brand_profile where company_id=$1 and id=$2',
    [companyId, profileId],
  );
  const p = r.rows[0];
  if (!p) return null;
  const assets: Brand['assets'] = {};
  if (p.logo_id) assets.logo = p.logo_id;
  if (p.logo_white_id) assets.logo_white = p.logo_white_id;
  if (p.mark_id) assets.mark = p.mark_id;
  if (p.stamp_id) assets.stamp = p.stamp_id;
  if (p.signature_id) assets.signature = p.signature_id;
  return {
    accent: p.accent_token,
    text: p.text_token,
    ...(p.footer_en && p.footer_ar ? { footer: { en: p.footer_en, ar: p.footer_ar } } : {}),
    ...(p.legal.lines?.length ? { legal: p.legal.lines } : {}),
    ...(p.bank.lines?.length ? { bank: p.bank.lines } : {}),
    assets,
  };
}

/** The brand's image files as data addresses (the page may only embed data, §4.4 step 7). */
export async function loadBrandImages(
  c: Q,
  companyId: string,
  brand: Brand | null | undefined,
): Promise<Record<string, string>> {
  const out: Record<string, string> = {};
  if (!brand) return out;
  for (const [kind, id] of Object.entries(brand.assets)) {
    const r = await c.query<{ mime: string; content: Buffer }>(
      'select mime, content from reporting.brand_asset where company_id=$1 and id=$2',
      [companyId, id],
    );
    const row = r.rows[0];
    if (row) out[kind] = `data:${row.mime};base64,${row.content.toString('base64')}`;
  }
  return out;
}

// ---------------------------------------------------------------------------------------------------------------
// Company templates in the database.
export interface CompanyTemplateVersion {
  templateId: string;
  versionId: string;
  code: string;
  documentType: string;
  number: number;
  status: 'draft' | 'submitted' | 'published';
  effectiveFrom: string | null;
  template: Template;
  brand: Brand | null;
}

interface VersionJoin {
  template_id: string;
  version_id: string;
  code: string;
  document_type: string;
  number: number;
  status: 'draft' | 'submitted' | 'published';
  effective_from: string | null;
  model: unknown;
  brand: Brand | null;
}

const VERSION_SELECT = `select t.id as template_id, v.id as version_id, t.code, t.document_type, v.number, v.status,
  v.effective_from::text as effective_from, v.model, v.brand
  from reporting.print_template t join reporting.print_template_version v on v.company_id = t.company_id and v.template_id = t.id`;

const shape = (r: VersionJoin): CompanyTemplateVersion => ({
  templateId: r.template_id,
  versionId: r.version_id,
  code: r.code,
  documentType: r.document_type,
  number: r.number,
  status: r.status,
  effectiveFrom: r.effective_from,
  template: fromModel(r.code, r.number, r.model),
  brand: r.brand,
});

/**
 * The published company template for a document type that is in force on a date (Riyadh): the one with the latest
 * effective-from not after the date. With no company template the delivered one prints. A code names one explicitly.
 */
export async function effectiveCompanyTemplate(
  c: Q,
  companyId: string,
  documentType: string,
  on: string,
  code?: string,
): Promise<CompanyTemplateVersion | null> {
  const r = await c.query<VersionJoin>(
    `${VERSION_SELECT} where t.company_id=$1 and t.document_type=$2 and t.active and v.status='published'
       and v.effective_from <= $3::date and ($4::text is null or t.code = $4)
     order by v.effective_from desc, v.published_at desc, v.number desc limit 1`,
    [companyId, documentType, on, code ?? null],
  );
  return r.rows[0] ? shape(r.rows[0]) : null;
}

/** One published version by its key and number, for a reprint from a snapshot. */
export async function companyTemplateVersion(
  c: Q,
  companyId: string,
  key: string,
  number: number,
): Promise<CompanyTemplateVersion | null> {
  const r = await c.query<VersionJoin>(
    `${VERSION_SELECT} where t.company_id=$1 and t.code=$2 and v.number=$3 and v.status='published'`,
    [companyId, key.slice(CUSTOM_PREFIX.length), number],
  );
  return r.rows[0] ? shape(r.rows[0]) : null;
}

export async function templateVersionById(
  c: Q,
  companyId: string,
  versionId: string,
): Promise<CompanyTemplateVersion> {
  const r = await c.query<VersionJoin>(`${VERSION_SELECT} where t.company_id=$1 and v.id=$2`, [
    companyId,
    versionId,
  ]);
  return shape(first(r.rows, 'template version'));
}

/** The text of a failing check, one line per issue, naming the block. */
export const describeIssues = (issues: CheckIssue[]) => issues.map((i) => i.message).join('; ');

const riyadhToday = async (c: Q): Promise<string> =>
  first((await c.query<{ d: string }>("select (now() at time zone 'Asia/Riyadh')::date::text as d")).rows).d;

function documentType(registry: DocumentRegistry, key: string): DocumentType {
  const t = registry.get(key);
  if (!t) throw new CommandError('validation', `Unknown document type ${key}`);
  return t;
}

const code = z
  .string()
  .regex(/^[a-z][a-z0-9_]{1,40}$/, 'code: 2–41 lower-case letters, digits or underscores');

/** The designer's commands over a registry of document types. */
export function createDesignerCommands(registry: DocumentRegistry) {
  /** Checks a stored model against the contract of its document type (§4.3 step 3). */
  const check = (model: StoredModel, type: DocumentType, number = 1): CheckIssue[] =>
    checkTemplate({ ...model, key: 'custom.check', version: number }, type.contract, { sample: type.sample });

  const copy = defineCommand({
    name: 'reporting.template.copy',
    permission: 'reporting.template.design',
    schema: z.object({
      documentType: z.string().min(1),
      /** A delivered template key (the current one or an earlier version), or `custom.<code>` to copy a company template. */
      sourceKey: z.string().min(1),
      code,
      title: bilingual.optional(),
    }),
    async handler(ctx, input) {
      const type = documentType(registry, input.documentType);
      let model: StoredModel;
      let copiedFrom: string;
      if (isCustomKey(input.sourceKey)) {
        const r = await ctx.client.query<VersionJoin>(
          `${VERSION_SELECT} where t.company_id=$1 and t.code=$2 and t.document_type=$3 order by v.number desc limit 1`,
          [ctx.companyId, input.sourceKey.slice(CUSTOM_PREFIX.length), type.key],
        );
        const v = shape(first(r.rows, 'template'));
        model = toModel(v.template);
        copiedFrom = `${input.sourceKey}@${v.number}`;
      } else {
        const t = [type.template, ...(type.history ?? [])].find((x) => x.key === input.sourceKey);
        if (!t) throw new CommandError('validation', `There is no delivered template ${input.sourceKey}`);
        model = toModel(t);
        copiedFrom = `${t.key}@${t.version}`;
      }
      const title = input.title ?? { en: `${model.title.en} (copy)`, ar: `${model.title.ar} (نسخة)` };
      model = { ...model, title };
      const t = first(
        (
          await ctx.client.query<{ id: string }>(
            `insert into reporting.print_template (company_id, code, document_type, kind, title_en, title_ar, copied_from)
             values ($1,$2,$3,$4,$5,$6,$7) returning id`,
            [ctx.companyId, input.code, type.key, model.kind, title.en, title.ar, copiedFrom],
          )
        ).rows,
      );
      const v = first(
        (
          await ctx.client.query<{ id: string }>(
            `insert into reporting.print_template_version (company_id, template_id, number, status, model, contract_version)
             values ($1,$2,1,'draft',$3,$4) returning id`,
            [ctx.companyId, t.id, JSON.stringify(model), model.contractVersion],
          )
        ).rows,
      );
      return { templateId: t.id, versionId: v.id };
    },
  });

  const save = defineCommand({
    name: 'reporting.template.save',
    permission: 'reporting.template.design',
    schema: z.object({
      templateId: z.uuid(),
      /** The row version of the draft being edited, for concurrent-edit detection; absent when starting a new draft. */
      version: z.number().int().positive().optional(),
      model: z.unknown(),
      brandProfileId: z.uuid().nullable().optional(),
    }),
    async handler(ctx, input) {
      const tpl = first(
        (
          await ctx.client.query<{ code: string; document_type: string }>(
            'select code, document_type from reporting.print_template where company_id=$1 and id=$2 and active',
            [ctx.companyId, input.templateId],
          )
        ).rows,
        'template',
      );
      const type = documentType(registry, tpl.document_type);
      const latest = first(
        (
          await ctx.client.query<{ id: string; number: number; status: string; version: number }>(
            `select id, number, status, version from reporting.print_template_version
              where company_id=$1 and template_id=$2 order by number desc limit 1`,
            [ctx.companyId, input.templateId],
          )
        ).rows,
        'version',
      );
      // The model is checked for shape here; the publish checks (required fields, test renders) run on submit.
      const parsed = templateSchema.safeParse({
        ...(input.model as object),
        key: customKey(tpl.code),
        version: latest.number,
      });
      if (!parsed.success)
        throw new CommandError(
          'validation',
          parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; '),
        );
      if (parsed.data.documentType !== type.key)
        throw new CommandError('validation', 'The document type of a template cannot change');
      const model = toModel(parsed.data);
      if (input.brandProfileId !== undefined)
        await ctx.client.query(
          'update reporting.print_template set brand_profile_id=$3 where company_id=$1 and id=$2',
          [ctx.companyId, input.templateId, input.brandProfileId],
        );
      if (latest.status === 'draft') {
        const row = await ctx.updateWithVersion(
          'reporting.print_template_version',
          latest.id,
          input.version ?? latest.version,
          { model: JSON.stringify(model), contract_version: model.contractVersion },
        );
        return { versionId: row.id as string, number: latest.number, version: row.version as number };
      }
      if (latest.status === 'submitted')
        throw new CommandError(
          'conflict',
          'A version is waiting for approval; return it to draft before editing',
        );
      // The latest is published: editing starts the next draft (published versions never change).
      const next = first(
        (
          await ctx.client.query<{ id: string; version: number }>(
            `insert into reporting.print_template_version (company_id, template_id, number, status, model, contract_version)
             values ($1,$2,$3,'draft',$4,$5) returning id, version`,
            [
              ctx.companyId,
              input.templateId,
              latest.number + 1,
              JSON.stringify(model),
              model.contractVersion,
            ],
          )
        ).rows,
      );
      return { versionId: next.id, number: latest.number + 1, version: next.version };
    },
  });

  const submit = defineCommand({
    name: 'reporting.template.submit',
    permission: 'reporting.template.design',
    schema: z.object({
      versionId: z.uuid(),
      /** The first day the version is in force (Riyadh business date); not in the past. */
      effectiveFrom: z.iso.date(),
    }),
    async handler(ctx, input) {
      const v = await templateVersionById(ctx.client, ctx.companyId, input.versionId);
      if (v.status !== 'draft') throw new CommandError('conflict', 'Only a draft can be submitted');
      const type = documentType(registry, v.documentType);
      const today = await riyadhToday(ctx.client);
      if (input.effectiveFrom < today)
        throw new CommandError('validation', `The effective date cannot be before today (${today})`);
      const model = toModel(v.template);
      const issues = check(model, type, v.number);
      if (issues.length > 0) throw new CommandError('validation', describeIssues(issues), { issues });
      const profile = first(
        (
          await ctx.client.query<{ brand_profile_id: string | null }>(
            'select brand_profile_id from reporting.print_template where company_id=$1 and id=$2',
            [ctx.companyId, v.templateId],
          )
        ).rows,
      ).brand_profile_id;
      const brand = await resolveBrand(ctx.client, ctx.companyId, profile);
      // The change is shown against what is in force now: the latest published version, or the delivered original.
      const prev = (
        await ctx.client.query<VersionJoin>(
          `${VERSION_SELECT} where t.company_id=$1 and t.id=$2 and v.status='published' order by v.number desc limit 1`,
          [ctx.companyId, v.templateId],
        )
      ).rows[0];
      let base: StoredModel | null = prev ? toModel(shape(prev).template) : null;
      if (!base) {
        const from = first(
          (
            await ctx.client.query<{ copied_from: string | null }>(
              'select copied_from from reporting.print_template where company_id=$1 and id=$2',
              [ctx.companyId, v.templateId],
            )
          ).rows,
        ).copied_from;
        const key = from?.split('@')[0];
        const delivered = key
          ? [type.template, ...(type.history ?? [])].find((t) => t.key === key)
          : undefined;
        base = delivered ? toModel(delivered) : null;
      }
      const changes = diffModels(base, model);
      await ctx.client.query(
        `update reporting.print_template_version
            set status='submitted', effective_from=$3, brand=$4, change_summary=$5, submitted_by=$6, submitted_at=now(), review_note=null
          where company_id=$1 and id=$2 and status='draft'`,
        [
          ctx.companyId,
          input.versionId,
          input.effectiveFrom,
          brand ? JSON.stringify(brand) : null,
          JSON.stringify({ changes, against: prev ? `${v.code}@${prev.number}` : 'delivered' }),
          ctx.actor.userId,
        ],
      );
      await ctx.emit('reporting.template.submitted', { templateId: v.templateId, number: v.number });
      return { changes: changes.length };
    },
  });

  const publish = defineCommand({
    name: 'reporting.template.publish',
    permission: 'reporting.template.publish',
    schema: z.object({ versionId: z.uuid() }),
    async handler(ctx, input) {
      const row = first(
        (
          await ctx.client.query<{
            status: string;
            submitted_by: string | null;
            version: number;
            effective_from: string;
          }>(
            'select status, submitted_by, version, effective_from::text from reporting.print_template_version where company_id=$1 and id=$2',
            [ctx.companyId, input.versionId],
          )
        ).rows,
        'version',
      );
      if (row.status !== 'submitted')
        throw new CommandError('conflict', 'Only a submitted version can be published');
      // The submitter and the publisher differ (a change set is approved by someone else), unless nobody else may publish.
      if (row.submitted_by === ctx.actor.userId) {
        const need = (
          await ctx.client.query<{ v: string | null }>(`select core.config_value($1, $2) #>> '{}' as v`, [
            'reporting.template.second_approver',
            ctx.companyId,
          ])
        ).rows[0]?.v;
        if (need !== 'false') {
          const others = first(
            (
              await ctx.client.query<{ n: number }>('select reporting.other_publishers($1) as n', [
                ctx.companyId,
              ])
            ).rows,
          ).n;
          if (others > 0)
            throw new CommandError(
              'forbidden',
              'A second person who may publish templates must approve this version',
            );
        }
      }
      // Re-run the checks: the contract may have moved since the submission.
      const v = await templateVersionById(ctx.client, ctx.companyId, input.versionId);
      const issues = check(toModel(v.template), documentType(registry, v.documentType), v.number);
      if (issues.length > 0) throw new CommandError('validation', describeIssues(issues), { issues });
      await ctx.client.query(
        `update reporting.print_template_version set status='published', published_by=$3, published_at=now()
          where company_id=$1 and id=$2 and status='submitted'`,
        [ctx.companyId, input.versionId, ctx.actor.userId],
      );
      await ctx.emit('reporting.template.published', {
        templateId: v.templateId,
        code: v.code,
        number: v.number,
        effectiveFrom: row.effective_from,
      });
      return { effectiveFrom: row.effective_from };
    },
  });

  const returnToDraft = defineCommand({
    name: 'reporting.template.return',
    permission: 'reporting.template.publish',
    schema: z.object({ versionId: z.uuid(), note: z.string().trim().min(1).max(500) }),
    async handler(ctx, input) {
      const row = first(
        (
          await ctx.client.query<{ status: string; version: number }>(
            'select status, version from reporting.print_template_version where company_id=$1 and id=$2',
            [ctx.companyId, input.versionId],
          )
        ).rows,
        'version',
      );
      if (row.status !== 'submitted')
        throw new CommandError('conflict', 'Only a submitted version can be returned');
      await ctx.client.query(
        `update reporting.print_template_version set status='draft', review_note=$3 where company_id=$1 and id=$2 and status='submitted'`,
        [ctx.companyId, input.versionId, input.note],
      );
      return { ok: true };
    },
  });

  const setActive = defineCommand({
    name: 'reporting.template.set_active',
    permission: (i: { active: boolean }) =>
      i.active ? 'reporting.template.edit' : 'reporting.template.deactivate',
    schema: z.object({ templateId: z.uuid(), version: z.number().int().positive(), active: z.boolean() }),
    async handler(ctx, input) {
      await ctx.updateWithVersion('reporting.print_template', input.templateId, input.version, {
        active: input.active,
      });
      return { active: input.active };
    },
  });

  return { copy, save, submit, publish, returnToDraft, setActive, check };
}

// ---------------------------------------------------------------------------------------------------------------
// Brand commands (§4.8).
const lines = z.array(bilingual).max(8);
const token = z.enum(COLOUR_TOKENS);

export const saveBrandProfile = defineCommand({
  name: 'reporting.brand.save',
  permission: (i: { id?: string }) =>
    i.id ? 'reporting.brand_profile.edit' : 'reporting.brand_profile.create',
  schema: z.object({
    id: z.uuid().optional(),
    version: z.number().int().positive().optional(),
    code,
    nameEn: z.string().trim().min(1).max(120),
    nameAr: z.string().trim().min(1).max(120),
    accent: token.default('primary'),
    text: token.default('ink'),
    footerEn: z.string().trim().max(300).optional(),
    footerAr: z.string().trim().max(300).optional(),
    legal: lines.default([]),
    bank: lines.default([]),
    assets: z
      .object({
        logo: z.uuid().nullable().optional(),
        logo_white: z.uuid().nullable().optional(),
        mark: z.uuid().nullable().optional(),
        stamp: z.uuid().nullable().optional(),
        signature: z.uuid().nullable().optional(),
      })
      .default({}),
  }),
  async handler(ctx: CommandContext, input) {
    if (Boolean(input.footerEn) !== Boolean(input.footerAr))
      throw new CommandError('validation', 'A footer needs both an English and an Arabic text');
    const cols = {
      code: input.code,
      name_en: input.nameEn,
      name_ar: input.nameAr,
      accent_token: input.accent,
      text_token: input.text,
      footer_en: input.footerEn || null,
      footer_ar: input.footerAr || null,
      legal: JSON.stringify({ lines: input.legal }),
      bank: JSON.stringify({ lines: input.bank }),
      logo_id: input.assets.logo ?? null,
      logo_white_id: input.assets.logo_white ?? null,
      mark_id: input.assets.mark ?? null,
      stamp_id: input.assets.stamp ?? null,
      signature_id: input.assets.signature ?? null,
    };
    if (input.id) {
      const row = await ctx.updateWithVersion('reporting.brand_profile', input.id, input.version ?? 1, cols);
      return { id: row.id as string };
    }
    const names = Object.keys(cols);
    const r = await ctx.client.query<{ id: string }>(
      `insert into reporting.brand_profile (company_id, ${names.join(', ')})
       values ($1, ${names.map((_, i) => `$${i + 2}`).join(', ')}) returning id`,
      [ctx.companyId, ...Object.values(cols)],
    );
    return { id: first(r.rows).id };
  },
});

export const uploadBrandAsset = defineCommand({
  name: 'reporting.brand.upload',
  permission: 'reporting.brand_asset.create',
  schema: z.object({
    kind: z.enum(['logo', 'logo_white', 'mark', 'stamp', 'signature']),
    name: z.string().trim().min(1).max(120),
    contentBase64: z.string().min(8).max(700_000),
  }),
  async handler(ctx, input) {
    const bytes = Buffer.from(input.contentBase64, 'base64');
    // The type is read from the file itself, never from its name (§4.8 step 3: size and type are checked).
    const png = bytes.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
    const jpeg = bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff;
    if (!png && !jpeg) throw new CommandError('validation', 'The image must be a PNG or JPEG file');
    if (bytes.length > 500_000) throw new CommandError('validation', 'The image is larger than 500 KB');
    const r = await ctx.client.query<{ id: string }>(
      `insert into reporting.brand_asset (company_id, kind, mime, name, size_bytes, sha256, content)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [
        ctx.companyId,
        input.kind,
        png ? 'image/png' : 'image/jpeg',
        input.name,
        bytes.length,
        createHash('sha256').update(bytes).digest('hex'),
        bytes,
      ],
    );
    return { id: first(r.rows).id };
  },
});

export const setBrandProfileActive = defineCommand({
  name: 'reporting.brand.set_active',
  permission: 'reporting.brand_profile.deactivate',
  schema: z.object({ id: z.uuid(), version: z.number().int().positive(), active: z.boolean() }),
  async handler(ctx, input) {
    await ctx.updateWithVersion('reporting.brand_profile', input.id, input.version, { active: input.active });
    return { active: input.active };
  },
});
