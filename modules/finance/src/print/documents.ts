import {
  type CurrencyWords,
  type DocumentState,
  type DocumentType,
  type LoadParams,
  type LoadedDocument,
  type Money,
  DocumentRegistry,
  WordsUnavailableError,
  amountInWords,
  createDesignerCommands,
  createPrintCommand,
} from '@algonova/reporting';
import { CommandError } from '@algonova/kernel';
import type pg from 'pg';
import {
  creditNoteContract,
  invoiceContract,
  paymentVoucherContract,
  receiptContract,
  statementContract,
} from './contracts';
import {
  sampleCreditNote,
  sampleInvoice,
  samplePaymentVoucher,
  sampleReceipt,
  sampleStatement,
} from './fixtures';
import {
  creditNoteTemplate,
  invoiceTemplate,
  paymentVoucherTemplate,
  receiptTemplate,
  statementTemplate,
} from './templates';

// The finance side of the print service: each document type loads its contract data as the reader (row-level security
// applies, so a field the reader may not see is empty and prints as a dash) and says whether it is a legal document.

type Q = Pick<pg.PoolClient, 'query'>;

const bi = (en: string, ar: string) => ({ en, ar });

async function currencyDecimals(c: Q, code: string): Promise<number> {
  const r = await c.query<{ decimals: number }>('select decimals from core.currency where code=$1', [code]);
  const d = r.rows[0]?.decimals;
  if (d === undefined) throw new CommandError('validation', `Unknown currency ${code}`);
  return d;
}

const money = (amount: string | null, currency: string, decimals: number): Money | null =>
  amount === null ? null : { amount, currency, decimals };

/** Words in both languages for an amount, or null when the currency has no words configuration (it cannot print in words). */
async function words(c: Q, company: string, amount: string, currency: string, on: string) {
  const r = await c.query<{ cfg: CurrencyWords | null }>(
    'select core.config_value($1, $2, $3::date) as cfg',
    [`reporting.currency_words.${currency}`, company, on],
  );
  try {
    return amountInWords(amount, currency, r.rows[0]?.cfg ?? null);
  } catch (e) {
    if (e instanceof WordsUnavailableError) return null;
    throw e;
  }
}

async function seller(c: Q, company: string) {
  const r = await c.query<{
    name_en: string;
    name_ar: string;
    legal_name_en: string;
    legal_name_ar: string;
    vat_number: string | null;
    cr_number: string | null;
    default_language: 'en' | 'ar';
    address: string | null;
  }>(
    `select co.name_en, co.name_ar, co.legal_name_en, co.legal_name_ar, co.vat_number, co.cr_number, co.default_language,
            (select nullif(concat_ws(', ', d.address->>'building_no', d.address->>'street', d.address->>'district', d.address->>'city',
                                     d.address->>'postal_code', d.address->>'country'), '')
               from org.branch_detail d join core.branch b on b.company_id = d.company_id and b.id = d.branch_id
              where d.company_id = co.id and d.active order by b.created_at limit 1) as address
       from core.company co where co.id = $1`,
    [company],
  );
  const s = r.rows[0];
  if (!s) throw new CommandError('forbidden', 'No access to this company');
  return {
    defaultLanguage: s.default_language,
    party: {
      name: bi(s.legal_name_en || s.name_en, s.legal_name_ar || s.name_ar),
      vat: s.vat_number,
      cr: s.cr_number,
      address: s.address,
    },
  };
}

async function buyer(c: Q, company: string, partyId: string | null) {
  if (!partyId) return { name: bi('', ''), vat: null, cr: null, address: null };
  const r = await c.query<{
    name_en: string | null;
    name_ar: string | null;
    legal_name_en: string | null;
    legal_name_ar: string | null;
    vat: string | null;
    cr: string | null;
    address: string | null;
  }>(
    `select p.name_en, p.name_ar, p.legal_name_en, p.legal_name_ar,
            (select i.number from masterdata.party_identifier i where i.company_id = p.company_id and i.party_id = p.id and i.type = 'vat' and i.active limit 1) as vat,
            (select i.number from masterdata.party_identifier i where i.company_id = p.company_id and i.party_id = p.id and i.type = 'cr' and i.active limit 1) as cr,
            (select nullif(concat_ws(', ', a.building_no, a.street, a.district, a.city, a.postal_code, a.country, a.line1, a.line2), '')
               from masterdata.party_address a where a.company_id = p.company_id and a.party_id = p.id and a.active
              order by a.is_default desc, a.valid_from desc limit 1) as address
       from masterdata.party p where p.company_id = $1 and p.id = $2`,
    [company, partyId],
  );
  const p = r.rows[0];
  // A reader who may not see the party gets no row: the name prints as a dash, never a guess.
  if (!p) return { name: bi('', ''), vat: null, cr: null, address: null };
  return {
    name: bi(p.legal_name_en || p.name_en || '', p.legal_name_ar || p.name_ar || ''),
    vat: p.vat,
    cr: p.cr,
    address: p.address,
  };
}

const stateOf = (status: string): DocumentState =>
  status === 'draft' || status === 'submitted' ? 'draft' : status === 'cancelled' ? 'cancelled' : 'posted';

function taxDocumentType(
  kind: 'invoice' | 'credit_note',
  contract: typeof invoiceContract,
  template: typeof invoiceTemplate,
): DocumentType {
  return {
    key: kind,
    legal: true,
    permission: 'ar.invoice.print',
    contract,
    template,
    sample: kind === 'invoice' ? sampleInvoice : sampleCreditNote,
    async load(c, company, p: LoadParams): Promise<LoadedDocument> {
      const r = await c.query<{
        id: string;
        number: string;
        kind: string;
        status: string;
        customer_id: string;
        issue_date: string;
        supply_date: string;
        due_date: string;
        currency: string;
        net: string;
        tax: string;
        total: string;
        memo: string | null;
        original_number: string | null;
        decimals: number;
      }>(
        `select i.id, i.number, i.kind, i.status, i.customer_id, i.issue_date::text, i.supply_date::text, i.due_date::text,
                i.currency, i.net::text, i.tax::text, i.total::text, i.memo, o.number as original_number, cur.decimals
           from ar.invoice i join core.currency cur on cur.code = i.currency
           left join ar.invoice o on o.company_id = i.company_id and o.id = i.original_invoice_id
          where i.company_id = $1 and i.id = $2`,
        [company, p.recordId],
      );
      const inv = r.rows[0];
      if (!inv) throw new CommandError('validation', 'Invoice not found');
      if (inv.kind !== kind)
        throw new CommandError(
          'validation',
          `This is a ${inv.kind.replace('_', ' ')}, not a ${kind.replace('_', ' ')}`,
        );
      const d = inv.decimals;
      const m = (a: string) => money(a, inv.currency, d)!;
      const lines = await c.query<{
        line_no: number;
        description: string;
        quantity: string;
        unit_price: string;
        discount: string;
        net: string;
        tax_rate: string;
        tax_amount: string;
        line_total: string;
      }>(
        `select line_no, description, quantity::text, unit_price::text, discount::text, net::text, tax_rate::text, tax_amount::text, (net + tax_amount)::text as line_total
           from ar.invoice_line where company_id = $1 and invoice_id = $2 and active order by line_no`,
        [company, inv.id],
      );
      const byRate = await c.query<{ tax_rate: string; net: string; tax: string }>(
        `select tax_rate::text, sum(net)::text as net, sum(tax_amount)::text as tax
           from ar.invoice_line where company_id = $1 and invoice_id = $2 and active group by tax_rate order by tax_rate desc`,
        [company, inv.id],
      );
      const [s, b, totalWords] = await Promise.all([
        seller(c, company),
        buyer(c, company, inv.customer_id),
        words(c, company, inv.total, inv.currency, inv.issue_date),
      ]);
      return {
        state: stateOf(inv.status),
        number: stateOf(inv.status) === 'draft' ? null : inv.number,
        defaultLanguage: s.defaultLanguage,
        data: {
          header: {
            number: stateOf(inv.status) === 'draft' ? null : inv.number,
            issueDate: inv.issue_date,
            supplyDate: inv.supply_date,
            dueDate: inv.due_date,
            currency: inv.currency,
            memo: inv.memo,
            originalNumber: inv.original_number,
          },
          seller: s.party,
          buyer: b,
          lines: lines.rows.map((l) => ({
            no: String(l.line_no),
            description: l.description,
            quantity: l.quantity,
            unitPrice: m(l.unit_price),
            discount: m(l.discount),
            net: m(l.net),
            taxRate: l.tax_rate,
            tax: m(l.tax_amount),
            total: m(l.line_total),
          })),
          byRate: byRate.rows.map((r2) => ({ rate: r2.tax_rate, net: m(r2.net), tax: m(r2.tax) })),
          totals: { net: m(inv.net), tax: m(inv.tax), total: m(inv.total), totalWords },
        },
      };
    },
  };
}

const METHODS: Record<string, { en: string; ar: string }> = {
  cash: bi('Cash', 'نقدا'),
  bank_transfer: bi('Bank transfer', 'تحويل بنكي'),
  cheque: bi('Cheque', 'شيك'),
  card: bi('Card', 'بطاقة'),
  other: bi('Other', 'أخرى'),
};

const receiptType: DocumentType = {
  key: 'receipt',
  legal: true,
  permission: 'ar.receipt.print',
  contract: receiptContract,
  template: receiptTemplate,
  sample: sampleReceipt,
  async load(c, company, p) {
    const r = await c.query<{
      id: string;
      number: string;
      customer_id: string;
      receipt_date: string;
      amount: string;
      currency: string;
      method: string;
      reference: string | null;
      status: string;
      decimals: number;
    }>(
      `select r.id, r.number, r.customer_id, r.receipt_date::text, r.amount::text, r.currency, r.method, r.reference, r.status, cur.decimals
         from ar.receipt r join core.currency cur on cur.code = r.currency where r.company_id = $1 and r.id = $2`,
      [company, p.recordId],
    );
    const rc = r.rows[0];
    if (!rc) throw new CommandError('validation', 'Receipt not found');
    const alloc = await c.query<{ number: string; allocated_on: string; amount: string }>(
      `select i.number, a.allocated_on::text, a.amount::text
         from ar.allocation a join ar.invoice i on i.company_id = a.company_id and i.id = a.invoice_id
        where a.company_id = $1 and a.receipt_id = $2 and a.active order by a.allocated_on, i.number`,
      [company, rc.id],
    );
    const [s, b, amountWords] = await Promise.all([
      seller(c, company),
      buyer(c, company, rc.customer_id),
      words(c, company, rc.amount, rc.currency, rc.receipt_date),
    ]);
    const m = (a: string) => money(a, rc.currency, rc.decimals)!;
    return {
      state: rc.status === 'reversed' ? 'cancelled' : 'posted',
      number: rc.number,
      defaultLanguage: s.defaultLanguage,
      data: {
        header: {
          number: rc.number,
          receiptDate: rc.receipt_date,
          method: METHODS[rc.method] ?? bi(rc.method, rc.method),
          reference: rc.reference,
        },
        seller: s.party,
        buyer: b,
        amount: m(rc.amount),
        amountWords,
        allocations: alloc.rows.map((a) => ({
          invoice: a.number,
          date: a.allocated_on,
          amount: m(a.amount),
        })),
      },
    };
  },
};

const paymentVoucherType: DocumentType = {
  key: 'payment_voucher',
  legal: true,
  permission: 'ap.payment.print',
  contract: paymentVoucherContract,
  template: paymentVoucherTemplate,
  sample: samplePaymentVoucher,
  async load(c, company, p) {
    const r = await c.query<{
      id: string;
      number: string;
      supplier_id: string;
      payment_date: string;
      amount: string;
      currency: string;
      method: string;
      reference: string | null;
      status: string;
      decimals: number;
    }>(
      `select r.id, r.number, r.supplier_id, r.payment_date::text, r.amount::text, r.currency, r.method, r.reference, r.status, cur.decimals
         from ap.payment r join core.currency cur on cur.code = r.currency where r.company_id = $1 and r.id = $2`,
      [company, p.recordId],
    );
    const pay = r.rows[0];
    if (!pay) throw new CommandError('validation', 'Payment not found');
    const alloc = await c.query<{ number: string; allocated_on: string; amount: string }>(
      `select coalesce(nullif(b.supplier_invoice_no, ''), b.number) as number, a.allocated_on::text, a.amount::text
         from ap.allocation a join ap.bill b on b.company_id = a.company_id and b.id = a.bill_id
        where a.company_id = $1 and a.payment_id = $2 and a.active order by a.allocated_on, b.number`,
      [company, pay.id],
    );
    const [s, b, amountWords] = await Promise.all([
      seller(c, company),
      buyer(c, company, pay.supplier_id),
      words(c, company, pay.amount, pay.currency, pay.payment_date),
    ]);
    const m = (a: string) => money(a, pay.currency, pay.decimals)!;
    return {
      state: pay.status === 'reversed' ? 'cancelled' : 'posted',
      number: pay.number,
      defaultLanguage: s.defaultLanguage,
      data: {
        header: {
          number: pay.number,
          paymentDate: pay.payment_date,
          method: METHODS[pay.method] ?? bi(pay.method, pay.method),
          reference: pay.reference,
        },
        seller: s.party,
        buyer: b,
        amount: m(pay.amount),
        amountWords,
        allocations: alloc.rows.map((a) => ({ bill: a.number, date: a.allocated_on, amount: m(a.amount) })),
      },
    };
  },
};

const MOVEMENT_TYPES = {
  invoice: bi('Invoice', 'فاتورة'),
  credit_note: bi('Credit note', 'إشعار دائن'),
  debit_note: bi('Debit note', 'إشعار مدين'),
  receipt: bi('Receipt', 'سند قبض'),
};

/** Statement of account: one customer, one currency, a period. Not a legal document: it prints from live data each time. */
const statementType: DocumentType = {
  key: 'statement',
  legal: false,
  permission: 'ar.statement.print',
  contract: statementContract,
  template: statementTemplate,
  sample: sampleStatement,
  async load(c, company, p) {
    const today = (await c.query<{ d: string }>('select core.business_date()::text as d')).rows[0]!.d;
    const to = typeof p.params.to === 'string' ? p.params.to : today;
    const from =
      typeof p.params.from === 'string'
        ? p.params.from
        : (await c.query<{ d: string }>('select ($1::date - 90)::text as d', [to])).rows[0]!.d;
    const base = (
      await c.query<{ b: string }>('select base_currency as b from core.company where id=$1', [company])
    ).rows[0]!.b;
    const currency = typeof p.params.currency === 'string' ? p.params.currency.toUpperCase() : base;
    if (!/^\d{4}-\d{2}-\d{2}$/.test(from) || !/^\d{4}-\d{2}-\d{2}$/.test(to) || from > to)
      throw new CommandError('validation', 'The statement period is not valid');
    const decimals = await currencyDecimals(c, currency);
    const m = (a: string | null) => money(a, currency, decimals);
    const movements = `
      select d, sort, ref, type, debit, credit from (
        select i.issue_date as d, 1 as sort, i.number as ref, i.kind as type,
               case when i.kind <> 'credit_note' then i.total end as debit,
               case when i.kind = 'credit_note' then i.total end as credit
          from ar.invoice i where i.company_id = $1 and i.customer_id = $2 and i.currency = $3
           and i.status in ('issued', 'partly_paid', 'paid', 'written_off')
        union all
        select r.receipt_date, 2, r.number, 'receipt', null, r.amount
          from ar.receipt r where r.company_id = $1 and r.customer_id = $2 and r.currency = $3 and r.status = 'recorded'
      ) x`;
    const opening = (
      await c.query<{ v: string }>(
        `select coalesce(sum(coalesce(debit, 0) - coalesce(credit, 0)), 0)::text as v from (${movements}) y where d < $4::date`,
        [company, p.recordId, currency, from],
      )
    ).rows[0]!.v;
    const rows = await c.query<{
      d: string;
      ref: string;
      type: keyof typeof MOVEMENT_TYPES;
      debit: string | null;
      credit: string | null;
      balance: string;
    }>(
      `select d::text, ref, type, debit::text, credit::text,
              ($5::numeric + sum(coalesce(debit, 0) - coalesce(credit, 0)) over (order by d, sort, ref rows unbounded preceding))::text as balance
         from (${movements}) y where d between $4::date and $6::date order by d, sort, ref`,
      [company, p.recordId, currency, from, opening, to],
    );
    const closing = rows.rows.at(-1)?.balance ?? opening;
    const [s, b] = await Promise.all([seller(c, company), buyer(c, company, p.recordId)]);
    return {
      state: 'posted',
      number: null,
      defaultLanguage: s.defaultLanguage,
      data: {
        header: { from, to, currency, opening: m(opening), closing: m(closing) },
        seller: s.party,
        buyer: b,
        rows: rows.rows.map((x) => ({
          date: x.d,
          type: MOVEMENT_TYPES[x.type],
          reference: x.ref,
          debit: m(x.debit),
          credit: m(x.credit),
          balance: m(x.balance),
        })),
      },
    };
  },
};

export const financeDocuments = new DocumentRegistry()
  .register(taxDocumentType('invoice', invoiceContract, invoiceTemplate))
  .register(taxDocumentType('credit_note', creditNoteContract, creditNoteTemplate))
  .register(receiptType)
  .register(paymentVoucherType)
  .register(statementType);

/** `reporting.document.print` over the finance document types. */
export const printFinanceDocument = createPrintCommand(financeDocuments);

/** The designer's commands (copy, save, submit, publish, return) over the finance document types. */
export const financeDesigner = createDesignerCommands(financeDocuments);
