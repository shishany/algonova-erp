import { CommandError, defineCommand } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { z } from 'zod';
import { createBillDocument } from './payables';
import { createInvoiceDocument } from './index';
import { iso, money, uuid } from './posting';

// Intercompany, part 8 (consolidation.md §3.2, §3.3). The seller issues its own invoice and offers the mirror; the
// buyer later enters its own bill from the offer. Neither command writes the other company's tables: the two sides
// meet only in consol.intercompany_pair, through consol's own functions, and through the events below.

const offeredLine = z.object({
  description: z.string().min(1),
  quantity: money,
  unitPrice: money,
  discount: money.default('0'),
  taxCode: z.string().min(1),
  businessLineId: uuid.optional(),
  costCentreId: uuid.optional(),
});

/** Sets up which party of a member's books stands for another group company. Run as the group's parent. */
export const registerPartnerParty = defineCommand({
  name: 'consol.partner_party.register',
  permission: 'consol.partner_account.create',
  schema: z.object({ memberCompanyId: uuid, partnerCompanyId: uuid, partyId: uuid }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(ctx, 'select consol.register_partner_party($1,$2,$3,$4) as id', [
      ctx.companyId,
      i.memberCompanyId,
      i.partnerCompanyId,
      i.partyId,
    ]);
    await ctx.emit('consol.partner_party.registered', { partnerPartyId: r.id });
    return r;
  },
});

async function announce(
  ctx: { emit: (name: string, payload: Record<string, unknown>) => Promise<void> },
  pairId: string,
  state: string,
) {
  await ctx.emit(state === 'resolved' ? 'consol.pair.matched' : 'consol.pair.difference.found', { pairId });
}

/** The seller: an invoice to a group company, flagged intercompany, with the mirror offered to the buyer. */
export const issueIntercompanyInvoice = defineCommand({
  name: 'consol.intercompany.invoice.issue',
  permission: 'ar.invoice.create',
  schema: z.object({
    partnerCompanyId: uuid,
    issueDate: iso,
    currency: z.string().length(3),
    businessLineId: uuid.optional(),
    memo: z.string().optional(),
    lines: z.array(offeredLine).min(1),
  }),
  async handler(ctx, i) {
    const party = await rows<{ p: string | null }>(ctx, 'select consol.partner_party_for($1,$2) as p', [
      ctx.companyId,
      i.partnerCompanyId,
    ]);
    if (!party[0]?.p)
      throw new CommandError('validation', 'No party of this company stands for that group company');
    const inv = await createInvoiceDocument(ctx, {
      kind: 'invoice',
      customerId: party[0].p,
      issueDate: i.issueDate,
      currency: i.currency,
      businessLineId: i.businessLineId,
      memo: i.memo,
      lines: i.lines,
    });
    const pair = await one<{ id: string }>(ctx, 'select consol.mirror_offer($1,$2,$3,$4::jsonb,$5) as id', [
      ctx.companyId,
      inv.id,
      i.partnerCompanyId,
      JSON.stringify(
        i.lines.map((l) => ({
          description: l.description,
          quantity: l.quantity,
          unitPrice: l.unitPrice,
          discount: l.discount,
        })),
      ),
      i.memo ?? null,
    ]);
    await ctx.emit('ar.invoice.issued', { invoiceId: inv.id });
    await ctx.emit('consol.mirror.offered', { pairId: pair.id, invoiceId: inv.id });
    return { ...inv, pairId: pair.id };
  },
});

type PairRow = {
  pair_id: string;
  role: string;
  partner_company_id: string;
  own_currency: string;
  other_currency: string | null;
  pending_lines: Array<{ description: string; quantity: string; unitPrice: string; discount: string }> | null;
  other_total: string;
};

/** The buyer: enters its own bill from an offered mirror, choosing the account and tax code itself. */
export const acceptIntercompanyMirror = defineCommand({
  name: 'consol.intercompany.mirror.accept',
  permission: 'ap.bill.create',
  schema: z.object({
    pairId: uuid,
    invoiceDate: iso,
    accountId: uuid,
    taxCode: z.string().min(1),
    supplierInvoiceNo: z.string().optional(),
    businessLineId: uuid.optional(),
  }),
  async handler(ctx, i) {
    const found = await rows<PairRow>(
      ctx,
      `select pair_id, role, partner_company_id, other_currency, own_currency, pending_lines, other_total::text from consol.my_pairs($1) where pair_id=$2`,
      [ctx.companyId, i.pairId],
    );
    const p = found[0];
    if (!p || p.role !== 'buyer' || !p.pending_lines)
      throw new CommandError('validation', 'No open offer to accept');
    const supplier = await rows<{ p: string | null }>(ctx, 'select consol.partner_party_for($1,$2) as p', [
      ctx.companyId,
      p.partner_company_id,
    ]);
    if (!supplier[0]?.p)
      throw new CommandError('validation', 'No party of this company stands for the offering company');
    const bill = await createBillDocument(ctx, {
      kind: 'bill',
      supplierId: supplier[0].p,
      invoiceDate: i.invoiceDate,
      supplierInvoiceNo: i.supplierInvoiceNo,
      // The offer is in the seller's document currency, so both sides carry the same amounts.
      currency: p.other_currency ?? p.own_currency,
      businessLineId: i.businessLineId,
      lines: p.pending_lines.map((l) => ({
        description: l.description,
        accountId: i.accountId,
        quantity: l.quantity,
        unitPrice: l.unitPrice,
        discount: l.discount,
        taxCode: i.taxCode,
      })),
    });
    const r = await one<{ state: string }>(ctx, 'select consol.mirror_accept($1,$2,$3) as state', [
      ctx.companyId,
      i.pairId,
      bill.id,
    ]);
    await ctx.emit('ap.bill.entered', { billId: bill.id });
    await announce(ctx, i.pairId, r.state);
    return { ...bill, pairId: i.pairId, state: r.state };
  },
});

/** Accepts an open difference with a reason (§3.3 step 2). */
export const acceptIntercompanyDifference = defineCommand({
  name: 'consol.intercompany.difference.accept',
  permission: 'consol.intercompany.reconcile',
  schema: z.object({ pairId: uuid, reason: z.string().min(3) }),
  async handler(ctx, i) {
    await rows(ctx, 'select consol.pair_accept_difference($1,$2,$3)', [ctx.companyId, i.pairId, i.reason]);
    await ctx.emit('consol.pair.matched', { pairId: i.pairId, accepted: true });
    return { pairId: i.pairId, state: 'accepted' };
  },
});

/** Compares the two sides again after a correction in either company. */
export const rematchIntercompanyPair = defineCommand({
  name: 'consol.intercompany.pair.rematch',
  permission: 'consol.intercompany.reconcile',
  schema: z.object({ pairId: uuid }),
  async handler(ctx, i) {
    const r = await one<{ state: string }>(ctx, 'select consol.pair_rematch($1,$2) as state', [
      ctx.companyId,
      i.pairId,
    ]);
    await announce(ctx, i.pairId, r.state);
    return { pairId: i.pairId, state: r.state };
  },
});

/** The formal run for a period (§3.6): translates, eliminates matched pairs, books the next draft version. */
export const runConsolidation = defineCommand({
  name: 'consol.run.execute',
  permission: 'consol.run.execute',
  schema: z.object({
    period: iso,
    force: z.boolean().default(false),
    forceReason: z.string().min(3).optional(),
  }),
  async handler(ctx, i) {
    if (i.force && !i.forceReason) throw new CommandError('validation', 'A forced run needs a reason');
    const v = await one<{ id: string }>(ctx, 'select consol.run($1,$2,$3,$4) as id', [
      ctx.companyId,
      i.period,
      i.force,
      i.forceReason ?? null,
    ]);
    await ctx.emit('consol.run.completed', { versionId: v.id, period: i.period });
    return v;
  },
});

/** Signs a draft version off, making it final (§3.6, §5 rules 4 and 6). */
export const signOffConsolidation = defineCommand({
  name: 'consol.run.signoff',
  permission: 'consol.run.signoff',
  schema: z.object({ versionId: uuid }),
  async handler(ctx, i) {
    await rows(ctx, 'select consol.sign_off($1,$2)', [ctx.companyId, i.versionId]);
    await ctx.emit('consol.version.signed_off', { versionId: i.versionId });
    return { versionId: i.versionId };
  },
});
