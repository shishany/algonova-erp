import { baseCurrency, calc, iso, money, postEntry } from '@algonova/finance';
import { CommandError, defineCommand } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import { createHash } from 'node:crypto';
import { z } from 'zod';

// Opening balances (data-import.md §4.10, decision 3): the trial balance by account is loaded as ONE balanced entry per
// company, cut-over date and currency, through the finance posting service. Subledgers (open receivables, payables) are
// loaded later as open documents against a control account; a control account is refused here by the posting service, which
// accepts postings to it only from its own module. The entry must balance per currency or the whole file is refused.

const line = z.object({
  accountCode: z.string().min(1),
  debit: money.optional(),
  credit: money.optional(),
  /** Absent means the company's base currency. */
  currency: z.string().length(3).optional(),
  amountTx: money.optional(),
  rateToBase: z.string().optional(),
  costCentreId: z.string().uuid().optional(),
  businessLineId: z.string().uuid().optional(),
  projectId: z.string().uuid().optional(),
  partyId: z.string().uuid().optional(),
  description: z.string().optional(),
});

/** A stable id per company, date and currency: posting the same group twice is the same entry (idempotent source). */
export function openingSourceId(companyId: string, entryDate: string, currency: string): string {
  const h = createHash('sha256').update(`opening|${companyId}|${entryDate}|${currency}`).digest('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-4${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

export const loadOpeningBalances = defineCommand({
  name: 'integration.opening.load',
  permission: 'integration.opening.load',
  schema: z.object({
    entryDate: iso,
    lines: z.array(line).min(2),
    label: z.string().optional(),
  }),
  async handler(ctx, i) {
    const allowed = await one<{ ok: boolean }>(ctx, 'select core.has_permission($1,$2) as ok', [
      ctx.companyId,
      'ledger.entry.post_manual',
    ]);
    if (!allowed.ok)
      throw new CommandError('forbidden', 'Loading opening balances needs the right to post manual journals');
    const base = await baseCurrency(ctx);
    const codes = [...new Set(i.lines.map((l) => l.accountCode))];
    const accounts = await rows<{ id: string; code: string }>(
      ctx,
      'select id, code from ledger.account where company_id=$1 and code = any($2::text[]) and active',
      [ctx.companyId, codes],
    );
    const idOf = new Map(accounts.map((a) => [a.code, a.id]));
    const unknown = codes.filter((c) => !idOf.has(c));
    if (unknown.length)
      throw new CommandError('validation', `Unknown accounts: ${unknown.join(', ')}; nothing is loaded`);

    const groups = new Map<string, z.infer<typeof line>[]>();
    for (const l of i.lines) {
      if (Number(l.debit ?? '0') > 0 && Number(l.credit ?? '0') > 0)
        throw new CommandError(
          'validation',
          `Account ${l.accountCode} has both a debit and a credit on one line`,
        );
      const cur = l.currency ?? base;
      groups.set(cur, [...(groups.get(cur) ?? []), l]);
    }
    // The whole file is checked before anything is posted: a group that does not balance refuses all of it.
    for (const [cur, ls] of groups) {
      const diff = await calc(
        ctx,
        'coalesce((select sum(x::numeric) from unnest($1::text[]) x),0) - coalesce((select sum(y::numeric) from unnest($2::text[]) y),0)',
        [ls.map((l) => l.debit ?? '0'), ls.map((l) => l.credit ?? '0')],
      );
      if (Number(diff) !== 0)
        throw new CommandError(
          'validation',
          `The ${cur} balances differ by ${diff}; the file is refused whole`,
        );
      if (cur !== base && ls.some((l) => !l.amountTx || !l.rateToBase))
        throw new CommandError(
          'validation',
          `${cur} lines need the amount in ${cur} and the rate to ${base}; no rate is guessed`,
        );
      const have = await rows(
        ctx,
        'select 1 from integration.opening_entry where company_id=$1 and entry_date=$2::date and currency=$3 and active',
        [ctx.companyId, i.entryDate, cur],
      );
      if (have.length)
        throw new CommandError(
          'validation',
          `Opening balances for ${cur} on ${i.entryDate} are already loaded; correct them by reversal and a new load`,
        );
    }
    const posted: { currency: string; entryId: string; lines: number; totalDebit: string }[] = [];
    for (const [cur, ls] of groups) {
      const entryId = await postEntry(ctx, {
        journalType: 'general',
        entryDate: i.entryDate,
        group: 'ledger',
        sourceType: 'integration.opening',
        sourceId: openingSourceId(ctx.companyId, i.entryDate, cur),
        memo: i.label ?? `Opening balances ${i.entryDate} ${cur}`,
        lines: ls.map((l) => ({
          accountId: idOf.get(l.accountCode)!,
          debit: l.debit,
          credit: l.credit,
          currency: cur === base ? undefined : cur,
          amountTx: l.amountTx,
          rateToBase: l.rateToBase,
          costCentreId: l.costCentreId,
          businessLineId: l.businessLineId,
          projectId: l.projectId,
          partyId: l.partyId,
          description: l.description,
        })),
      });
      const total = await calc(ctx, 'coalesce((select sum(x::numeric) from unnest($1::text[]) x),0)', [
        ls.map((l) => l.debit ?? '0'),
      ]);
      await rows(
        ctx,
        `insert into integration.opening_entry (company_id, entry_date, currency, entry_id, line_count, total_debit, job_label)
         values ($1,$2,$3,$4,$5,$6,$7)`,
        [ctx.companyId, i.entryDate, cur, entryId, ls.length, total, i.label ?? null],
      );
      posted.push({ currency: cur, entryId, lines: ls.length, totalDebit: total });
    }
    await ctx.emit('integration.opening.loaded', {
      entryDate: i.entryDate,
      currencies: posted.map((p) => p.currency),
    });
    return { entries: posted };
  },
});
