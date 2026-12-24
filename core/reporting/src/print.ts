import { createHash } from 'node:crypto';
import {
  CommandError,
  canonicalJson,
  defineCommand,
  withActor,
  type Actor,
  type CommandContext,
} from '@algonova/kernel';
import type pg from 'pg';
import { z } from 'zod';
import { fontBundleVersion } from './assets';
import { compile, type PrintMark } from './compile';
import { companyTemplateVersion, effectiveCompanyTemplate, isCustomKey, loadBrandImages } from './designer';
import { type DigitSetting, riyadhStamp } from './format';
import type { Brand, DataContract, Template } from './model';
import { renderPdf } from './render';

// Print and Send, one path (report-designer.md §6 rule 2): a module registers its document types, and every print goes
// through the `reporting.document.print` command. It reads the document as the reader, decides original, copy or draft,
// renders, stores the PDF and writes the print log; for a legal document the first print after posting also stores the
// snapshot of the data as printed (§4.5).

export type DocumentState = 'draft' | 'posted' | 'cancelled';

export interface LoadedDocument {
  /** The contract data, filled as the reader (a field the reader may not see is already empty). */
  data: Record<string, unknown>;
  state: DocumentState;
  number: string | null;
  /** The company's default language, used to pick the direction of a bilingual page. */
  defaultLanguage: 'en' | 'ar';
}

export interface LoadParams {
  recordId: string;
  /** Extra parameters of a statement or report: period, currency. */
  params: Record<string, unknown>;
}

export interface DocumentType {
  key: string;
  /** A legal document stores a snapshot and the original PDF at its first print after posting. */
  legal: boolean;
  /** The catalogue permission to print this type (`ar.invoice.print`). */
  permission: string;
  contract: DataContract;
  /** The current template, and every earlier version still needed to reprint. */
  template: Template;
  history?: Template[];
  /** Fixed sample data for previews, test renders and the visual difference (§4.3 step 2). */
  sample?: Record<string, unknown>;
  load(client: pg.PoolClient, companyId: string, p: LoadParams): Promise<LoadedDocument>;
}

export class DocumentRegistry {
  private readonly types = new Map<string, DocumentType>();
  register(type: DocumentType): this {
    this.types.set(type.key, type);
    return this;
  }
  get(key: string): DocumentType | undefined {
    return this.types.get(key);
  }
  keys(): string[] {
    return [...this.types.keys()];
  }
  template(type: DocumentType, key: string, version: number): Template | undefined {
    return [type.template, ...(type.history ?? [])].find((t) => t.key === key && t.version === version);
  }
}

export type Renderer = (html: string) => Promise<Buffer>;

export const printInput = z.object({
  documentType: z.string().min(1),
  recordId: z.string().uuid(),
  language: z.enum(['en', 'ar', 'both']).default('both'),
  params: z.record(z.string(), z.unknown()).default({}),
  /** A company template by code; without one, the template in force on the print date for the document type. */
  templateCode: z.string().optional(),
});

export interface PrintResult {
  printLogId: string;
  fileId: string;
  fileName: string;
  /** 0 for the original; null for a draft or a document that is not legal. */
  copyNumber: number | null;
  mark: PrintMark['kind'] | null;
  snapshotId: string | null;
  templateKey: string;
  templateVersion: number;
  fontBundle: string;
  /** Fields that printed as a dash. */
  dashed: string[];
}

const first = <T>(rows: T[]): T => {
  const row = rows[0];
  if (row === undefined) throw new CommandError('failed', 'The database returned no row');
  return row;
};

async function digitSetting(ctx: CommandContext): Promise<{ digits: DigitSetting; hijri: boolean }> {
  const r = await ctx.client.query<{ digits: string | null; hijri: string | null }>(
    `select core.config_value('reporting.digit_setting', $1) #>> '{}' as digits,
            core.config_value('reporting.show_hijri', $1) #>> '{}' as hijri`,
    [ctx.companyId],
  );
  const row = first(r.rows);
  return { digits: row.digits === 'arabic_indic' ? 'arabic_indic' : 'western', hijri: row.hijri === 'true' };
}

/** Builds the print command over a registry of document types. */
export function createPrintCommand(registry: DocumentRegistry, render: Renderer = renderPdf) {
  return defineCommand<z.infer<typeof printInput>, PrintResult>({
    name: 'reporting.document.print',
    permission: (input) => registry.get(input.documentType)?.permission ?? 'reporting.document.print',
    schema: printInput,
    async handler(ctx, input) {
      const type = registry.get(input.documentType);
      if (!type) throw new CommandError('validation', `Unknown document type ${input.documentType}`);
      const c = ctx.client;
      // Two people printing the same legal document at once must not both become "the original".
      await c.query('select pg_advisory_xact_lock(hashtextextended($1, 0))', [
        `${ctx.companyId}:${type.key}:${input.recordId}`,
      ]);

      const live = await type.load(c, ctx.companyId, { recordId: input.recordId, params: input.params });
      const snap = type.legal
        ? (
            await c.query<{
              id: string;
              data: Record<string, unknown>;
              template_key: string;
              template_version: number;
            }>(
              'select id, data, template_key, template_version from reporting.document_snapshot where company_id=$1 and document_type=$2 and record_id=$3',
              [ctx.companyId, type.key, input.recordId],
            )
          ).rows[0]
        : undefined;

      const today = first(
        (await c.query<{ d: string }>("select (now() at time zone 'Asia/Riyadh')::date::text as d")).rows,
      ).d;
      let template = type.template;
      let brand: Brand | null = null;
      if (!snap) {
        // A company template in force today replaces the delivered one; with none, the delivered template prints.
        const own = await effectiveCompanyTemplate(c, ctx.companyId, type.key, today, input.templateCode);
        if (own) {
          template = own.template;
          brand = own.brand;
        } else if (input.templateCode)
          throw new CommandError('validation', `There is no published template ${input.templateCode}`);
      }
      let data = live.data;
      let copyNumber: number | null = null;
      let kind: PrintMark['kind'] | null = null;
      let snapshotId: string | null = null;
      let makeSnapshot = false;

      if (type.legal && live.state === 'draft') kind = 'draft';
      else if (type.legal) {
        if (snap) {
          // Every later print renders from the stored snapshot and its template version (§4.5 step 2).
          let t = registry.template(type, snap.template_key, snap.template_version);
          if (!t && isCustomKey(snap.template_key)) {
            const own = await companyTemplateVersion(
              c,
              ctx.companyId,
              snap.template_key,
              snap.template_version,
            );
            t = own?.template;
            brand = own?.brand ?? null;
          }
          if (!t)
            throw new CommandError(
              'failed',
              `Template ${snap.template_key} v${snap.template_version} is no longer available`,
            );
          template = t;
          data = snap.data;
          snapshotId = snap.id;
          const last = first(
            (
              await c.query<{ n: number | null }>(
                'select max(copy_number) as n from reporting.print_log where company_id=$1 and document_type=$2 and record_id=$3',
                [ctx.companyId, type.key, input.recordId],
              )
            ).rows,
          );
          copyNumber = (last.n ?? 0) + 1;
          kind = 'copy';
        } else {
          copyNumber = 0;
          kind = 'original';
          makeSnapshot = true;
        }
      }

      const { digits, hijri } = await digitSetting(ctx);
      const who = (
        await c.query<{ en: string; ar: string }>(
          'select display_name_en as en, display_name_ar as ar from core.app_user where id = $1',
          [ctx.actor.userId],
        )
      ).rows[0] ?? { en: '', ar: '' };
      const printedBy = input.language === 'ar' ? who.ar || who.en : who.en || who.ar;
      // A cancelled document prints with its status over the original or copy marking (§4.5 step 3).
      const mark: PrintMark | null =
        kind === null
          ? null
          : {
              kind,
              copyNumber: copyNumber ?? undefined,
              cancelled: live.state === 'cancelled',
              printedAt: riyadhStamp(new Date(), digits),
              printedBy,
            };

      const compiled = compile(template, data, {
        language: input.language,
        digits,
        hijri,
        bilingualDirection: live.defaultLanguage === 'en' ? 'ltr' : 'rtl',
        mark,
        brand,
        brandImages: await loadBrandImages(c, ctx.companyId, brand),
      });
      const started = Date.now();
      const pdf = await render(compiled.html);
      const renderMs = Date.now() - started;
      const fontBundle = fontBundleVersion();
      const label = live.number ?? input.recordId.slice(0, 8);
      const fileName =
        `${type.key}-${label}${copyNumber ? `-copy-${copyNumber}` : kind === 'draft' ? '-draft' : ''}.pdf`.replace(
          /[^A-Za-z0-9._-]/g,
          '_',
        );

      const file = first(
        (
          await c.query<{ id: string }>(
            `insert into reporting.stored_file (company_id, name, mime, size_bytes, sha256, content)
             values ($1, $2, 'application/pdf', $3, $4, $5) returning id`,
            [ctx.companyId, fileName, pdf.length, createHash('sha256').update(pdf).digest('hex'), pdf],
          )
        ).rows,
      );

      if (makeSnapshot) {
        const hash = createHash('sha256').update(canonicalJson(data)).digest('hex');
        snapshotId = first(
          (
            await c.query<{ id: string }>(
              `insert into reporting.document_snapshot
                 (company_id, document_type, record_id, contract_version, data, data_hash, pdf_file_id, template_key, template_version, font_bundle)
               values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
              [
                ctx.companyId,
                type.key,
                input.recordId,
                type.contract.version,
                JSON.stringify(data),
                hash,
                file.id,
                template.key,
                template.version,
                fontBundle,
              ],
            )
          ).rows,
        ).id;
      }

      const log = first(
        (
          await c.query<{ id: string }>(
            `insert into reporting.print_log
               (company_id, document_type, record_id, document_number, snapshot_id, copy_number, draft, language,
                template_key, template_version, font_bundle, render_ms, pdf_file_id, command_log_id)
             values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) returning id`,
            [
              ctx.companyId,
              type.key,
              input.recordId,
              live.number,
              snapshotId,
              copyNumber,
              kind === 'draft',
              input.language,
              template.key,
              template.version,
              fontBundle,
              renderMs,
              file.id,
              ctx.commandLogId,
            ],
          )
        ).rows,
      );
      await ctx.emit('reporting.document.printed', {
        documentType: type.key,
        recordId: input.recordId,
        copyNumber,
        printLogId: log.id,
      });
      return {
        printLogId: log.id,
        fileId: file.id,
        fileName,
        copyNumber,
        mark: kind,
        snapshotId,
        templateKey: template.key,
        templateVersion: template.version,
        fontBundle,
        dashed: compiled.dashed,
      };
    },
  });
}

/** A stored PDF, read as the reader (row-level security applies). */
export async function readStoredFile(
  pool: pg.Pool,
  actor: Actor,
  companyId: string,
  fileId: string,
): Promise<{ name: string; mime: string; content: Buffer } | null> {
  return withActor(pool, actor, companyId, async (client) => {
    const r = await client.query<{ name: string; mime: string; content: Buffer }>(
      'select name, mime, content from reporting.stored_file where id=$1 and company_id=$2',
      [fileId, companyId],
    );
    return r.rows[0] ?? null;
  });
}
