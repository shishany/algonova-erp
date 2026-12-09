import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import { callCommand, createParty, one, rows, setCustomerPrices, today } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';

// Phase 04 operations commands: CRM, agreements and renewals, requests and jobs, commission, Conformity Advisory.
// Each module writes only its own tables; other modules are reached through their commands (callCommand).

const uuid = z.string().uuid();
const iso = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const money = z.string().regex(/^\d+(\.\d{1,4})?$/);

export const SERIES = {
  deal: 'crm.deal',
  lead: 'crm.lead',
  quotation: 'crm.quotation',
  agreement: 'agreements.agreement',
  request: 'work.request',
  job: 'work.job',
  statement: 'commission.statement',
} as const;

const draw = async (ctx: CommandContext, series: string, docDate?: string) =>
  (
    await issueNumber(ctx, {
      series,
      documentType: series,
      documentId: null,
      docDate: docDate ?? (await today(ctx)),
    })
  ).number;

// ===============================================================================================================
// CRM
export const createLead = defineCommand({
  name: 'crm.lead.create',
  permission: 'crm.lead.create',
  schema: z.object({
    companyNameEn: z.string().optional(),
    companyNameAr: z.string().optional(),
    personNameEn: z.string().optional(),
    email: z.string().optional(),
    mobile: z.string().optional(),
    vatNumber: z.string().optional(),
    crNumber: z.string().optional(),
    leadSource: z.enum(['web', 'referral', 'call', 'event', 'import', 'partner', 'other']),
    businessLineId: uuid,
    ownerId: uuid,
    referredByPartyId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const code = await draw(ctx, SERIES.lead);
    const r = await one<{ id: string }>(
      ctx,
      `insert into crm.lead (company_id, code, company_name_en, company_name_ar, person_name_en, email, mobile, vat_number, cr_number, lead_source, business_line_id, owner_id, referred_by_party_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning id`,
      [
        ctx.companyId,
        code,
        i.companyNameEn ?? null,
        i.companyNameAr ?? null,
        i.personNameEn ?? null,
        i.email ?? null,
        i.mobile ?? null,
        i.vatNumber ?? null,
        i.crNumber ?? null,
        i.leadSource,
        i.businessLineId,
        i.ownerId,
        i.referredByPartyId ?? null,
      ],
    );
    await rows(
      ctx,
      "insert into crm.lead_status_history (company_id, lead_id, to_status) values ($1,$2,'new')",
      [ctx.companyId, r.id],
    );
    return { id: r.id, code };
  },
});

/** Qualifying creates the party through the party command (same duplicate check), then links it (fill-once). */
export const qualifyLead = defineCommand({
  name: 'crm.lead.qualify',
  permission: 'crm.lead.edit',
  schema: z.object({
    leadId: uuid,
    country: z.string().length(2).default('SA'),
    confirmNew: z.boolean().default(false),
    existingPartyId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const lead = await one<Record<string, string | null>>(
      ctx,
      'select * from crm.lead where company_id=$1 and id=$2',
      [ctx.companyId, i.leadId],
    );
    if (lead.status === 'qualified') throw new CommandError('validation', 'The lead is already qualified');
    let partyId = i.existingPartyId;
    if (!partyId) {
      const created = await callCommand(ctx, createParty, {
        kind: 'organisation',
        nameEn: lead.company_name_en ?? lead.person_name_en ?? undefined,
        nameAr: lead.company_name_ar ?? undefined,
        country: i.country,
        roles: ['customer'],
        vat: lead.vat_number ?? undefined,
        cr: lead.cr_number ?? undefined,
        email: lead.email ?? undefined,
        mobile: lead.mobile ?? undefined,
        confirmNew: i.confirmNew,
        source: 'crm',
        externalId: lead.code ?? undefined,
      });
      partyId = created.id;
    }
    await rows(ctx, "update crm.lead set status='qualified', party_id=$3 where company_id=$1 and id=$2", [
      ctx.companyId,
      i.leadId,
      partyId,
    ]);
    await rows(
      ctx,
      "insert into crm.lead_status_history (company_id, lead_id, from_status, to_status) values ($1,$2,$3,'qualified')",
      [ctx.companyId, i.leadId, lead.status],
    );
    await ctx.emit('crm.lead.qualified', { leadId: i.leadId, partyId });
    return { partyId };
  },
});

export const createDeal = defineCommand({
  name: 'crm.deal.create',
  permission: 'crm.deal.create',
  schema: z.object({
    title: z.string().min(1),
    accountPartyId: uuid,
    businessLineId: uuid,
    ownerId: uuid,
    currency: z.string().length(3),
    expectedClose: iso,
    value: money.optional(),
    leadId: uuid.optional(),
  }),
  async handler(ctx, i) {
    // End clients get no deals; deals go to their parent (§5 rule 8).
    const endClient = await rows(
      ctx,
      "select 1 from masterdata.party_relationship where company_id=$1 and from_party_id=$2 and kind='end_client_of' and active and valid_to is null",
      [ctx.companyId, i.accountPartyId],
    );
    if (endClient.length) throw new CommandError('validation', 'An end client has no deals; use its client');
    const stage = await one<{ id: string }>(
      ctx,
      "select id from crm.stage where company_id=$1 and business_line_id=$2 and active and outcome='open' order by order_no limit 1",
      [ctx.companyId, i.businessLineId],
    );
    const code = await draw(ctx, SERIES.deal);
    const d = await one<{ id: string }>(
      ctx,
      `insert into crm.deal (company_id, code, title, account_party_id, business_line_id, owner_id, stage_id, currency, expected_close, value, lead_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11) returning id`,
      [
        ctx.companyId,
        code,
        i.title,
        i.accountPartyId,
        i.businessLineId,
        i.ownerId,
        stage.id,
        i.currency,
        i.expectedClose,
        i.value ?? null,
        i.leadId ?? null,
      ],
    );
    await rows(
      ctx,
      'insert into crm.deal_stage_history (company_id, deal_id, to_stage_id, probability) select $1,$2,$3,default_probability from crm.stage where id=$3',
      [ctx.companyId, d.id, stage.id],
    );
    return { id: d.id, code };
  },
});

export const moveDeal = defineCommand({
  name: 'crm.deal.move',
  permission: 'crm.deal.move',
  schema: z.object({
    dealId: uuid,
    stageKey: z.string(),
    note: z.string().optional(),
    lostReasonKey: z.string().optional(),
    reviewOn: iso.optional(),
  }),
  async handler(ctx, i) {
    const deal = await one<{ business_line_id: string }>(
      ctx,
      'select business_line_id from crm.deal where company_id=$1 and id=$2',
      [ctx.companyId, i.dealId],
    );
    const stage = await one<{ id: string }>(
      ctx,
      'select id from crm.stage where company_id=$1 and business_line_id=$2 and key=$3 and active',
      [ctx.companyId, deal.business_line_id, i.stageKey],
    );
    if (i.reviewOn)
      await rows(ctx, 'update crm.deal set review_on=$3 where company_id=$1 and id=$2', [
        ctx.companyId,
        i.dealId,
        i.reviewOn,
      ]);
    let lost: string | null = null;
    if (i.lostReasonKey)
      lost = (
        await one<{ id: string }>(ctx, 'select id from crm.lost_reason where company_id=$1 and key=$2', [
          ctx.companyId,
          i.lostReasonKey,
        ])
      ).id;
    try {
      await rows(ctx, 'select crm.deal_move($1,$2,$3,$4,$5)', [
        ctx.companyId,
        i.dealId,
        stage.id,
        i.note ?? null,
        lost,
      ]);
    } catch (e) {
      const err = e as { code?: string; message?: string };
      if (err.code === '23514' || err.code === 'P0002')
        throw new CommandError('validation', err.message ?? 'The deal cannot move');
      throw e;
    }
    await rows(
      ctx,
      "insert into crm.activity (company_id, kind, subject, account_party_id, deal_id) select company_id,'stage_change',$3,account_party_id,id from crm.deal where company_id=$1 and id=$2",
      [ctx.companyId, i.dealId, `Stage: ${i.stageKey}`],
    );
    await ctx.emit('crm.deal.moved', { dealId: i.dealId, stage: i.stageKey });
    return { ok: true };
  },
});

export const addActivity = defineCommand({
  name: 'crm.activity.create',
  permission: 'crm.activity.create',
  schema: z.object({
    kind: z.enum(['call', 'meeting', 'email', 'note', 'site_visit', 'follow_up']),
    subject: z.string().min(1),
    body: z.string().optional(),
    accountPartyId: uuid.optional(),
    dealId: uuid.optional(),
    leadId: uuid.optional(),
    assigneeId: uuid.optional(),
    dueOn: iso.optional(),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      `insert into crm.activity (company_id, kind, subject, body, account_party_id, deal_id, lead_id, assignee_id, due_on, state)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
      [
        ctx.companyId,
        i.kind,
        i.subject,
        i.body ?? null,
        i.accountPartyId ?? null,
        i.dealId ?? null,
        i.leadId ?? null,
        i.assigneeId ?? null,
        i.dueOn ?? null,
        i.kind === 'follow_up' ? 'open' : null,
      ],
    );
    if (i.dealId)
      await rows(ctx, 'update crm.deal set last_activity_at=now() where company_id=$1 and id=$2', [
        ctx.companyId,
        i.dealId,
      ]);
    return { id: r.id };
  },
});

/** A quotation line: price from price determination on the day, tax from the dated determination rules, exact decimals. */
export const createQuotation = defineCommand({
  name: 'crm.quotation.create',
  permission: 'crm.quotation.create',
  schema: z.object({
    dealId: uuid,
    validUntil: iso,
    contactPartyId: uuid.optional(),
    lines: z
      .array(
        z.object({
          productId: uuid,
          quantity: z.string(),
          unitPrice: money.optional(),
          discountPct: z.string().default('0'),
          discountReason: z.string().optional(),
        }),
      )
      .min(1),
  }),
  async handler(ctx, i) {
    const deal = await one<{ account_party_id: string; business_line_id: string; currency: string }>(
      ctx,
      'select account_party_id, business_line_id, currency from crm.deal where company_id=$1 and id=$2',
      [ctx.companyId, i.dealId],
    );
    const date = await today(ctx);
    const co = await one<{ country: string }>(ctx, 'select country from core.company where id=$1', [
      ctx.companyId,
    ]);
    const status =
      (
        await rows<{ tax_status: string | null }>(
          ctx,
          "select tax_status from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer'",
          [ctx.companyId, deal.account_party_id],
        )
      )[0]?.tax_status ?? 'any';
    const version =
      ((
        await one<{ v: number | null }>(
          ctx,
          'select max(version) as v from crm.quotation where company_id=$1 and deal_id=$2',
          [ctx.companyId, i.dealId],
        )
      ).v ?? 0) + 1;
    const q = await one<{ id: string }>(
      ctx,
      `insert into crm.quotation (company_id, version, deal_id, account_party_id, contact_party_id, business_line_id, currency, valid_until)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning id`,
      [
        ctx.companyId,
        version,
        i.dealId,
        deal.account_party_id,
        i.contactPartyId ?? null,
        deal.business_line_id,
        deal.currency,
        i.validUntil,
      ],
    );
    let n = 0;
    for (const l of i.lines) {
      n += 1;
      const p = await one<{ sales_unit: string | null; base_unit: string; tax_category: string }>(
        ctx,
        'select sales_unit, base_unit, tax_category from masterdata.product where company_id=$1 and id=$2',
        [ctx.companyId, l.productId],
      );
      const unit = p.sales_unit ?? p.base_unit;
      const priced = (
        await rows<{ price_list_line_id: string; price: string; discount_pct: string }>(
          ctx,
          'select price_list_line_id, price::text, discount_pct::text from masterdata.price_for($1,$2,$3,$4::numeric,$5::date,$6,$7)',
          [ctx.companyId, l.productId, unit, l.quantity, date, deal.account_party_id, deal.currency],
        )
      )[0];
      const price = l.unitPrice ?? priced?.price;
      if (price === undefined) throw new CommandError('validation', 'No price found for a line; enter one');
      const taxCode = (
        await one<{ c: string | null }>(ctx, 'select tax.determine($1,$2,$3,$4,$5,$6::date) as c', [
          co.country,
          'sale',
          'domestic',
          status,
          p.tax_category,
          date,
        ])
      ).c;
      const rate = taxCode
        ? (
            await one<{ r: string | null }>(ctx, 'select tax.rate_on($1,$2::date)::text as r', [
              taxCode,
              date,
            ])
          ).r
        : null;
      // net = round(price x qty x (1 - discount), decimals); tax = round(net x rate), once per line.
      await rows(
        ctx,
        `insert into crm.quotation_line (company_id, quotation_id, line_no, product_id, quantity, unit, unit_price, price_list_line_id, discount_pct, discount_reason, net, tax_code, tax_rate, tax_amount)
         select $1,$2,$3,$4,$5::numeric,$6,$7::numeric,$8,$9::numeric,$10, n.net, $11, $12::numeric, round(n.net * coalesce($12::numeric,0) / 100, c.decimals)
         from core.currency c, lateral (select round($5::numeric * $7::numeric * (1 - $9::numeric / 100), c.decimals) as net) n where c.code = $13`,
        [
          ctx.companyId,
          q.id,
          n,
          l.productId,
          l.quantity,
          unit,
          price,
          priced?.price_list_line_id ?? null,
          l.discountPct,
          l.discountReason ?? null,
          taxCode,
          rate,
          deal.currency,
        ],
      );
    }
    await rows(
      ctx,
      `update crm.quotation q set net=t.net, tax=t.tax, gross=t.net+t.tax from (select sum(net) net, sum(tax_amount) tax from crm.quotation_line where company_id=$1 and quotation_id=$2) t where q.company_id=$1 and q.id=$2`,
      [ctx.companyId, q.id],
    );
    return { id: q.id, version };
  },
});

/** Number at issue, never on draft (§5 rule 9); earlier issued versions become superseded. */
export const issueQuotation = defineCommand({
  name: 'crm.quotation.issue',
  permission: 'crm.quotation.edit',
  schema: z.object({ quotationId: uuid }),
  async handler(ctx, i) {
    const q = await one<{ deal_id: string; number: string | null; status: string }>(
      ctx,
      'select deal_id, number, status from crm.quotation where company_id=$1 and id=$2',
      [ctx.companyId, i.quotationId],
    );
    if (q.status !== 'draft') throw new CommandError('validation', 'Only a draft can be issued');
    const prior = (
      await rows<{ number: string }>(
        ctx,
        'select number from crm.quotation where company_id=$1 and deal_id=$2 and number is not null limit 1',
        [ctx.companyId, q.deal_id],
      )
    )[0];
    const number = prior?.number ?? (await draw(ctx, SERIES.quotation));
    await rows(
      ctx,
      "update crm.quotation set status='superseded' where company_id=$1 and deal_id=$2 and status='issued'",
      [ctx.companyId, q.deal_id],
    );
    await rows(ctx, "update crm.quotation set status='issued', number=$3 where company_id=$1 and id=$2", [
      ctx.companyId,
      i.quotationId,
      number,
    ]);
    return { number };
  },
});

// ===============================================================================================================
// Agreements and renewals
export const createAgreement = defineCommand({
  name: 'agreements.agreement.create',
  permission: 'agreements.agreement.create',
  schema: z.object({
    agreementTypeKey: z.string(),
    clientPartyId: uuid,
    businessLineId: uuid,
    currency: z.string().length(3),
    ownerId: uuid,
    reference: z.string().min(1),
    startsOn: iso,
    endsOn: iso.optional(),
    dealId: uuid.optional(),
    lines: z
      .array(
        z.object({
          productId: uuid,
          quantity: z.string().default('1'),
          unitPrice: money,
          billingPattern: z.enum(['once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use']),
        }),
      )
      .default([]),
  }),
  async handler(ctx, i) {
    const t = await one<{ id: string; default_term_months: number }>(
      ctx,
      'select id, default_term_months from agreements.agreement_type where company_id=$1 and key=$2 and active',
      [ctx.companyId, i.agreementTypeKey],
    );
    const c = await one<{ role: string }>(
      ctx,
      "select role from masterdata.party_role where company_id=$1 and party_id=$2 and role='customer' and active",
      [ctx.companyId, i.clientPartyId],
    );
    void c;
    const a = await one<{ id: string }>(
      ctx,
      'insert into agreements.agreement (company_id, agreement_type_id, client_party_id, business_line_id, currency, owner_id, reference, deal_id) values ($1,$2,$3,$4,$5,$6,$7,$8) returning id',
      [
        ctx.companyId,
        t.id,
        i.clientPartyId,
        i.businessLineId,
        i.currency,
        i.ownerId,
        i.reference,
        i.dealId ?? null,
      ],
    );
    const ends =
      i.endsOn ??
      (
        await one<{ d: string }>(ctx, 'select agreements.default_term_end($1::date,$2)::text as d', [
          i.startsOn,
          t.default_term_months,
        ])
      ).d;
    const term = await one<{ id: string }>(
      ctx,
      'insert into agreements.term (company_id, agreement_id, sequence, starts_on, ends_on) values ($1,$2,1,$3,$4) returning id',
      [ctx.companyId, a.id, i.startsOn, ends],
    );
    for (const l of i.lines) {
      const p = await one<{ sales_unit: string | null; base_unit: string }>(
        ctx,
        'select sales_unit, base_unit from masterdata.product where company_id=$1 and id=$2',
        [ctx.companyId, l.productId],
      );
      await rows(
        ctx,
        'insert into agreements.agreement_line (company_id, term_id, product_id, quantity, unit, unit_price, billing_pattern, starts_on, ends_on) values ($1,$2,$3,$4,$5,$6,$7,$8,$9)',
        [
          ctx.companyId,
          term.id,
          l.productId,
          l.quantity,
          p.sales_unit ?? p.base_unit,
          l.unitPrice,
          l.billingPattern,
          i.startsOn,
          ends,
        ],
      );
    }
    return { id: a.id, termId: term.id };
  },
});

/** Approval (§3): notice dates from the configuration valid today, client prices written, one agreement price per service. */
export const approveTerm = defineCommand({
  name: 'agreements.agreement.approve',
  permission: 'agreements.agreement.approve',
  schema: z.object({ termId: uuid }),
  async handler(ctx, i) {
    const term = await one<{
      agreement_id: string;
      starts_on: string;
      ends_on: string | null;
      status: string;
      sequence: number;
    }>(
      ctx,
      'select agreement_id, starts_on::text, ends_on::text, status, sequence from agreements.term where company_id=$1 and id=$2',
      [ctx.companyId, i.termId],
    );
    if (term.status === 'approved') throw new CommandError('validation', 'The term is already approved');
    const ag = await one<{
      id: string;
      client_party_id: string;
      business_line_id: string;
      currency: string;
      number: string | null;
      owner_id: string;
    }>(
      ctx,
      'select id, client_party_id, business_line_id, currency, number, owner_id from agreements.agreement where company_id=$1 and id=$2',
      [ctx.companyId, term.agreement_id],
    );
    const lines = await rows<{
      id: string;
      product_id: string;
      unit: string;
      unit_price: string;
      billing_pattern: string;
      starts_on: string;
      ends_on: string | null;
    }>(
      ctx,
      'select id, product_id, unit, unit_price::text, billing_pattern, starts_on::text, ends_on::text from agreements.agreement_line where company_id=$1 and term_id=$2 and active',
      [ctx.companyId, i.termId],
    );
    if (!lines.length) throw new CommandError('validation', 'An agreement needs at least one line');
    for (const l of lines.filter((x) => x.billing_pattern === 'per_use')) {
      const clash = await rows(
        ctx,
        `select 1 from agreements.agreement_line l join agreements.term t on t.company_id=l.company_id and t.id=l.term_id
           join agreements.agreement a on a.company_id=t.company_id and a.id=t.agreement_id
          where l.company_id=$1 and a.client_party_id=$2 and a.business_line_id=$3 and l.product_id=$4 and l.billing_pattern='per_use' and l.active
            and t.status='approved' and t.id<>$5 and daterange(l.starts_on, l.ends_on,'[]') && daterange($6::date,$7::date,'[]')`,
        [
          ctx.companyId,
          ag.client_party_id,
          ag.business_line_id,
          l.product_id,
          i.termId,
          l.starts_on,
          l.ends_on,
        ],
      );
      if (clash.length)
        throw new CommandError(
          'validation',
          'Another agreement already prices this service for the same client and dates',
        );
    }
    const date = await today(ctx);
    const setting = await rows<{ notice_days: number; price_notice_days: number }>(
      ctx,
      'select notice_days, price_notice_days from agreements.renewal_setting where company_id=$1 and business_line_id=$2 and active and valid_from<=$3 and (valid_to is null or valid_to>=$3)',
      [ctx.companyId, ag.business_line_id, date],
    );
    if (!setting[0])
      throw new CommandError('validation', 'No renewal setting is configured for this business line');
    const noticeOn = term.ends_on
      ? (
          await one<{ d: string }>(ctx, 'select ($1::date - $2::int)::text as d', [
            term.ends_on,
            setting[0].notice_days,
          ])
        ).d
      : null;
    const priceNotice = term.ends_on
      ? (
          await one<{ d: string }>(ctx, 'select ($1::date - $2::int)::text as d', [
            term.ends_on,
            setting[0].price_notice_days,
          ])
        ).d
      : null;
    const number = ag.number ?? (await draw(ctx, SERIES.agreement));
    await rows(
      ctx,
      "update agreements.term set status='approved', notice_on=$3, price_notice_on=$4, signed_on=coalesce(signed_on,$5) where company_id=$1 and id=$2",
      [ctx.companyId, i.termId, noticeOn, priceNotice, date],
    );
    await rows(
      ctx,
      "update agreements.agreement set status='approved', number=$3 where company_id=$1 and id=$2",
      [ctx.companyId, ag.id, number],
    );
    if (term.sequence > 1)
      await rows(
        ctx,
        "update agreements.term set status='superseded' where company_id=$1 and agreement_id=$2 and sequence<$3 and status='approved'",
        [ctx.companyId, ag.id, term.sequence],
      );
    const priced = lines.filter((l) => l.billing_pattern === 'per_use');
    if (priced.length) {
      const ids = await setCustomerPrices(ctx, {
        clientPartyId: ag.client_party_id,
        currency: ag.currency,
        validFrom: term.starts_on,
        validTo: term.ends_on,
        sourceRef: number,
        lines: priced.map((l) => ({ productId: l.product_id, unit: l.unit, price: l.unit_price })),
      });
      for (const [k, l] of priced.entries())
        await rows(
          ctx,
          'update agreements.agreement_line set price_list_line_id=$3 where company_id=$1 and id=$2',
          [ctx.companyId, l.id, ids[k]],
        );
    }
    if (noticeOn)
      await rows(
        ctx,
        'insert into agreements.renewal_reminder (company_id, term_id, notice_on) values ($1,$2,$3) on conflict do nothing',
        [ctx.companyId, i.termId, noticeOn],
      );
    await ctx.emit('agreements.agreement.approved', { agreementId: ag.id, termId: i.termId });
    return { number, noticeOn, priceNoticeOn: priceNotice };
  },
});

/** Renewal is recorded by a person after the reminder, never automatic (decided, ADR-0008). */
export const recordRenewal = defineCommand({
  name: 'agreements.agreement.record_renewal',
  permission: 'agreements.agreement.edit',
  schema: z.object({
    termId: uuid,
    action: z.enum(['renewed', 'not_renewing', 'snoozed', 'reopened']),
    reason: z.string().optional(),
    until: iso.optional(),
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const t = await one<{
      agreement_id: string;
      sequence: number;
      starts_on: string;
      ends_on: string | null;
      term_version: number;
    }>(
      ctx,
      'select agreement_id, sequence, starts_on::text, ends_on::text, term_version from agreements.term where company_id=$1 and id=$2',
      [ctx.companyId, i.termId],
    );
    if (i.action === 'not_renewing' && !i.reason)
      throw new CommandError('validation', 'A reason is required when not renewing');
    if (i.action === 'snoozed' && (!i.until || (t.ends_on && i.until > t.ends_on)))
      throw new CommandError('validation', 'Snooze until a date not after the term ends');
    let newTermId: string | null = null;
    if (i.action === 'renewed' && t.ends_on) {
      const start = (await one<{ d: string }>(ctx, 'select ($1::date + 1)::text as d', [t.ends_on])).d;
      const months = (
        await one<{ m: number }>(
          ctx,
          'select ty.default_term_months as m from agreements.agreement a join agreements.agreement_type ty on ty.company_id=a.company_id and ty.id=a.agreement_type_id where a.company_id=$1 and a.id=$2',
          [ctx.companyId, t.agreement_id],
        )
      ).m;
      const end = (
        await one<{ d: string }>(ctx, 'select agreements.default_term_end($1::date,$2)::text as d', [
          start,
          months,
        ])
      ).d;
      newTermId = (
        await one<{ id: string }>(
          ctx,
          'insert into agreements.term (company_id, agreement_id, sequence, starts_on, ends_on, previous_term_id) values ($1,$2,$3,$4,$5,$6) returning id',
          [ctx.companyId, t.agreement_id, t.sequence + 1, start, end, i.termId],
        )
      ).id;
      await rows(
        ctx,
        `insert into agreements.agreement_line (company_id, term_id, product_id, description_en, description_ar, quantity, unit, unit_price, billing_pattern, starts_on, ends_on)
         select company_id, $3, product_id, description_en, description_ar, quantity, unit, unit_price, billing_pattern, $4::date, $5::date from agreements.agreement_line where company_id=$1 and term_id=$2 and active`,
        [ctx.companyId, i.termId, newTermId, start, end],
      );
    }
    await rows(
      ctx,
      'insert into agreements.renewal_action (company_id, term_id, action, reason, note, until, new_term_id) values ($1,$2,$3,$4,$5,$6,$7)',
      [ctx.companyId, i.termId, i.action, i.reason ?? null, i.note ?? null, i.until ?? null, newTermId],
    );
    const state = i.action === 'reopened' ? 'open' : i.action;
    await rows(
      ctx,
      'update agreements.term set renewal_state=$3, snoozed_until=$4 where company_id=$1 and id=$2',
      [ctx.companyId, i.termId, state, i.action === 'snoozed' ? i.until : null],
    );
    return { newTermId };
  },
});

// ===============================================================================================================
// Requests and jobs
export const createRequest = defineCommand({
  name: 'work.request.create',
  permission: 'work.request.create',
  schema: z.object({
    clientPartyId: uuid,
    endClientPartyId: uuid.optional(),
    businessLineId: uuid,
    currency: z.string().length(3),
    channel: z.enum(['portal', 'email', 'phone', 'message', 'meeting', 'other']),
    subject: z.string().min(1),
    lines: z
      .array(
        z.object({
          productId: uuid,
          quantity: z.string().default('1'),
          unitPrice: money.optional(),
          priceChangeReason: z.string().optional(),
          dueOn: iso.optional(),
          jobCount: z.number().int().min(1).default(1),
        }),
      )
      .min(1),
  }),
  async handler(ctx, i) {
    if (i.endClientPartyId) {
      const link = await rows(
        ctx,
        "select 1 from masterdata.party_relationship where company_id=$1 and from_party_id=$2 and to_party_id=$3 and kind='end_client_of' and active",
        [ctx.companyId, i.endClientPartyId, i.clientPartyId],
      );
      if (!link.length)
        throw new CommandError('validation', 'The end client must be an end client of the client');
    }
    const date = await today(ctx);
    const r = await one<{ id: string }>(
      ctx,
      'insert into work.request (company_id, client_party_id, end_client_party_id, business_line_id, currency, channel, subject) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [
        ctx.companyId,
        i.clientPartyId,
        i.endClientPartyId ?? null,
        i.businessLineId,
        i.currency,
        i.channel,
        i.subject,
      ],
    );
    let n = 0;
    for (const l of i.lines) {
      n += 1;
      const p = await one<{ sales_unit: string | null; base_unit: string }>(
        ctx,
        'select sales_unit, base_unit from masterdata.product where company_id=$1 and id=$2',
        [ctx.companyId, l.productId],
      );
      // Price source (§3.2): the client's agreement or price list first, then the standard list; a manual price needs a reason.
      const priced = (
        await rows<{ price_list_line_id: string; price: string; list_kind: string }>(
          ctx,
          'select price_list_line_id, price::text, list_kind from masterdata.price_for($1,$2,$3,$4::numeric,$5::date,$6,$7)',
          [
            ctx.companyId,
            l.productId,
            p.sales_unit ?? p.base_unit,
            l.quantity,
            date,
            i.clientPartyId,
            i.currency,
          ],
        )
      )[0];
      const agLine = priced
        ? (
            await rows<{ id: string }>(
              ctx,
              'select id from agreements.agreement_line where company_id=$1 and price_list_line_id=$2',
              [ctx.companyId, priced.price_list_line_id],
            )
          )[0]
        : undefined;
      const manual = l.unitPrice !== undefined && (!priced || l.unitPrice !== priced.price);
      if (manual && !l.priceChangeReason)
        throw new CommandError('validation', 'A price that differs from the proposal needs a reason');
      await rows(
        ctx,
        `insert into work.request_line (company_id, request_id, line_no, product_id, quantity, unit_price, price_source, agreement_line_id, price_list_line_id, price_change_reason, due_on, job_count)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
        [
          ctx.companyId,
          r.id,
          n,
          l.productId,
          l.quantity,
          l.unitPrice ?? priced?.price ?? null,
          manual
            ? 'manual'
            : priced
              ? agLine
                ? 'agreement'
                : priced.list_kind === 'standard'
                  ? 'standard'
                  : 'client_price'
              : null,
          agLine?.id ?? null,
          priced?.price_list_line_id ?? null,
          l.priceChangeReason ?? null,
          l.dueOn ?? null,
          l.jobCount,
        ],
      );
    }
    return { id: r.id };
  },
});

/** Submit (§5 rule 2): in agreement-only scope a client may request only services on an agreement in force, plus free services. */
export const submitRequest = defineCommand({
  name: 'work.request.submit',
  permission: 'work.request.edit',
  schema: z.object({ requestId: uuid }),
  async handler(ctx, i) {
    const req = await one<{ client_party_id: string; business_line_id: string; status: string }>(
      ctx,
      'select client_party_id, business_line_id, status from work.request where company_id=$1 and id=$2',
      [ctx.companyId, i.requestId],
    );
    if (req.status !== 'draft') throw new CommandError('validation', 'Only a draft request can be submitted');
    const m = await can(ctx, req.client_party_id);
    if (!m) throw new CommandError('validation', 'The client cannot be used for orders');
    const date = await today(ctx);
    const scope = (
      await rows<{ agreement_only: boolean }>(
        ctx,
        'select agreement_only from work.request_scope_setting where company_id=$1 and business_line_id=$2 and active and valid_from<=$3 and (valid_to is null or valid_to>=$3)',
        [ctx.companyId, req.business_line_id, date],
      )
    )[0];
    if (scope?.agreement_only) {
      const lines = await rows<{
        product_id: string;
        agreement_line_id: string | null;
        unit_price: string | null;
        price_source: string | null;
      }>(
        ctx,
        'select product_id, agreement_line_id, unit_price::text, price_source from work.request_line where company_id=$1 and request_id=$2 and active',
        [ctx.companyId, i.requestId],
      );
      for (const l of lines) {
        const free = l.unit_price !== null && Number(l.unit_price) === 0 && l.price_source === 'standard';
        const inForce = l.agreement_line_id
          ? (
              await rows(
                ctx,
                `select 1 from agreements.agreement_line al join agreements.term t on t.company_id=al.company_id and t.id=al.term_id where al.company_id=$1 and al.id=$2 and t.status='approved' and t.starts_on<=$3 and (t.ends_on is null or t.ends_on>=$3)`,
                [ctx.companyId, l.agreement_line_id, date],
              )
            ).length > 0
          : false;
        if (!inForce && !free)
          throw new CommandError(
            'validation',
            'This service is not on an agreement in force for the client; only agreement services and free services can be requested',
          );
      }
    }
    const number = await draw(ctx, SERIES.request);
    await rows(ctx, "update work.request set status='submitted', number=$3 where company_id=$1 and id=$2", [
      ctx.companyId,
      i.requestId,
      number,
    ]);
    return { number };
  },
});

async function can(ctx: CommandContext, partyId: string): Promise<boolean> {
  const r = await one<{ allowed: boolean }>(
    ctx,
    "select allowed from masterdata.can_use($1,$2,'customer','order')",
    [ctx.companyId, partyId],
  );
  return r.allowed;
}

/** Deciding a line converts it to jobs; the fee is split with the remainder on the last job (§3.3). The line then locks. */
export const decideRequestLine = defineCommand({
  name: 'work.request.decide_line',
  permission: 'work.request.edit',
  schema: z.object({
    lineId: uuid,
    decision: z.enum(['accepted', 'declined']),
    declineReason: z.string().optional(),
    ownerId: uuid.optional(),
    dueOn: iso.optional(),
  }),
  async handler(ctx, i) {
    const l = await one<{
      request_id: string;
      product_id: string;
      quantity: string;
      unit_price: string | null;
      job_count: number;
      decision: string;
      due_on: string | null;
      owner_id: string | null;
    }>(
      ctx,
      'select request_id, product_id, quantity::text, unit_price::text, job_count, decision, due_on::text, owner_id from work.request_line where company_id=$1 and id=$2',
      [ctx.companyId, i.lineId],
    );
    if (l.decision !== 'pending') throw new CommandError('validation', 'This line is already decided');
    if (i.decision === 'declined') {
      if (!i.declineReason) throw new CommandError('validation', 'A decline needs a reason');
      await rows(
        ctx,
        "update work.request_line set decision='declined', decline_reason=$3 where company_id=$1 and id=$2",
        [ctx.companyId, i.lineId, i.declineReason],
      );
      return { jobIds: [] as string[] };
    }
    if (l.unit_price === null)
      throw new CommandError('validation', 'The line price is still to be confirmed');
    const owner = i.ownerId ?? l.owner_id;
    const due = i.dueOn ?? l.due_on;
    if (!owner || !due)
      throw new CommandError('validation', 'An owner and a due date are needed to start the work');
    const req = await one<{
      client_party_id: string;
      end_client_party_id: string | null;
      business_line_id: string;
      currency: string;
      subject: string;
    }>(
      ctx,
      'select client_party_id, end_client_party_id, business_line_id, currency, subject from work.request where company_id=$1 and id=$2',
      [ctx.companyId, l.request_id],
    );
    const total = (
      await one<{ t: string }>(
        ctx,
        'select round($1::numeric * $2::numeric, c.decimals)::text as t from core.currency c where c.code=$3',
        [l.quantity, l.unit_price, req.currency],
      )
    ).t;
    const each = (
      await one<{ e: string }>(
        ctx,
        'select round($1::numeric / $2, c.decimals)::text as e from core.currency c where c.code=$3',
        [total, l.job_count, req.currency],
      )
    ).e;
    const jobIds: string[] = [];
    let allocated = '0';
    for (let k = 1; k <= l.job_count; k++) {
      const fee =
        k === l.job_count
          ? (
              await one<{ f: string }>(ctx, 'select ($1::numeric - $2::numeric)::text as f', [
                total,
                allocated,
              ])
            ).f
          : each;
      allocated = (
        await one<{ a: string }>(ctx, 'select ($1::numeric + $2::numeric)::text as a', [allocated, fee])
      ).a;
      const number = await draw(ctx, SERIES.job);
      const j = await one<{ id: string }>(
        ctx,
        `insert into work.job (company_id, number, request_line_id, client_party_id, end_client_party_id, business_line_id, currency, product_id, subject, owner_id, due_on, fee)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) returning id`,
        [
          ctx.companyId,
          number,
          i.lineId,
          req.client_party_id,
          req.end_client_party_id,
          req.business_line_id,
          req.currency,
          l.product_id,
          req.subject,
          owner,
          due,
          fee,
        ],
      );
      jobIds.push(j.id);
    }
    await rows(
      ctx,
      "update work.request_line set decision='accepted', owner_id=$3, due_on=$4 where company_id=$1 and id=$2",
      [ctx.companyId, i.lineId, owner, due],
    );
    await rows(
      ctx,
      "update work.request set status='in_progress' where company_id=$1 and id=$2 and status='submitted'",
      [ctx.companyId, l.request_id],
    );
    return { jobIds };
  },
});

export const addJobDependency = defineCommand({
  name: 'work.job.add_dependency',
  permission: 'work.job.edit',
  schema: z.object({ jobId: uuid, dependsOnJobId: uuid }),
  async handler(ctx, i) {
    await rows(
      ctx,
      'insert into work.job_dependency (company_id, job_id, depends_on_job_id) values ($1,$2,$3)',
      [ctx.companyId, i.jobId, i.dependsOnJobId],
    );
    return { ok: true };
  },
});

export const updateJobStatus = defineCommand({
  name: 'work.job.update_status',
  permission: 'work.job.edit',
  schema: z.object({
    jobId: uuid,
    status: z.enum(['in_progress', 'waiting', 'completed', 'cancelled']),
    waitingOn: z.enum(['client', 'third_party', 'other_job', 'internal']).optional(),
    reason: z.string().optional(),
    outcomeId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const j = await one<{ status: string }>(
      ctx,
      'select status from work.job where company_id=$1 and id=$2',
      [ctx.companyId, i.jobId],
    );
    if (['completed', 'cancelled'].includes(j.status))
      throw new CommandError('validation', 'A finished job cannot change status');
    if (['in_progress', 'completed'].includes(i.status)) {
      // Start is blocked while a prerequisite job is open (§5 rule 4).
      const open = await rows(
        ctx,
        `select 1 from work.job_dependency d join work.job p on p.company_id=d.company_id and p.id=d.depends_on_job_id
        where d.company_id=$1 and d.job_id=$2 and d.active and p.status not in ('completed','cancelled')`,
        [ctx.companyId, i.jobId],
      );
      if (open.length) throw new CommandError('validation', 'A prerequisite job is still open');
    }
    const date = await today(ctx);
    await rows(
      ctx,
      "update work.job set status=$3, waiting_on=$4, cancelled_reason=$5, outcome_id=$6, completed_on=case when $3='completed' then $7::date end where company_id=$1 and id=$2",
      [
        ctx.companyId,
        i.jobId,
        i.status,
        i.status === 'waiting' ? (i.waitingOn ?? null) : null,
        i.status === 'cancelled' ? (i.reason ?? null) : null,
        i.outcomeId ?? null,
        date,
      ],
    );
    return { ok: true };
  },
});

export const startTimer = defineCommand({
  name: 'work.time_entry.start',
  permission: 'work.time_entry.create',
  schema: z.object({ jobId: uuid }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into work.time_entry (company_id, job_id, user_id, on_date, started_at) values ($1,$2,$3,core.business_date(),now()) returning id',
      [ctx.companyId, i.jobId, ctx.actor.userId],
    );
    return { id: r.id };
  },
});
export const stopTimer = defineCommand({
  name: 'work.time_entry.stop',
  permission: 'work.time_entry.edit',
  schema: z.object({ entryId: uuid }),
  async handler(ctx, i) {
    const r = await one<{ minutes: number }>(
      ctx,
      'update work.time_entry set stopped_at=now(), minutes=greatest(1, ceil(extract(epoch from now()-started_at)/60)::int) where company_id=$1 and id=$2 and stopped_at is null returning minutes',
      [ctx.companyId, i.entryId],
    );
    return { minutes: r.minutes };
  },
});

export const recordBilling = defineCommand({
  name: 'work.billing.record',
  permission: 'work.billing.create',
  schema: z.object({
    jobId: uuid,
    invoiceRef: z.string().min(1),
    invoicedOn: iso,
    amount: money,
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const j = await one<{ currency: string }>(
      ctx,
      'select currency from work.job where company_id=$1 and id=$2',
      [ctx.companyId, i.jobId],
    );
    const r = await one<{ id: string }>(
      ctx,
      'insert into work.job_billing (company_id, job_id, invoice_ref, invoiced_on, amount, currency, note) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [ctx.companyId, i.jobId, i.invoiceRef, i.invoicedOn, i.amount, j.currency, i.note ?? null],
    );
    return { id: r.id };
  },
});

/** A receipt: recorded, then announced; commission accrues from it in the same transaction, once per receipt (idempotent). */
export const recordReceipt = defineCommand({
  name: 'work.billing.record_receipt',
  permission: 'work.billing.create',
  schema: z.object({ billingId: uuid, receivedOn: iso, amount: money, reference: z.string().optional() }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into work.job_receipt (company_id, job_billing_id, received_on, amount, reference) values ($1,$2,$3,$4,$5) returning id',
      [ctx.companyId, i.billingId, i.receivedOn, i.amount, i.reference ?? null],
    );
    await ctx.emit('work.job_receipt.recorded', { receiptId: r.id });
    const line = await accrueCommission(ctx, r.id);
    return { id: r.id, commissionLineId: line };
  },
});

export const reverseReceipt = defineCommand({
  name: 'work.billing.reverse_receipt',
  permission: 'work.billing.edit',
  schema: z.object({ receiptId: uuid, reason: z.string().min(1), receivedOn: iso }),
  async handler(ctx, i) {
    const o = await one<{ job_billing_id: string; amount: string }>(
      ctx,
      'select job_billing_id, amount::text from work.job_receipt where company_id=$1 and id=$2 and reversal_of_id is null',
      [ctx.companyId, i.receiptId],
    );
    const already = await rows(
      ctx,
      'select 1 from work.job_receipt where company_id=$1 and reversal_of_id=$2',
      [ctx.companyId, i.receiptId],
    );
    if (already.length) throw new CommandError('validation', 'This receipt is already reversed');
    const r = await one<{ id: string }>(
      ctx,
      'insert into work.job_receipt (company_id, job_billing_id, received_on, amount, reversal_of_id, reversal_reason) values ($1,$2,$3,-$4::numeric,$5,$6) returning id',
      [ctx.companyId, o.job_billing_id, i.receivedOn, o.amount, i.receiptId, i.reason],
    );
    await ctx.emit('work.job_receipt.reversed', { receiptId: r.id });
    await clawBack(ctx, i.receiptId, r.id, i.receivedOn);
    return { id: r.id };
  },
});

// ===============================================================================================================
// Commission (referral plan, commission.md §5)
async function planSetting(ctx: CommandContext, on: string) {
  return (
    await rows<{ plan_id: string; deduction_pct: string; allowed_rates: string[] }>(
      ctx,
      `select s.plan_id, s.deduction_pct::text, s.allowed_rates::text[] as allowed_rates from commission.plan_setting s join commission.plan p on p.company_id=s.company_id and p.id=s.plan_id
      where s.company_id=$1 and p.key='referral' and s.active and s.valid_from<=$2::date and (s.valid_to is null or s.valid_to>=$2::date)`,
      [ctx.companyId, on],
    )
  )[0];
}

/** Idempotent accrual: the referral and the rates are read on the receipt date; the base is the service amount before VAT. */
export async function accrueCommission(ctx: CommandContext, receiptId: string): Promise<string | null> {
  const rc = await one<{
    amount: string;
    received_on: string;
    job_id: string;
    client_party_id: string;
    business_line_id: string;
    currency: string;
  }>(
    ctx,
    `select r.amount::text, r.received_on::text, j.id as job_id, j.client_party_id, j.business_line_id, j.currency
       from work.job_receipt r join work.job_billing b on b.company_id=r.company_id and b.id=r.job_billing_id
       join work.job j on j.company_id=b.company_id and j.id=b.job_id where r.company_id=$1 and r.id=$2`,
    [ctx.companyId, receiptId],
  );
  const ref = (
    await rows<{ id: string; salesperson_party_id: string }>(
      ctx,
      'select id, salesperson_party_id from commission.referral where company_id=$1 and client_party_id=$2 and active and valid_from<=$3::date and (valid_to is null or valid_to>=$3::date)',
      [ctx.companyId, rc.client_party_id, rc.received_on],
    )
  )[0];
  if (!ref) return null;
  const s = await planSetting(ctx, rc.received_on);
  if (!s) return null;
  const rate = (
    await rows<{ rate_pct: string }>(
      ctx,
      'select rate_pct::text from commission.salesperson_rate where company_id=$1 and salesperson_party_id=$2 and plan_id=$3 and active and valid_from<=$4::date and (valid_to is null or valid_to>=$4::date)',
      [ctx.companyId, ref.salesperson_party_id, s.plan_id, rc.received_on],
    )
  )[0];
  if (!rate) return null;
  const line = await rows<{ id: string }>(
    ctx,
    `insert into commission.line (company_id, salesperson_party_id, client_party_id, referral_id, source_kind, source_id, job_id, business_line_id, base_amount, deduction_pct, rate_pct, commission, currency, earned_on)
     values ($1,$2,$3,$4,'job_receipt',$5,$6,$7,$8::numeric,$9::numeric,$10::numeric,commission.compute($8::numeric,$9::numeric,$10::numeric,$11),$11,$12)
     on conflict (company_id, source_kind, source_id) do nothing returning id`,
    [
      ctx.companyId,
      ref.salesperson_party_id,
      rc.client_party_id,
      ref.id,
      receiptId,
      rc.job_id,
      rc.business_line_id,
      rc.amount,
      s.deduction_pct,
      rate.rate_pct,
      rc.currency,
      rc.received_on,
    ],
  );
  return line[0]?.id ?? null;
}

async function clawBack(
  ctx: CommandContext,
  originalReceiptId: string,
  reversalReceiptId: string,
  on: string,
) {
  const o = (
    await rows<Record<string, string>>(
      ctx,
      "select * from commission.line where company_id=$1 and source_kind='job_receipt' and source_id=$2",
      [ctx.companyId, originalReceiptId],
    )
  )[0];
  if (!o) return null;
  await rows(
    ctx,
    `insert into commission.line (company_id, salesperson_party_id, client_party_id, referral_id, source_kind, source_id, job_id, business_line_id, base_amount, deduction_pct, rate_pct, commission, currency, earned_on, reverses_line_id)
     values ($1,$2,$3,$4,'reversal',$5,$6,$7,-($8::numeric),$9,$10,-($11::numeric),$12,$13,$14) on conflict (company_id, source_kind, source_id) do nothing`,
    [
      ctx.companyId,
      o.salesperson_party_id,
      o.client_party_id,
      o.referral_id,
      reversalReceiptId,
      o.job_id,
      o.business_line_id,
      o.base_amount,
      o.deduction_pct,
      o.rate_pct,
      o.commission,
      o.currency,
      on,
      o.id,
    ],
  );
  if (o.status === 'earned')
    await rows(ctx, "update commission.line set status='reversed' where company_id=$1 and id=$2", [
      ctx.companyId,
      o.id,
    ]);
  return o.id;
}

export const setSalespersonRate = defineCommand({
  name: 'commission.plan.set_rate',
  permission: 'commission.plan.edit',
  schema: z.object({
    salespersonPartyId: uuid,
    ratePct: z.string(),
    validFrom: iso,
    reason: z.string().optional(),
  }),
  async handler(ctx, i) {
    const s = await planSetting(ctx, i.validFrom);
    if (!s) throw new CommandError('validation', 'No commission plan setting is valid on that date');
    if (!s.allowed_rates.some((r) => Number(r) === Number(i.ratePct)))
      throw new CommandError(
        'validation',
        `The rate must be one of ${s.allowed_rates.map(Number).join(', ')}`,
      );
    await rows(
      ctx,
      'update commission.salesperson_rate set valid_to=$4::date - 1 where company_id=$1 and salesperson_party_id=$2 and plan_id=$3 and active and valid_to is null',
      [ctx.companyId, i.salespersonPartyId, s.plan_id, i.validFrom],
    );
    const r = await one<{ id: string }>(
      ctx,
      'insert into commission.salesperson_rate (company_id, salesperson_party_id, plan_id, rate_pct, valid_from, reason, approved_by) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [
        ctx.companyId,
        i.salespersonPartyId,
        s.plan_id,
        i.ratePct,
        i.validFrom,
        i.reason ?? null,
        ctx.actor.userId,
      ],
    );
    return { id: r.id };
  },
});

export const setReferral = defineCommand({
  name: 'commission.plan.set_referral',
  permission: 'commission.plan.edit',
  schema: z.object({
    clientPartyId: uuid,
    salespersonPartyId: uuid,
    validFrom: iso,
    note: z.string().optional(),
  }),
  async handler(ctx, i) {
    const s = await planSetting(ctx, i.validFrom);
    if (!s) throw new CommandError('validation', 'No commission plan setting is valid on that date');
    await rows(
      ctx,
      'update commission.referral set valid_to=$3::date - 1 where company_id=$1 and client_party_id=$2 and active and valid_to is null and valid_from < $3::date',
      [ctx.companyId, i.clientPartyId, i.validFrom],
    );
    const r = await one<{ id: string }>(
      ctx,
      'insert into commission.referral (company_id, client_party_id, salesperson_party_id, plan_id, valid_from, note) values ($1,$2,$3,$4,$5,$6) returning id',
      [ctx.companyId, i.clientPartyId, i.salespersonPartyId, s.plan_id, i.validFrom, i.note ?? null],
    );
    return { id: r.id };
  },
});

/** One statement per salesperson and currency; a negative total is carried forward, never paid out (§5 rule 7). */
export const buildStatement = defineCommand({
  name: 'commission.statement.build',
  permission: 'commission.statement.create',
  schema: z.object({
    salespersonPartyId: uuid,
    currency: z.string().length(3),
    periodFrom: iso,
    periodTo: iso,
  }),
  async handler(ctx, i) {
    const prev = (
      await rows<{ carried_forward: string }>(
        ctx,
        "select carried_forward::text from commission.statement where company_id=$1 and salesperson_party_id=$2 and currency=$3 and status<>'cancelled' and period_to<$4::date order by period_to desc limit 1",
        [ctx.companyId, i.salespersonPartyId, i.currency, i.periodFrom],
      )
    )[0];
    const sum = (
      await one<{ t: string }>(
        ctx,
        "select coalesce(sum(commission),0)::text as t from commission.line where company_id=$1 and salesperson_party_id=$2 and currency=$3 and status in ('earned','reversed') and statement_id is null and earned_on between $4::date and $5::date",
        [ctx.companyId, i.salespersonPartyId, i.currency, i.periodFrom, i.periodTo],
      )
    ).t;
    const gross = (
      await one<{ t: string }>(ctx, 'select ($1::numeric + $2::numeric)::text as t', [
        sum,
        prev?.carried_forward ?? '0',
      ])
    ).t;
    const carried = Number(gross) < 0 ? gross : '0';
    const total = Number(gross) < 0 ? '0' : gross;
    const st = await one<{ id: string }>(
      ctx,
      'insert into commission.statement (company_id, salesperson_party_id, currency, period_from, period_to, total, carried_forward) values ($1,$2,$3,$4,$5,$6,$7) returning id',
      [ctx.companyId, i.salespersonPartyId, i.currency, i.periodFrom, i.periodTo, total, carried],
    );
    await rows(
      ctx,
      "update commission.line set status='in_statement', statement_id=$6 where company_id=$1 and salesperson_party_id=$2 and currency=$3 and status in ('earned','reversed') and statement_id is null and earned_on between $4::date and $5::date",
      [ctx.companyId, i.salespersonPartyId, i.currency, i.periodFrom, i.periodTo, st.id],
    );
    return { id: st.id, total, carriedForward: carried };
  },
});

export const approveStatement = defineCommand({
  name: 'commission.statement.approve',
  permission: 'commission.statement.approve',
  schema: z.object({ statementId: uuid }),
  async handler(ctx, i) {
    const s = await one<{ status: string; created_by: string }>(
      ctx,
      'select status, created_by from commission.statement where company_id=$1 and id=$2',
      [ctx.companyId, i.statementId],
    );
    if (s.status !== 'draft') throw new CommandError('validation', 'Only a draft statement can be approved');
    if (s.created_by === ctx.actor.userId)
      throw new CommandError('forbidden', 'You cannot approve a statement you built');
    const number = await draw(ctx, SERIES.statement);
    await rows(
      ctx,
      "update commission.statement set status='approved', number=$3 where company_id=$1 and id=$2",
      [ctx.companyId, i.statementId, number],
    );
    return { number };
  },
});

export const payStatement = defineCommand({
  name: 'commission.statement.pay',
  permission: 'commission.statement.edit',
  schema: z.object({ statementId: uuid, paidOn: iso, paymentRef: z.string().min(1) }),
  async handler(ctx, i) {
    const s = await one<{ status: string }>(
      ctx,
      'select status from commission.statement where company_id=$1 and id=$2',
      [ctx.companyId, i.statementId],
    );
    if (s.status !== 'approved')
      throw new CommandError('validation', 'Only an approved statement can be paid');
    await rows(
      ctx,
      "update commission.statement set status='paid', paid_on=$3, payment_ref=$4 where company_id=$1 and id=$2",
      [ctx.companyId, i.statementId, i.paidOn, i.paymentRef],
    );
    await rows(
      ctx,
      "update commission.line set status='paid' where company_id=$1 and statement_id=$2 and status='in_statement'",
      [ctx.companyId, i.statementId],
    );
    return { ok: true };
  },
});

// ===============================================================================================================
// Conformity Advisory (edition): writes only its own tables; core records through their commands.
export const createClientProduct = defineCommand({
  name: 'conformity.record.create_product',
  permission: 'conformity.record.create',
  schema: z.object({
    nameEn: z.string().optional(),
    nameAr: z.string().optional(),
    tariffCode: z
      .string()
      .regex(/^[0-9]{12}$/)
      .optional(),
  }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(
      ctx,
      'insert into conformity.client_product (company_id, name_en, name_ar, tariff_code) values ($1,$2,$3,$4) returning id',
      [ctx.companyId, i.nameEn ?? null, i.nameAr ?? null, i.tariffCode ?? null],
    );
    return { id: r.id };
  },
});

/** A filled code changes only with a reason, and the history keeps the old one (§5 rule 2). */
export const changeProductCode = defineCommand({
  name: 'conformity.record.change_code',
  permission: 'conformity.record.edit',
  schema: z.object({ productId: uuid, newCode: z.string().regex(/^[0-9]{12}$/), reason: z.string().min(1) }),
  async handler(ctx, i) {
    const p = await one<{ tariff_code: string | null }>(
      ctx,
      'select tariff_code from conformity.client_product where company_id=$1 and id=$2',
      [ctx.companyId, i.productId],
    );
    await rows(ctx, "select set_config('app.code_change','on',true)");
    await rows(ctx, 'update conformity.client_product set tariff_code=$3 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.productId,
      i.newCode,
    ]);
    await rows(ctx, "select set_config('app.code_change','',true)");
    await rows(
      ctx,
      'insert into conformity.code_history (company_id, client_product_id, old_code, new_code, reason) values ($1,$2,$3,$4,$5)',
      [ctx.companyId, i.productId, p.tariff_code, i.newCode, i.reason],
    );
    return { ok: true };
  },
});

export const recordCertificate = defineCommand({
  name: 'conformity.certificate.create',
  permission: 'conformity.certificate.create',
  schema: z.object({
    number: z.string().min(1),
    certificateTypeKey: z.string(),
    clientPartyId: uuid,
    endClientPartyId: uuid.optional(),
    jobId: uuid.optional(),
    issuedOn: iso,
    validityMonths: z.number().int().positive().optional(),
    saveAnyway: z.boolean().default(false),
  }),
  async handler(ctx, i) {
    const t = await one<{ id: string; default_validity_months: number | null }>(
      ctx,
      'select id, default_validity_months from conformity.certificate_type where company_id=$1 and key=$2',
      [ctx.companyId, i.certificateTypeKey],
    );
    const months = i.validityMonths ?? t.default_validity_months;
    const dup = await rows(
      ctx,
      "select 1 from conformity.certificate where company_id=$1 and client_party_id=$2 and certificate_type_id=$3 and normalised_number=upper(regexp_replace($4,'[\\s-]+','','g'))",
      [ctx.companyId, i.clientPartyId, t.id, i.number],
    );
    if (dup.length && !i.saveAnyway)
      throw new CommandError(
        'validation',
        'A certificate with this number already exists for the client; save anyway to record the exception',
      );
    // Validity adds calendar months to the issue date (§5 rule 8); the expiry is the day before the anniversary.
    const r = await one<{ id: string }>(
      ctx,
      `insert into conformity.certificate (company_id, number, certificate_type_id, client_party_id, end_client_party_id, job_id, issued_on, validity_months, expires_on, save_anyway)
       values ($1,$2,$3,$4,$5,$6,$7::date,$8,case when $8::int is null then null else ($7::date + make_interval(months => $8::int) - interval '1 day')::date end,$9) returning id`,
      [
        ctx.companyId,
        i.number,
        t.id,
        i.clientPartyId,
        i.endClientPartyId ?? null,
        i.jobId ?? null,
        i.issuedOn,
        months,
        dup.length > 0,
      ],
    );
    return { id: r.id };
  },
});

export const decideEvidence = defineCommand({
  name: 'conformity.record.decide_evidence',
  permission: 'conformity.record.edit',
  schema: z.object({
    evidenceId: uuid,
    decision: z.enum(['covers', 'does_not_cover', 'needs_more_info', 'not_in_data']),
    reason: z.string().min(1),
  }),
  async handler(ctx, i) {
    await rows(ctx, 'update conformity.evidence set decision=$3, reason=$4 where company_id=$1 and id=$2', [
      ctx.companyId,
      i.evidenceId,
      i.decision,
      i.reason,
    ]);
    return { ok: true };
  },
});

// ===============================================================================================================
// Provisioning (server-side script): the delivered configuration of a company, each row dated and sourced.
export async function provisionOperations(admin: pg.Pool, companyId: string): Promise<void> {
  const q = <T extends pg.QueryResultRow = pg.QueryResultRow>(sql: string, p: unknown[] = []) =>
    admin.query<T>(sql, p);
  for (const bl of [
    ['CONF', 'Conformity Advisory', 'الاستشارات المطابقة'],
    ['TECH', 'Technology', 'التقنية'],
  ])
    await q(
      `insert into org.business_line (company_id, code, name_en, name_ar, source) values ($1,$2,$3,$4,'seed') on conflict (company_id, code) do nothing`,
      [companyId, ...bl],
    );
  const lines = (await q<{ id: string }>('select id from org.business_line where company_id=$1', [companyId]))
    .rows;
  const stages = [
    ['new', 'New', 'جديدة', 'open', 10, 10],
    ['qualified', 'Qualified', 'مؤهلة', 'open', 20, 25],
    ['proposal_sent', 'Proposal sent', 'تم إرسال العرض', 'open', 30, 50],
    ['negotiation', 'Negotiation', 'تفاوض', 'open', 40, 75],
    ['on_hold', 'On hold', 'معلقة', 'on_hold', 50, 0],
    ['won', 'Won', 'مكسوبة', 'won', 90, 100],
    ['lost', 'Lost', 'خسرت', 'lost', 95, 0],
  ] as const;
  for (const l of lines) {
    for (const s of stages)
      await q(
        `insert into crm.stage (company_id, business_line_id, key, name_en, name_ar, outcome, order_no, default_probability, source) values ($1,$2,$3,$4,$5,$6,$7,$8,'seed') on conflict (company_id, business_line_id, key) do nothing`,
        [companyId, l.id, ...s],
      );
    await q(
      `insert into agreements.renewal_setting (company_id, business_line_id, notice_days, price_notice_days, valid_from, source_ref, source)
             select $1,$2,45,30,date '2026-01-01','ADR-0008: 45-day notice, 30-day price notice','seed' where not exists (select 1 from agreements.renewal_setting where company_id=$1 and business_line_id=$2)`,
      [companyId, l.id],
    );
    await q(
      `insert into work.request_scope_setting (company_id, business_line_id, agreement_only, valid_from, source_ref, source)
             select $1,$2,false,date '2026-01-01','Delivered default; the owner switches agreement-only on per business line','seed' where not exists (select 1 from work.request_scope_setting where company_id=$1 and business_line_id=$2)`,
      [companyId, l.id],
    );
    await q(
      `insert into work.alert_setting (company_id, business_line_id, overdue_reminder_days, overdue_escalation_days, valid_from, source_ref, source)
             select $1,$2,3,7,date '2026-01-01','Delivered default','seed' where not exists (select 1 from work.alert_setting where company_id=$1 and business_line_id=$2)`,
      [companyId, l.id],
    );
  }
  for (const r of [
    ['price', 'Price', 'السعر', false],
    ['timing', 'Timing', 'التوقيت', false],
    ['competitor', 'Competitor', 'منافس', false],
    ['no_response', 'No response', 'لا استجابة', false],
    ['not_a_fit', 'Not a fit', 'غير مناسب', false],
    ['other', 'Other', 'أخرى', true],
  ] as const)
    await q(
      `insert into crm.lost_reason (company_id, key, name_en, name_ar, note_required, source) values ($1,$2,$3,$4,$5,'seed') on conflict (company_id, key) do nothing`,
      [companyId, ...r],
    );
  await q(
    `insert into agreements.agreement_type (company_id, key, name_en, name_ar, default_term_months, source) values ($1,'service','Service agreement','اتفاقية خدمة',12,'seed') on conflict (company_id, key) do nothing`,
    [companyId],
  );
  await q(
    `insert into commission.plan (company_id, key, name_en, name_ar, source) values ($1,'referral','Referral commission','عمولة الإحالة','seed') on conflict (company_id, key) do nothing`,
    [companyId],
  );
  await q(
    `insert into commission.plan_setting (company_id, plan_id, deduction_pct, allowed_rates, statement_frequency, continue_after_role_end, valid_from, source_ref, source)
           select $1,p.id,20,'{5,10}','monthly',false,date '2026-11-06','owner decision','seed' from commission.plan p where p.company_id=$1 and p.key='referral'
           and not exists (select 1 from commission.plan_setting s where s.company_id=$1 and s.plan_id=p.id)`,
    [companyId],
  );
  for (const d of [
    ['crm.deal', 'Deal', 'صفقة', 'D', '{prefix}-{yyyy}-{seq:5}', 'yearly'],
    ['crm.lead', 'Lead', 'عميل محتمل', 'L', '{prefix}-{yyyy}-{seq:5}', 'yearly'],
    ['crm.quotation', 'Quotation', 'عرض سعر', 'Q', '{prefix}-{yyyy}-{seq:5}', 'yearly'],
    ['agreements.agreement', 'Agreement', 'اتفاقية', 'AG', '{prefix}-{yyyy}-{seq:4}', 'yearly'],
    ['work.request', 'Request', 'طلب', 'RQ', '{prefix}-{yyyy}-{seq:5}', 'yearly'],
    ['work.job', 'Job', 'مهمة', 'J', '{prefix}-{yyyy}-{seq:5}', 'yearly'],
    ['commission.statement', 'Commission statement', 'كشف عمولات', 'CS', '{prefix}-{yyyy}-{seq:4}', 'yearly'],
  ] as const) {
    if ((await q('select 1 from numbering.series where company_id=$1 and key=$2', [companyId, d[0]])).rows[0])
      continue;
    const s = await q<{ id: string }>(
      `insert into numbering.series (company_id, key, document_type, name_en, name_ar, kind, assign_at, scope, is_fallback, source) values ($1,$2,$2,$3,$4,'standard','create','company',true,'seed') returning id`,
      [companyId, d[0], d[1], d[2]],
    );
    await q(
      `insert into numbering.series_version (company_id, series_id, valid_from, pattern, prefix, reset, source) values ($1,$2,'2026-01-01',$3,$4,$5,'seed')`,
      [companyId, s.rows[0]!.id, d[4], d[3], d[5]],
    );
  }
}

// ===============================================================================================================
// Import from the old system (Phase 04 gate). One command per kind of history record, idempotent through
// `source` + `external_id`: running an import again finds what it created and changes nothing.

/** An agreement with its first term and price lines as they stood in the old system. Approval stays a separate step. */
export const importAgreement = defineCommand({
  name: 'agreements.agreement.import',
  permission: 'agreements.agreement.create',
  schema: z.object({
    source: z.string().min(1),
    externalId: z.string().min(1),
    agreementTypeKey: z.string().default('service'),
    clientPartyId: uuid,
    businessLineId: uuid,
    currency: z.string().length(3),
    ownerId: uuid,
    reference: z.string().min(1),
    startsOn: iso,
    endsOn: iso.optional(),
    signedOn: iso.optional(),
    custom: z.record(z.string(), z.unknown()).default({}),
    lines: z
      .array(
        z.object({
          externalId: z.string().min(1),
          productId: uuid,
          unitPrice: money,
          billingPattern: z.enum(['once', 'monthly', 'quarterly', 'half_yearly', 'yearly', 'per_use']),
        }),
      )
      .default([]),
  }),
  async handler(ctx, i) {
    const again = await rows<{ id: string }>(
      ctx,
      'select id from agreements.agreement where company_id=$1 and source=$2 and external_id=$3',
      [ctx.companyId, i.source, i.externalId],
    );
    if (again[0]) {
      const t = await one<{ id: string; status: string }>(
        ctx,
        'select id, status from agreements.term where company_id=$1 and agreement_id=$2 and sequence=1',
        [ctx.companyId, again[0].id],
      );
      return { id: again[0].id, termId: t.id, termStatus: t.status, existing: true };
    }
    const type = await one<{ id: string }>(
      ctx,
      'select id from agreements.agreement_type where company_id=$1 and key=$2 and active',
      [ctx.companyId, i.agreementTypeKey],
    );
    const a = await one<{ id: string }>(
      ctx,
      `insert into agreements.agreement (company_id, agreement_type_id, client_party_id, business_line_id, currency, owner_id, reference, source, external_id, custom)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10) returning id`,
      [
        ctx.companyId,
        type.id,
        i.clientPartyId,
        i.businessLineId,
        i.currency,
        i.ownerId,
        i.reference,
        i.source,
        i.externalId,
        JSON.stringify(i.custom),
      ],
    );
    const term = await one<{ id: string }>(
      ctx,
      'insert into agreements.term (company_id, agreement_id, sequence, starts_on, ends_on, signed_on, source, external_id) values ($1,$2,1,$3,$4,$5,$6,$7) returning id',
      [ctx.companyId, a.id, i.startsOn, i.endsOn ?? null, i.signedOn ?? null, i.source, i.externalId],
    );
    for (const l of i.lines) {
      const p = await one<{ sales_unit: string | null; base_unit: string }>(
        ctx,
        'select sales_unit, base_unit from masterdata.product where company_id=$1 and id=$2',
        [ctx.companyId, l.productId],
      );
      await rows(
        ctx,
        `insert into agreements.agreement_line (company_id, term_id, product_id, quantity, unit, unit_price, billing_pattern, starts_on, ends_on, source, external_id)
         values ($1,$2,$3,1,$4,$5,$6,$7,$8,$9,$10)`,
        [
          ctx.companyId,
          term.id,
          l.productId,
          p.sales_unit ?? p.base_unit,
          l.unitPrice,
          l.billingPattern,
          i.startsOn,
          i.endsOn ?? null,
          i.source,
          l.externalId,
        ],
      );
    }
    return { id: a.id, termId: term.id, termStatus: 'draft', existing: false };
  },
});

/**
 * One job as it stood in the old system, with its request (a request the old system never had is wrapped around the
 * job, marked as such), and its invoice when it had been invoiced. Numbers come from the normal series.
 */
export const importWork = defineCommand({
  name: 'work.job.import',
  permission: 'work.request.create',
  schema: z.object({
    source: z.string().min(1),
    jobExternalId: z.string().min(1),
    requestExternalId: z.string().optional(),
    clientPartyId: uuid,
    businessLineId: uuid,
    currency: z.string().length(3),
    productId: uuid,
    subject: z.string().min(1),
    ownerId: uuid,
    openedOn: iso,
    dueOn: iso,
    fee: money,
    status: z.enum(['in_progress', 'waiting', 'completed', 'cancelled']),
    waitingOn: z.enum(['client', 'third_party', 'other_job', 'internal']).optional(),
    completedOn: iso.optional(),
    cancelledReason: z.string().optional(),
    requestCustom: z.record(z.string(), z.unknown()).default({}),
    jobCustom: z.record(z.string(), z.unknown()).default({}),
    invoice: z.object({ ref: z.string().min(1), on: iso, amount: money }).optional(),
  }),
  async handler(ctx, i) {
    const again = await rows<{ id: string; request_line_id: string }>(
      ctx,
      'select id, request_line_id from work.job where company_id=$1 and source=$2 and external_id=$3',
      [ctx.companyId, i.source, i.jobExternalId],
    );
    if (again[0]) return { jobId: again[0].id, existing: true };
    const wrapped = !i.requestExternalId;
    const reqExt = i.requestExternalId ?? `job:${i.jobExternalId}`;
    const reqStatus =
      i.status === 'completed' ? 'completed' : i.status === 'cancelled' ? 'cancelled' : 'in_progress';
    const requestNumber = await draw(ctx, SERIES.request);
    const req = await one<{ id: string }>(
      ctx,
      `insert into work.request (company_id, number, client_party_id, business_line_id, currency, channel, subject, status, cancelled_reason, source, external_id, custom)
       values ($1,$2,$3,$4,$5,'other',$6,$7,$8,$9,$10,$11) returning id`,
      [
        ctx.companyId,
        requestNumber,
        i.clientPartyId,
        i.businessLineId,
        i.currency,
        i.subject,
        reqStatus,
        reqStatus === 'cancelled' ? (i.cancelledReason ?? 'Cancelled in the old system') : null,
        i.source,
        reqExt,
        JSON.stringify({ ...i.requestCustom, importWrapper: wrapped }),
      ],
    );
    const line = await one<{ id: string }>(
      ctx,
      `insert into work.request_line (company_id, request_id, line_no, product_id, quantity, unit_price, price_source, price_change_reason, decision, owner_id, due_on, source, external_id)
       values ($1,$2,1,$3,1,$4,'manual','Imported from the old system','accepted',$5,$6,$7,$8) returning id`,
      [ctx.companyId, req.id, i.productId, i.fee, i.ownerId, i.dueOn, i.source, reqExt],
    );
    const number = await draw(ctx, SERIES.job);
    const job = await one<{ id: string }>(
      ctx,
      `insert into work.job (company_id, number, request_line_id, client_party_id, business_line_id, currency, product_id, subject, owner_id, status, waiting_on, due_on, fee, completed_on, cancelled_reason, source, external_id, custom)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18) returning id`,
      [
        ctx.companyId,
        number,
        line.id,
        i.clientPartyId,
        i.businessLineId,
        i.currency,
        i.productId,
        i.subject,
        i.ownerId,
        i.status,
        i.status === 'waiting' ? (i.waitingOn ?? 'client') : null,
        i.dueOn,
        i.fee,
        i.status === 'completed' ? (i.completedOn ?? i.openedOn) : null,
        i.status === 'cancelled' ? (i.cancelledReason ?? 'Cancelled in the old system') : null,
        i.source,
        i.jobExternalId,
        JSON.stringify({ ...i.jobCustom, openedOn: i.openedOn }),
      ],
    );
    if (i.invoice)
      await rows(
        ctx,
        'insert into work.job_billing (company_id, job_id, invoice_ref, invoiced_on, amount, currency, source, external_id) values ($1,$2,$3,$4,$5,$6,$7,$8)',
        [
          ctx.companyId,
          job.id,
          i.invoice.ref,
          i.invoice.on,
          i.invoice.amount,
          i.currency,
          i.source,
          i.jobExternalId,
        ],
      );
    return { jobId: job.id, requestId: req.id, number, existing: false };
  },
});

export * from './entities';
