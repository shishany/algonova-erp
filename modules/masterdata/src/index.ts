import { CommandError, defineCommand, withActor, type Actor, type CommandContext } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import type pg from 'pg';
import { z } from 'zod';

// Phase 04 master data commands: parties, bank accounts, rates, products, price lists, departments.
// Every write goes through a command (validated, permission-checked, idempotent, audited). Rules that must hold whatever
// the caller does (locks, overlaps, second-person confirmation) live in the database; the commands add the workflow.

type Row = Record<string, unknown>;
export const rows = async <T extends Row = Row>(ctx: CommandContext, sql: string, params: unknown[] = []) =>
  (await ctx.client.query<T>(sql, params)).rows;
export const one = async <T extends Row = Row>(ctx: CommandContext, sql: string, params: unknown[] = []) => {
  const r = (await rows<T>(ctx, sql, params))[0];
  if (!r) throw new CommandError('not_found', 'The record does not exist or is not visible');
  return r;
};
export const today = async (ctx: CommandContext) =>
  (await one<{ d: string }>(ctx, 'select core.business_date()::text as d')).d;

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);

export const SERIES = {
  party: 'masterdata.party',
  product: 'masterdata.product',
} as const;

// ---------------------------------------------------------------------------------------------------------------
// Parties
export const ROLES = ['customer', 'supplier', 'contact', 'employee', 'partner'] as const;

export const createParty = defineCommand({
  name: 'masterdata.party.create',
  permission: 'masterdata.party.create',
  api: {
    exposure: 'api',
    summaryEn: 'Create a party (customer, supplier, contact, employee or partner)',
    summaryAr: 'إنشاء طرف (عميل أو مورد أو جهة اتصال أو موظف أو شريك)',
  },
  schema: z.object({
    kind: z.enum(['organisation', 'person']),
    nameEn: z.string().trim().min(1).optional(),
    nameAr: z.string().trim().min(1).optional(),
    legalNameEn: z.string().optional(),
    legalNameAr: z.string().optional(),
    country: z.string().length(2),
    language: z.enum(['ar', 'en']).default('ar'),
    roles: z.array(z.enum(ROLES)).min(1),
    vat: z.string().optional(),
    cr: z.string().optional(),
    nationalId: z.string().optional(),
    email: z.string().optional(),
    mobile: z.string().optional(),
    /** The user saw the similar-name warnings and says this is a new party (recorded as "needs review"). */
    confirmNew: z.boolean().default(false),
    source: z.string().default('manual'),
    externalId: z.string().optional(),
  }),
  async handler(ctx, i) {
    if (!i.nameEn && !i.nameAr)
      throw new CommandError('validation', 'A name in at least one language is required');
    if (i.externalId) {
      // Import twice updates instead of duplicating (acceptance 11).
      const existing = await rows<{ id: string; code: string }>(
        ctx,
        'select id, code from masterdata.party where company_id=$1 and source=$2 and external_id=$3',
        [ctx.companyId, i.source, i.externalId],
      );
      if (existing[0]) {
        await rows(
          ctx,
          'update masterdata.party set name_en=coalesce($3,name_en), name_ar=coalesce($4,name_ar) where company_id=$1 and id=$2',
          [ctx.companyId, existing[0].id, i.nameEn ?? null, i.nameAr ?? null],
        );
        return { id: existing[0].id, code: existing[0].code, updated: true, warnings: [] as unknown[] };
      }
    }
    const dups = await rows<{ party_id: string; severity: string; reason: string; score: string }>(
      ctx,
      'select * from masterdata.find_duplicates($1,$2,$3,$4,$5,$6,$7)',
      [
        ctx.companyId,
        `${i.nameEn ?? ''} ${i.nameAr ?? ''}`,
        i.vat ?? null,
        i.cr ?? null,
        i.nationalId ?? null,
        i.email ?? null,
        i.mobile ?? null,
      ],
    );
    const blocked = dups.find((d) => d.severity === 'block');
    if (blocked)
      throw new CommandError(
        'validation',
        `This party already exists (${blocked.reason}); open the existing party`,
        {
          existingPartyId: blocked.party_id,
        },
      );
    const warnings = dups.filter((d) => d.severity === 'warn');
    if (warnings.length && !i.confirmNew)
      throw new CommandError(
        'validation',
        'Similar parties exist; confirm this is a new party or open the existing one',
        {
          candidates: warnings,
        },
      );
    const date = await today(ctx);
    const num = await issueNumber(ctx, {
      series: SERIES.party,
      documentType: 'masterdata.party',
      documentId: null,
      docDate: date,
    });
    const p = await one<{ id: string }>(
      ctx,
      `insert into masterdata.party (company_id, code, kind, name_en, name_ar, legal_name_en, legal_name_ar, country, language, data_quality, source, external_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) returning id`,
      [
        ctx.companyId,
        num.number,
        i.kind,
        i.nameEn ?? null,
        i.nameAr ?? null,
        i.legalNameEn ?? null,
        i.legalNameAr ?? null,
        i.country,
        i.language,
        warnings.length ? 'needs_review' : 'incomplete',
        i.source,
        i.externalId ?? null,
      ],
    );
    const ident = async (type: string, number?: string) => {
      if (number)
        await rows(
          ctx,
          'insert into masterdata.party_identifier (company_id, party_id, type, number, issuing_country) values ($1,$2,$3,$4,$5)',
          [ctx.companyId, p.id, type, number, i.country],
        );
    };
    await ident('vat', i.vat);
    await ident('cr', i.cr);
    await ident('national_id', i.nationalId);
    if (i.email)
      await rows(
        ctx,
        "insert into masterdata.party_channel (company_id, party_id, kind, value, purposes) values ($1,$2,'email',$3,'{general,invoices}')",
        [ctx.companyId, p.id, i.email],
      );
    if (i.mobile)
      await rows(
        ctx,
        "insert into masterdata.party_channel (company_id, party_id, kind, value) values ($1,$2,'mobile',$3)",
        [ctx.companyId, p.id, i.mobile],
      );
    for (const role of i.roles)
      await rows(ctx, 'insert into masterdata.party_role (company_id, party_id, role) values ($1,$2,$3)', [
        ctx.companyId,
        p.id,
        role,
      ]);
    await ctx.emit('masterdata.party.created', { partyId: p.id, roles: i.roles });
    return { id: p.id, code: num.number, updated: false, warnings };
  },
});

export const addRole = defineCommand({
  name: 'masterdata.party.add_role',
  permission: 'masterdata.party.edit',
  schema: z.object({
    partyId: uuid,
    role: z.enum(ROLES),
    partyGroupId: uuid.optional(),
    paymentTermsId: uuid.optional(),
    taxStatus: z.string().optional(),
    currency: z.string().length(3).optional(),
  }),
  async handler(ctx, i) {
    await one(ctx, 'select id from masterdata.party where company_id=$1 and id=$2', [
      ctx.companyId,
      i.partyId,
    ]);
    const g = i.partyGroupId
      ? await one<{ default_payment_terms_id: string | null; default_tax_status: string | null }>(
          ctx,
          'select default_payment_terms_id, default_tax_status from masterdata.party_group where company_id=$1 and id=$2',
          [ctx.companyId, i.partyGroupId],
        )
      : null;
    const base = (
      await one<{ base_currency: string }>(ctx, 'select base_currency from core.company where id=$1', [
        ctx.companyId,
      ])
    ).base_currency;
    const r = await one<{ id: string }>(
      ctx,
      `insert into masterdata.party_role (company_id, party_id, role, party_group_id, payment_terms_id, tax_status, currency)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [
        ctx.companyId,
        i.partyId,
        i.role,
        i.partyGroupId ?? null,
        i.paymentTermsId ?? g?.default_payment_terms_id ?? null,
        i.taxStatus ?? g?.default_tax_status ?? null,
        ['customer', 'supplier'].includes(i.role) ? (i.currency ?? base) : null,
      ],
    );
    await ctx.emit('masterdata.party_role.added', { partyId: i.partyId, role: i.role });
    return { id: r.id };
  },
});

/** Activation (§3.1 step 5): a role cannot become active below 100% of its required items. */
export const activateRole = defineCommand({
  name: 'masterdata.party.activate',
  permission: 'masterdata.party.edit',
  schema: z.object({ partyId: uuid, role: z.enum(ROLES) }),
  async handler(ctx, i) {
    const c = await one<{ present: number; required: number; missing: string[] }>(
      ctx,
      'select * from masterdata.party_completeness($1,$2,$3)',
      [ctx.companyId, i.partyId, i.role],
    );
    const score = c.required === 0 ? 100 : (c.present / c.required) * 100;
    await rows(ctx, 'update masterdata.party set completeness=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.partyId,
      score.toFixed(2),
    ]);
    if (c.missing.length)
      throw new CommandError('validation', `Missing required items: ${c.missing.join(', ')}`, {
        missing: c.missing,
      });
    const role = await one<{ id: string; party_group_id: string | null }>(
      ctx,
      'select id, party_group_id from masterdata.party_role where company_id=$1 and party_id=$2 and role=$3',
      [ctx.companyId, i.partyId, i.role],
    );
    if (role.party_group_id) {
      const g = await one<{ activation_requires_approval: boolean }>(
        ctx,
        'select activation_requires_approval from masterdata.party_group where company_id=$1 and id=$2',
        [ctx.companyId, role.party_group_id],
      );
      if (g.activation_requires_approval) {
        const ok = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
          ctx.companyId,
          'masterdata.party_group.edit',
        ]);
        if (!ok.ok) return { status: 'pending_approval' as const };
      }
    }
    await rows(ctx, "update masterdata.party_role set status='active' where company_id=$1 and id=$2", [
      ctx.companyId,
      role.id,
    ]);
    await rows(
      ctx,
      "update masterdata.party set status='active', data_quality=case when data_quality='needs_review' then data_quality else 'valid' end where company_id=$1 and id=$2 and status='draft'",
      [ctx.companyId, i.partyId],
    );
    await ctx.emit('masterdata.party.activated', { partyId: i.partyId, role: i.role });
    return { status: 'active' as const };
  },
});

export const blockRole = defineCommand({
  name: 'masterdata.party.block',
  permission: 'masterdata.party.edit',
  schema: z.object({
    partyId: uuid,
    role: z.enum(ROLES).optional(),
    purposes: z.array(z.enum(['order', 'delivery', 'invoicing', 'payment', 'posting'])).default([]),
    reason: z.string().min(1),
    unblock: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    if (!i.role) {
      // Block (or unblock) the party: every role stops for new documents.
      await rows(
        ctx,
        'update masterdata.party set status=$3, block_reason=$4 where company_id=$1 and id=$2',
        [ctx.companyId, i.partyId, i.unblock ? 'active' : 'blocked', i.unblock ? null : i.reason],
      );
    } else if (i.unblock) {
      await rows(
        ctx,
        "update masterdata.party_role set status='active', blocks='{}', block_reason=null where company_id=$1 and party_id=$2 and role=$3",
        [ctx.companyId, i.partyId, i.role],
      );
    } else {
      await rows(
        ctx,
        "update masterdata.party_role set status=case when cardinality($4::text[])=0 then 'blocked' else status end, blocks=$4, block_reason=$5 where company_id=$1 and party_id=$2 and role=$3",
        [ctx.companyId, i.partyId, i.role, i.purposes, i.reason],
      );
    }
    await ctx.emit(i.unblock ? 'masterdata.party.unblocked' : 'masterdata.party.blocked', {
      partyId: i.partyId,
      role: i.role ?? null,
    });
    return { ok: true };
  },
});

/** Locked fields change only through a change request (§3.5); the second person decides, both values stay in the history. */
/**
 * Import only: sets the status an imported party had in the old system, and keeps what has no field in the new model
 * under `custom.import` (parties.md §9). Activation through the normal command needs a complete party; an imported
 * active client is incomplete by definition, so it keeps its status and shows as incomplete until finance completes it.
 */
export const setImportedStatus = defineCommand({
  name: 'masterdata.party.set_imported_status',
  permission: 'masterdata.party.edit',
  schema: z.object({
    partyId: uuid,
    status: z.enum(['draft', 'active', 'blocked']),
    blockReason: z.string().optional(),
    importInfo: z.record(z.string(), z.unknown()).default({}),
  }),
  async handler(ctx, i) {
    const p = await one<{ source: string }>(
      ctx,
      'select source from masterdata.party where company_id=$1 and id=$2',
      [ctx.companyId, i.partyId],
    );
    if (p.source === 'manual')
      throw new CommandError('validation', 'Only an imported party can take an imported status');
    if (i.status === 'blocked' && !i.blockReason)
      throw new CommandError('validation', 'A blocked party needs a reason');
    await rows(
      ctx,
      `update masterdata.party set status=$3, block_reason=$4, custom=jsonb_set(custom, '{import}', $5::jsonb, true)
        where company_id=$1 and id=$2`,
      [
        ctx.companyId,
        i.partyId,
        i.status,
        i.status === 'blocked' ? i.blockReason : null,
        JSON.stringify(i.importInfo),
      ],
    );
    if (i.status === 'active')
      await rows(
        ctx,
        "update masterdata.party_role set status='active' where company_id=$1 and party_id=$2 and role='customer'",
        [ctx.companyId, i.partyId],
      );
    return { ok: true };
  },
});

export const requestPartyChange = defineCommand({
  name: 'masterdata.party.request_change',
  permission: 'masterdata.party.edit',
  schema: z.object({
    partyId: uuid,
    field: z.enum(['legal_name_en', 'legal_name_ar', 'vat', 'cr', 'national_id']),
    newValue: z.string().min(1),
    reason: z.string().min(1),
  }),
  async handler(ctx, i) {
    const old = i.field.startsWith('legal_name')
      ? (
          await one<Row>(ctx, `select ${i.field} as v from masterdata.party where company_id=$1 and id=$2`, [
            ctx.companyId,
            i.partyId,
          ])
        ).v
      : (
          await rows<Row>(
            ctx,
            'select number as v from masterdata.party_identifier where company_id=$1 and party_id=$2 and type=$3 and active',
            [ctx.companyId, i.partyId, i.field === 'national_id' ? 'national_id' : i.field],
          )
        )[0]?.v;
    const r = await one<{ id: string }>(
      ctx,
      'insert into masterdata.party_change_request (company_id, party_id, field, old_value, new_value, reason, requested_by) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [ctx.companyId, i.partyId, i.field, old ?? null, i.newValue, i.reason, ctx.actor.userId],
    );
    return { id: r.id };
  },
});

export const decidePartyChange = defineCommand({
  name: 'masterdata.party.decide_change',
  permission: 'masterdata.party.deactivate',
  schema: z.object({ changeRequestId: uuid, approve: z.boolean() }),
  async handler(ctx, i) {
    const cr = await one<{
      party_id: string;
      field: string;
      new_value: string;
      old_value: string | null;
      requested_by: string;
      status: string;
    }>(ctx, 'select * from masterdata.party_change_request where company_id=$1 and id=$2', [
      ctx.companyId,
      i.changeRequestId,
    ]);
    if (cr.status !== 'requested')
      throw new CommandError('validation', 'This change request is already decided');
    if (cr.requested_by === ctx.actor.userId)
      throw new CommandError('forbidden', 'You cannot decide your own change request');
    if (!i.approve) {
      await rows(
        ctx,
        "update masterdata.party_change_request set status='rejected', decided_by=$3 where company_id=$1 and id=$2",
        [ctx.companyId, i.changeRequestId, ctx.actor.userId],
      );
      return { applied: false };
    }
    await rows(ctx, "select set_config('app.change_request', 'on', true)");
    if (cr.field.startsWith('legal_name')) {
      const date = await today(ctx);
      await rows(
        ctx,
        `update masterdata.party_name_history set valid_to=$3::date - 1 where company_id=$1 and party_id=$2 and valid_to is null`,
        [ctx.companyId, cr.party_id, date],
      );
      await rows(ctx, `update masterdata.party set ${cr.field}=$3 where company_id=$1 and id=$2`, [
        ctx.companyId,
        cr.party_id,
        cr.new_value,
      ]);
      const p = await one<{ legal_name_en: string | null; legal_name_ar: string | null }>(
        ctx,
        'select legal_name_en, legal_name_ar from masterdata.party where company_id=$1 and id=$2',
        [ctx.companyId, cr.party_id],
      );
      await rows(
        ctx,
        'insert into masterdata.party_name_history (company_id, party_id, legal_name_en, legal_name_ar, valid_from) values ($1,$2,$3,$4,$5)',
        [ctx.companyId, cr.party_id, p.legal_name_en, p.legal_name_ar, date],
      );
    } else {
      await rows(
        ctx,
        'update masterdata.party_identifier set number=$4 where company_id=$1 and party_id=$2 and type=$3 and active',
        [ctx.companyId, cr.party_id, cr.field, cr.new_value],
      );
    }
    await rows(ctx, "select set_config('app.change_request', '', true)");
    await rows(
      ctx,
      "update masterdata.party_change_request set status='applied', decided_by=$3 where company_id=$1 and id=$2",
      [ctx.companyId, i.changeRequestId, ctx.actor.userId],
    );
    await ctx.emit('masterdata.party.changed', { partyId: cr.party_id, field: cr.field });
    return { applied: true };
  },
});

export const addRelationship = defineCommand({
  name: 'masterdata.party.add_relationship',
  permission: 'masterdata.party.edit',
  schema: z.object({
    fromPartyId: uuid,
    toPartyId: uuid,
    kind: z.enum([
      'parent_of',
      'invoice_to',
      'deliver_to',
      'end_client_of',
      'contact_of',
      'employee_of',
      'partner_of',
    ]),
    jobTitleEn: z.string().optional(),
    purposes: z.array(z.enum(['sales', 'finance', 'technical', 'legal', 'management'])).default([]),
    isPrimary: z.boolean().default(false),
    validFrom: iso.optional(),
  }),
  async handler(ctx, i) {
    if (i.kind === 'contact_of' && i.isPrimary) {
      // At most one primary contact per organisation and purpose (§3.3 rule 4).
      const clash = await rows(
        ctx,
        `select 1 from masterdata.party_relationship where company_id=$1 and to_party_id=$2 and kind='contact_of' and active and is_primary and valid_to is null and purposes && $3::text[]`,
        [ctx.companyId, i.toPartyId, i.purposes],
      );
      if (clash.length)
        throw new CommandError(
          'validation',
          'The organisation already has a primary contact for one of these purposes',
        );
    }
    // The same live link twice returns the first one (an import run again must not duplicate links).
    const same = await rows<{ id: string }>(
      ctx,
      'select id from masterdata.party_relationship where company_id=$1 and from_party_id=$2 and to_party_id=$3 and kind=$4 and active and valid_to is null',
      [ctx.companyId, i.fromPartyId, i.toPartyId, i.kind],
    );
    if (same[0]) return { id: same[0].id };
    const r = await one<{ id: string }>(
      ctx,
      `insert into masterdata.party_relationship (company_id, from_party_id, to_party_id, kind, job_title_en, purposes, is_primary, valid_from)
       values ($1,$2,$3,$4,$5,$6,$7,coalesce($8::date, date '2000-01-01')) returning id`,
      [
        ctx.companyId,
        i.fromPartyId,
        i.toPartyId,
        i.kind,
        i.jobTitleEn ?? null,
        i.purposes,
        i.isPrimary,
        i.validFrom ?? null,
      ],
    );
    return { id: r.id };
  },
});

export const endRelationship = defineCommand({
  name: 'masterdata.party.end_relationship',
  permission: 'masterdata.party.edit',
  schema: z.object({ relationshipId: uuid, endOn: iso }),
  async handler(ctx, i) {
    await rows(ctx, 'update masterdata.party_relationship set valid_to=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.relationshipId,
      i.endOn,
    ]);
    return { ok: true };
  },
});

// Bank accounts (§3.6): the requester cannot confirm; the bank letter is required; the database enforces both.
export const requestBankAccount = defineCommand({
  name: 'masterdata.party.request_bank_account',
  permission: 'masterdata.party_bank_account.create',
  schema: z.object({
    partyId: uuid,
    iban: z.string().regex(/^[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}$/),
    accountName: z.string().optional(),
    currency: z.string().length(3).optional(),
    bank: z.string().optional(),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into masterdata.party_bank_account (company_id, party_id, iban, account_name, currency, bank, requested_by) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [
        ctx.companyId,
        i.partyId,
        i.iban,
        i.accountName ?? null,
        i.currency ?? null,
        i.bank ?? null,
        ctx.actor.userId,
      ],
    );
    await ctx.emit('masterdata.party_bank_account.requested', { partyId: i.partyId, accountId: r.id });
    return { id: r.id };
  },
});

export const confirmBankAccount = defineCommand({
  name: 'masterdata.party.confirm_bank_account',
  permission: 'masterdata.party_bank_account.confirm',
  schema: z.object({ accountId: uuid, evidenceAttachmentId: uuid, reject: z.boolean().default(false) }),
  async handler(ctx, i) {
    const a = await one<{ requested_by: string }>(
      ctx,
      'select requested_by from masterdata.party_bank_account where company_id=$1 and id=$2',
      [ctx.companyId, i.accountId],
    );
    if (a.requested_by === ctx.actor.userId)
      throw new CommandError('forbidden', 'The requester cannot confirm their own bank account');
    await rows(
      ctx,
      `update masterdata.party_bank_account set state=$3, confirmed_by=$4, confirmed_at=now(), evidence_attachment_id=$5 where company_id=$1 and id=$2`,
      [
        ctx.companyId,
        i.accountId,
        i.reject ? 'rejected' : 'confirmed',
        ctx.actor.userId,
        i.evidenceAttachmentId,
      ],
    );
    if (!i.reject) await ctx.emit('masterdata.party_bank_account.confirmed', { accountId: i.accountId });
    return { ok: true };
  },
});

/** Credit limit (§4.9): dated, a new limit closes the previous one. The check itself belongs to finance (phase 05). */
export const setCreditLimit = defineCommand({
  name: 'masterdata.party.set_credit_limit',
  permission: 'masterdata.credit_limit.create',
  schema: z.object({
    partyRoleId: uuid,
    amount: z.string().regex(/^\d+(\.\d{1,4})?$/),
    currency: z.string().length(3),
    tolerancePct: z.string().default('0'),
    validFrom: iso,
    reason: z.string().optional(),
  }),
  async handler(ctx, i) {
    await rows(
      ctx,
      'update masterdata.credit_limit set valid_to=$3::date - 1 where company_id=$1 and party_role_id=$2 and active and valid_to is null',
      [ctx.companyId, i.partyRoleId, i.validFrom],
    );
    const r = await one<{ id: string }>(
      ctx,
      'insert into masterdata.credit_limit (company_id, party_role_id, amount, currency, tolerance_pct, valid_from, reason) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [ctx.companyId, i.partyRoleId, i.amount, i.currency, i.tolerancePct, i.validFrom, i.reason ?? null],
    );
    await ctx.emit('masterdata.credit_limit.changed', { partyRoleId: i.partyRoleId });
    return { id: r.id };
  },
});

/** Merging duplicates (§3.8): everything moves to the kept party; the merged party is blocked, deactivated and points to it. */
export const mergeParties = defineCommand({
  name: 'masterdata.party.merge',
  permission: 'masterdata.party.merge',
  schema: z.object({ keptPartyId: uuid, mergedPartyId: uuid }),
  async handler(ctx, i) {
    if (i.keptPartyId === i.mergedPartyId)
      throw new CommandError('validation', 'Choose two different parties');
    await one(
      ctx,
      'select id from masterdata.party where company_id=$1 and id=$2 and merged_into_id is null',
      [ctx.companyId, i.keptPartyId],
    );
    const m = await one<{ id: string }>(
      ctx,
      'select id from masterdata.party where company_id=$1 and id=$2 and merged_into_id is null',
      [ctx.companyId, i.mergedPartyId],
    );
    const moved: Record<string, number> = {};
    // Roles the kept party lacks move; the rest of the merged party's roles close.
    moved.roles = (
      await rows(
        ctx,
        `update masterdata.party_role r set party_id=$3 where r.company_id=$1 and r.party_id=$2
        and not exists (select 1 from masterdata.party_role k where k.company_id=$1 and k.party_id=$3 and k.role=r.role) returning r.id`,
        [ctx.companyId, m.id, i.keptPartyId],
      )
    ).length;
    await rows(
      ctx,
      "update masterdata.party_role set active=false, status='blocked', block_reason='merged' where company_id=$1 and party_id=$2",
      [ctx.companyId, m.id],
    );
    moved.addresses = (
      await rows(
        ctx,
        'update masterdata.party_address set party_id=$3 where company_id=$1 and party_id=$2 returning id',
        [ctx.companyId, m.id, i.keptPartyId],
      )
    ).length;
    moved.channels = (
      await rows(
        ctx,
        'update masterdata.party_channel set party_id=$3 where company_id=$1 and party_id=$2 returning id',
        [ctx.companyId, m.id, i.keptPartyId],
      )
    ).length;
    moved.bank_accounts = (
      await rows(
        ctx,
        'update masterdata.party_bank_account set party_id=$3 where company_id=$1 and party_id=$2 returning id',
        [ctx.companyId, m.id, i.keptPartyId],
      )
    ).length;
    moved.relationships =
      (
        await rows(
          ctx,
          'update masterdata.party_relationship set from_party_id=$3 where company_id=$1 and from_party_id=$2 returning id',
          [ctx.companyId, m.id, i.keptPartyId],
        )
      ).length +
      (
        await rows(
          ctx,
          'update masterdata.party_relationship set to_party_id=$3 where company_id=$1 and to_party_id=$2 returning id',
          [ctx.companyId, m.id, i.keptPartyId],
        )
      ).length;
    await rows(
      ctx,
      'update masterdata.party_identifier set active=false where company_id=$1 and party_id=$2',
      [ctx.companyId, m.id],
    );
    await rows(
      ctx,
      "update masterdata.party set merged_into_id=$3, status='blocked', block_reason='merged', active=false where company_id=$1 and id=$2",
      [ctx.companyId, m.id, i.keptPartyId],
    );
    await rows(
      ctx,
      'insert into masterdata.party_merge (company_id, kept_party_id, merged_party_id, moved, approved_by) values ($1,$2,$3,$4,$5)',
      [ctx.companyId, i.keptPartyId, m.id, JSON.stringify(moved), ctx.actor.userId],
    );
    await ctx.emit('masterdata.party.merged', { keptPartyId: i.keptPartyId, mergedPartyId: m.id });
    return { moved };
  },
});

/** Lookup by code or external id follows a merge to the kept party (acceptance 7). */
export async function resolveParty(pool: pg.Pool, actor: Actor, companyId: string, code: string) {
  return withActor(pool, actor, companyId, async (client) => {
    const r = await client.query<{ id: string; code: string }>(
      `with recursive chain as (
         select p.id, p.code, p.merged_into_id from masterdata.party p where p.company_id=$1 and (p.code=$2 or p.external_id=$2)
         union all select k.id, k.code, k.merged_into_id from masterdata.party k join chain c on k.id = c.merged_into_id and k.company_id=$1)
       select id, code from chain where merged_into_id is null limit 1`,
      [companyId, code],
    );
    return r.rows[0] ?? null;
  });
}

// ---------------------------------------------------------------------------------------------------------------
// Currencies and rates
export const enterRate = defineCommand({
  name: 'core.exchange_rate.enter',
  permission: 'core.exchange_rate.create',
  schema: z.object({
    rateType: z.enum(['daily', 'month_end', 'budget', 'agreed']).default('daily'),
    from: z.string().length(3),
    to: z.string().length(3),
    rateDate: iso,
    rate: z.string().regex(/^\d+(\.\d{1,9})?$/),
    rateSource: z.enum(['bulletin', 'bank', 'agreement', 'upload', 'manual', 'connector']).default('manual'),
    sourceRef: z.string().optional(),
    reason: z.string().optional(),
  }),
  async handler(ctx, i) {
    const last = await rows<{ seq: number | null }>(
      ctx,
      'select max(sequence) as seq from core.exchange_rate where company_id=$1 and rate_type=$2 and from_currency=$3 and to_currency=$4 and rate_date=$5',
      [ctx.companyId, i.rateType, i.from, i.to, i.rateDate],
    );
    const seq = (last[0]?.seq ?? 0) + 1;
    if (seq > 1 && !i.reason) throw new CommandError('validation', 'A correction needs a reason');
    const r = await one<{ id: string }>(
      ctx,
      'insert into core.exchange_rate (company_id, rate_type, from_currency, to_currency, rate_date, sequence, rate, rate_source, source_ref, reason) values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id',
      [
        ctx.companyId,
        i.rateType,
        i.from,
        i.to,
        i.rateDate,
        seq,
        i.rate,
        i.rateSource,
        i.sourceRef ?? null,
        i.reason ?? null,
      ],
    );
    return { id: r.id, sequence: seq };
  },
});

/** The dated rate for a pair (currencies-and-rates.md §5); null when nothing applies, so the caller takes the stricter path. */
export async function lookupRate(ctx: CommandContext, from: string, to: string, on: string, type = 'daily') {
  const r = await rows<{ rate: string; kind: string; ref: string | null; rate_date: string }>(
    ctx,
    'select rate::text, kind, ref, rate_date::text from core.exchange_rate_lookup($1,$2,$3,$4,$5)',
    [ctx.companyId, from, to, on, type],
  );
  return r[0] ?? null;
}

// ---------------------------------------------------------------------------------------------------------------
// Products and price lists
export const createProduct = defineCommand({
  name: 'masterdata.product.create',
  permission: 'masterdata.product.create',
  api: {
    exposure: 'api',
    summaryEn: 'Create a product or service',
    summaryAr: 'إنشاء منتج أو خدمة',
  },
  schema: z.object({
    kind: z.enum(['stock_item', 'non_stock_item', 'service', 'recurring_service']),
    categoryId: uuid,
    nameEn: z.string().optional(),
    nameAr: z.string().optional(),
    baseUnit: z.string().optional(),
    taxCategory: z.string().optional(),
    billingPattern: z.enum(['once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use']).optional(),
    code: z.string().optional(),
    source: z.string().default('manual'),
    externalId: z.string().optional(),
  }),
  async handler(ctx, i) {
    const def = (
      await one<{ d: Record<string, unknown> }>(ctx, 'select masterdata.category_defaults($1,$2) as d', [
        ctx.companyId,
        i.categoryId,
      ])
    ).d;
    const baseUnit = i.baseUnit ?? (def.base_unit as string | undefined);
    const tax = i.taxCategory ?? (def.tax_category as string | undefined);
    if (!baseUnit || !tax)
      throw new CommandError(
        'validation',
        'The base unit and the tax category are required (set them or give the category a default)',
      );
    if (i.externalId) {
      const again = await rows<{ id: string; code: string }>(
        ctx,
        'select id, code from masterdata.product where company_id=$1 and source=$2 and external_id=$3',
        [ctx.companyId, i.source, i.externalId],
      );
      if (again[0]) return { id: again[0].id, code: again[0].code, defaults: def };
    }
    const isService = i.kind === 'service' || i.kind === 'recurring_service';
    const code =
      i.code ??
      (
        await issueNumber(ctx, {
          series: SERIES.product,
          documentType: 'masterdata.product',
          documentId: null,
          docDate: await today(ctx),
        })
      ).number;
    const p = await one<{ id: string }>(
      ctx,
      `insert into masterdata.product (company_id, code, kind, category_id, name_en, name_ar, base_unit, sales_unit, tax_category, billing_pattern, is_sold, is_purchased, source, external_id)
       values ($1,$2,$3,$4,$5,$6,$7,$7,$8,$9,$10,$11,$12,$13) returning id`,
      [
        ctx.companyId,
        code,
        i.kind,
        i.categoryId,
        i.nameEn ?? null,
        i.nameAr ?? null,
        baseUnit,
        tax,
        isService ? (i.billingPattern ?? (def.billing_pattern as string | undefined) ?? null) : null,
        (def.is_sold as boolean | undefined) ?? true,
        (def.is_purchased as boolean | undefined) ?? false,
        i.source,
        i.externalId ?? null,
      ],
    );
    await rows(
      ctx,
      'insert into masterdata.product_unit (company_id, product_id, unit, factor_to_base, is_default_sales) values ($1,$2,$3,1,true)',
      [ctx.companyId, p.id, baseUnit],
    );
    return { id: p.id, code, defaults: def };
  },
});

export const createPriceList = defineCommand({
  name: 'masterdata.price_list.create',
  permission: 'masterdata.price_list.create',
  schema: z.object({
    code: z.string(),
    nameEn: z.string(),
    nameAr: z.string(),
    kind: z.enum(['standard', 'customer_group', 'customer', 'purchase']),
    currency: z.string().length(3),
    validFrom: iso,
    partyId: uuid.optional(),
    partyGroupId: uuid.optional(),
    taxInclusive: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into masterdata.price_list (company_id, code, name_en, name_ar, kind, currency, valid_from, party_id, party_group_id, tax_inclusive) values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id',
      [
        ctx.companyId,
        i.code,
        i.nameEn,
        i.nameAr,
        i.kind,
        i.currency,
        i.validFrom,
        i.partyId ?? null,
        i.partyGroupId ?? null,
        i.taxInclusive,
      ],
    );
    return { id: r.id };
  },
});

export const addPriceLine = defineCommand({
  name: 'masterdata.price_list.add_line',
  permission: 'masterdata.price_list.edit',
  schema: z.object({
    priceListId: uuid,
    productId: uuid,
    unit: z.string(),
    minQty: z.string().default('0'),
    price: z.string().regex(/^\d+(\.\d{1,4})?$/),
    discountPct: z.string().default('0'),
    validFrom: iso,
    validTo: iso.optional(),
    approve: z.boolean().default(false),
    lineSource: z.enum(['manual', 'agreement', 'mass_change', 'import']).default('manual'),
    sourceRef: z.string().optional(),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      `insert into masterdata.price_list_line (company_id, price_list_id, product_id, unit, min_qty, price, discount_pct, valid_from, valid_to, status, line_source, source_ref)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) returning id`,
      [
        ctx.companyId,
        i.priceListId,
        i.productId,
        i.unit,
        i.minQty,
        i.price,
        i.discountPct,
        i.validFrom,
        i.validTo ?? null,
        i.approve ? 'approved' : 'draft',
        i.lineSource,
        i.sourceRef ?? null,
      ],
    );
    return { id: r.id };
  },
});

export const activatePriceList = defineCommand({
  name: 'masterdata.price_list.activate',
  permission: 'masterdata.price_list.edit',
  schema: z.object({ priceListId: uuid }),
  async handler(ctx, i) {
    await rows(
      ctx,
      "update masterdata.price_list_line set status='approved' where company_id=$1 and price_list_id=$2 and status='draft'",
      [ctx.companyId, i.priceListId],
    );
    await rows(ctx, "update masterdata.price_list set status='active' where company_id=$1 and id=$2", [
      ctx.companyId,
      i.priceListId,
    ]);
    return { ok: true };
  },
});

/** A client price from an agreement (agreements §4.5): finds or opens the client's list and adds a dated, approved line. */
export async function setCustomerPrices(
  ctx: CommandContext,
  p: {
    clientPartyId: string;
    currency: string;
    validFrom: string;
    validTo?: string | null;
    sourceRef: string;
    lines: { productId: string; unit: string; price: string; minQty?: string }[];
  },
): Promise<string[]> {
  const client = await one<{ code: string }>(
    ctx,
    'select code from masterdata.party where company_id=$1 and id=$2',
    [ctx.companyId, p.clientPartyId],
  );
  const code = `CUST-${client.code}-${p.currency}`;
  let list = (
    await rows<{ id: string }>(ctx, 'select id from masterdata.price_list where company_id=$1 and code=$2', [
      ctx.companyId,
      code,
    ])
  )[0];
  if (!list)
    list = await one<{ id: string }>(
      ctx,
      `insert into masterdata.price_list (company_id, code, name_en, name_ar, kind, currency, valid_from, party_id, status, source)
       values ($1,$2,$3,$3,'customer',$4,date '2000-01-01',$5,'active','agreement') returning id`,
      [ctx.companyId, code, `Client prices ${client.code} ${p.currency}`, p.currency, p.clientPartyId],
    );
  const ids: string[] = [];
  for (const l of p.lines) {
    // A new price closes the previous one the day before; it never overwrites it (§5 rule 6).
    await rows(
      ctx,
      `update masterdata.price_list_line set valid_to=$6::date - 1 where company_id=$1 and price_list_id=$2 and product_id=$3 and unit=$4
        and min_qty=$5 and active and status='approved' and valid_to is null and valid_from < $6::date`,
      [ctx.companyId, list.id, l.productId, l.unit, l.minQty ?? '0', p.validFrom],
    );
    const r = await one<{ id: string }>(
      ctx,
      `insert into masterdata.price_list_line (company_id, price_list_id, product_id, unit, min_qty, price, valid_from, valid_to, status, line_source, source_ref)
       values ($1,$2,$3,$4,$5,$6,$7,$8,'approved','agreement',$9) returning id`,
      [
        ctx.companyId,
        list.id,
        l.productId,
        l.unit,
        l.minQty ?? '0',
        l.price,
        p.validFrom,
        p.validTo ?? null,
        p.sourceRef,
      ],
    );
    ids.push(r.id);
  }
  return ids;
}

// ---------------------------------------------------------------------------------------------------------------
// Organisation: departments drive cost centres (organisation.md §3.4, §5 rule 10).
export const createDepartment = defineCommand({
  name: 'org.department.create',
  permission: 'org.department.create',
  schema: z.object({
    code: z.string().min(1),
    nameEn: z.string(),
    nameAr: z.string(),
    parentId: uuid.optional(),
    managerPartyId: uuid.optional(),
    validFrom: iso.optional(),
  }),
  async handler(ctx, i) {
    const from = i.validFrom ?? (await today(ctx));
    const d = await one<{ id: string }>(
      ctx,
      'insert into org.department (company_id, code, name_en, name_ar, parent_id, manager_party_id) values ($1,$2,$3,$4,$5,$6) returning id',
      [ctx.companyId, i.code, i.nameEn, i.nameAr, i.parentId ?? null, i.managerPartyId ?? null],
    );
    await rows(
      ctx,
      "insert into org.department_period (company_id, department_id, parent_id, manager_party_id, name_en, name_ar, valid_from, change_kind) values ($1,$2,$3,$4,$5,$6,$7,'create')",
      [ctx.companyId, d.id, i.parentId ?? null, i.managerPartyId ?? null, i.nameEn, i.nameAr, from],
    );
    // The department's cost centre is created in the same step, with the same valid-from date; finance confirms it later.
    const cc = await one<{ id: string }>(
      ctx,
      "insert into org.cost_centre (company_id, code, name_en, name_ar, origin, department_id, valid_from) values ($1,$2,$3,$4,'department',$5,$6) returning id",
      [ctx.companyId, `CC-${i.code}`, i.nameEn, i.nameAr, d.id, from],
    );
    await rows(
      ctx,
      'insert into org.department_cost_centre (company_id, department_id, cost_centre_id, share_pct, valid_from) values ($1,$2,$3,100,$4)',
      [ctx.companyId, d.id, cc.id, from],
    );
    return { id: d.id, costCentreId: cc.id };
  },
});

/** Dated change: the period closes the day before; the cost centre's name follows the department on the same date. */
export const changeDepartment = defineCommand({
  name: 'org.department.change',
  permission: 'org.department.edit',
  schema: z.object({
    departmentId: uuid,
    validFrom: iso,
    kind: z.enum(['rename', 'move', 'manager']),
    nameEn: z.string().optional(),
    nameAr: z.string().optional(),
    parentId: uuid.nullable().optional(),
    managerPartyId: uuid.nullable().optional(),
  }),
  async handler(ctx, i) {
    const cur = await one<{
      name_en: string;
      name_ar: string;
      parent_id: string | null;
      manager_party_id: string | null;
    }>(
      ctx,
      'select name_en, name_ar, parent_id, manager_party_id from org.department where company_id=$1 and id=$2',
      [ctx.companyId, i.departmentId],
    );
    const next = {
      name_en: i.nameEn ?? cur.name_en,
      name_ar: i.nameAr ?? cur.name_ar,
      parent_id: i.parentId === undefined ? cur.parent_id : i.parentId,
      manager_party_id: i.managerPartyId === undefined ? cur.manager_party_id : i.managerPartyId,
    };
    // A change dated the same day as the open period rewrites that period; an earlier one is closed the day before.
    const same = await rows(
      ctx,
      'update org.department_period set parent_id=$3, manager_party_id=$4, name_en=$5, name_ar=$6, change_kind=$7 where company_id=$1 and department_id=$2 and valid_to is null and valid_from=$8::date returning id',
      [
        ctx.companyId,
        i.departmentId,
        next.parent_id,
        next.manager_party_id,
        next.name_en,
        next.name_ar,
        i.kind,
        i.validFrom,
      ],
    );
    if (!same.length) {
      await rows(
        ctx,
        'update org.department_period set valid_to=$3::date - 1 where company_id=$1 and department_id=$2 and valid_to is null',
        [ctx.companyId, i.departmentId, i.validFrom],
      );
      await rows(
        ctx,
        'insert into org.department_period (company_id, department_id, parent_id, manager_party_id, name_en, name_ar, valid_from, change_kind) values ($1,$2,$3,$4,$5,$6,$7,$8)',
        [
          ctx.companyId,
          i.departmentId,
          next.parent_id,
          next.manager_party_id,
          next.name_en,
          next.name_ar,
          i.validFrom,
          i.kind,
        ],
      );
    }
    await rows(
      ctx,
      'update org.department set name_en=$3, name_ar=$4, parent_id=$5, manager_party_id=$6 where company_id=$1 and id=$2',
      [ctx.companyId, i.departmentId, next.name_en, next.name_ar, next.parent_id, next.manager_party_id],
    );
    if (i.kind === 'rename')
      await rows(
        ctx,
        "update org.cost_centre set name_en=$3, name_ar=$4 where company_id=$1 and department_id=$2 and origin='department' and active",
        [ctx.companyId, i.departmentId, next.name_en, next.name_ar],
      );
    return { ok: true };
  },
});

export const createBusinessLine = defineCommand({
  name: 'org.business_line.create',
  permission: 'org.business_line.create',
  schema: z.object({ code: z.string(), nameEn: z.string(), nameAr: z.string() }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into org.business_line (company_id, code, name_en, name_ar) values ($1,$2,$3,$4) returning id',
      [ctx.companyId, i.code, i.nameEn, i.nameAr],
    );
    return { id: r.id };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// Provisioning (server-side script): numbering series for the master data documents.
export async function provisionMasterdataSeries(admin: pg.Pool, companyId: string): Promise<void> {
  const defs = [
    {
      key: SERIES.party,
      type: 'masterdata.party',
      en: 'Party',
      ar: 'طرف',
      prefix: 'P',
      pattern: '{prefix}-{seq:6}',
      reset: 'never',
    },
    {
      key: SERIES.product,
      type: 'masterdata.product',
      en: 'Product',
      ar: 'منتج',
      prefix: 'ITM',
      pattern: '{prefix}-{seq:5}',
      reset: 'never',
    },
  ];
  for (const d of defs) {
    const exists = await admin.query('select 1 from numbering.series where company_id=$1 and key=$2', [
      companyId,
      d.key,
    ]);
    if (exists.rows[0]) continue;
    const s = await admin.query<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source)
       values ($1,$2,$3,$4,$5,'standard','create','company',true,'seed') returning id`,
      [companyId, d.key, d.type, d.en, d.ar],
    );
    await admin.query(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01',$3,$4,$5,'seed')`,
      [companyId, s.rows[0]!.id, d.pattern, d.prefix, d.reset],
    );
  }
}

/** Runs another module's command inside the caller's transaction: same validation and permission check, same audit entry. */
export async function callCommand<I, O>(
  ctx: CommandContext,
  command: {
    permission: string | ((i: I) => string);
    schema: z.ZodType<I>;
    handler: (c: CommandContext, i: I) => Promise<O>;
  },
  input: unknown,
): Promise<O> {
  const parsed = command.schema.safeParse(input);
  if (!parsed.success)
    throw new CommandError(
      'validation',
      parsed.error.issues.map((x) => `${x.path.join('.')}: ${x.message}`).join('; '),
    );
  const perm =
    typeof command.permission === 'function' ? command.permission(parsed.data) : command.permission;
  const ok = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
    ctx.companyId,
    perm,
  ]);
  if (!ok.ok) throw new CommandError('forbidden', `Missing permission ${perm}`);
  return command.handler(ctx, parsed.data);
}

export * from './entities';
