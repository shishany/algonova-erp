import { type PrintMark, type Template, checkTemplate, compile } from '@algonova/reporting';
import { describe, expect, it } from 'vitest';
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

const MARK: PrintMark = {
  kind: 'original',
  copyNumber: 0,
  printedAt: '2027-03-05 14:30',
  printedBy: 'Sample User',
};

const cases = [
  { name: 'invoice', template: invoiceTemplate, contract: invoiceContract, data: sampleInvoice, mark: MARK },
  {
    name: 'credit-note',
    template: creditNoteTemplate,
    contract: creditNoteContract,
    data: sampleCreditNote,
    mark: { ...MARK, kind: 'copy', copyNumber: 2 } as PrintMark,
  },
  { name: 'receipt', template: receiptTemplate, contract: receiptContract, data: sampleReceipt, mark: MARK },
  {
    name: 'payment-voucher',
    template: paymentVoucherTemplate,
    contract: paymentVoucherContract,
    data: samplePaymentVoucher,
    mark: MARK,
  },
  {
    name: 'statement',
    template: statementTemplate,
    contract: statementContract,
    data: sampleStatement,
    mark: null,
  },
] as const;

describe('delivered finance templates', () => {
  for (const c of cases) {
    it(`${c.name}: passes the publish checks (legal fields placed, no unknown field, no raw colour or outside address)`, () => {
      expect(checkTemplate(c.template, c.contract)).toEqual([]);
    });

    // Golden pages (§4.12, §10 check 12): the compiled page for each language variant is stored in `__golden__`. A change
    // to a template or to the compiler that alters a page fails here until the golden files are updated in the same change.
    for (const language of ['en', 'ar', 'both'] as const) {
      it(`${c.name}: golden page, ${language}`, async () => {
        const { html, dashed } = compile(c.template as Template, c.data, {
          language,
          digits: 'western',
          mark: c.mark,
        });
        await expect(html).toMatchFileSnapshot(`__golden__/${c.name}.${language}.html`);
        expect(
          dashed.filter(
            (d) => !['header.memo', 'header.originalNumber', 'rows.debit', 'rows.credit'].includes(d),
          ),
        ).toEqual([]);
      });
    }
  }

  it('the direction follows the language; a bilingual page follows the company default', () => {
    const base = { digits: 'western', mark: null } as const;
    expect(compile(invoiceTemplate, sampleInvoice, { ...base, language: 'en' }).direction).toBe('ltr');
    expect(compile(invoiceTemplate, sampleInvoice, { ...base, language: 'ar' }).direction).toBe('rtl');
    expect(
      compile(invoiceTemplate, sampleInvoice, { ...base, language: 'both', bilingualDirection: 'ltr' })
        .direction,
    ).toBe('ltr');
  });

  it('digits: the company setting decides, amounts keep their currency and decimals', () => {
    const w = compile(invoiceTemplate, sampleInvoice, { language: 'en', digits: 'western' }).html;
    expect(w).toContain('16,014.23 SAR');
    expect(w).toContain('13,951.50 SAR');
    const a = compile(invoiceTemplate, sampleInvoice, { language: 'ar', digits: 'arabic_indic' }).html;
    expect(a).toContain('١٦٬٠١٤٫٢٣ SAR');
  });

  it('a field that is empty prints as a dash, never a gap (§4.1 step 3)', () => {
    const data = { ...sampleInvoice, buyer: { ...sampleInvoice.buyer, vat: null } };
    const out = compile(invoiceTemplate, data, { language: 'en', digits: 'western' });
    expect(out.dashed).toContain('buyer.vat');
    expect(out.html).toContain('<span class="dash">—</span>');
  });

  it('a draft prints with the draft watermark; a cancelled document with its status', () => {
    const draft = compile(invoiceTemplate, sampleInvoice, {
      language: 'both',
      digits: 'western',
      mark: { kind: 'draft', printedAt: 'x', printedBy: 'y' },
    });
    expect(draft.html).toContain('wm wm-draft');
    const cancelled = compile(invoiceTemplate, sampleInvoice, {
      language: 'en',
      digits: 'western',
      mark: { ...MARK, cancelled: true },
    });
    expect(cancelled.html).toContain('wm wm-cancelled');
  });

  it('values are escaped; the page has no script and no outside address', () => {
    const data = {
      ...sampleInvoice,
      buyer: { ...sampleInvoice.buyer, name: { en: '<script>alert(1)</script>', ar: 'x' } },
    };
    const { html } = compile(invoiceTemplate, data, { language: 'en', digits: 'western' });
    expect(html).not.toContain('<script');
    expect(html).toContain('&lt;script&gt;');
    expect(html).not.toMatch(/https?:\/\//);
    expect(html).toContain("default-src 'none'");
  });

  it('the check refuses a template that misses a legal field, uses an unknown one, or carries a colour or address', () => {
    const missing: Template = {
      ...invoiceTemplate,
      blocks: invoiceTemplate.blocks.filter((b) => b.type !== 'table'),
    };
    const codes = checkTemplate(missing, invoiceContract).map((i) => i.message);
    expect(codes.some((m) => m.includes('lines.description'))).toBe(true);
    const unknown: Template = {
      ...invoiceTemplate,
      blocks: [...invoiceTemplate.blocks, { type: 'field', field: 'header.nope', format: 'text' }],
    };
    expect(checkTemplate(unknown, invoiceContract).map((i) => i.code)).toContain('unknown_field');
    const raw: Template = {
      ...invoiceTemplate,
      blocks: [...invoiceTemplate.blocks, { type: 'text', text: { en: 'see https://example.com', ar: 'x' } }],
    };
    expect(checkTemplate(raw, invoiceContract).map((i) => i.code)).toContain('forbidden_content');
    const oneLanguage = {
      ...invoiceTemplate,
      blocks: [...invoiceTemplate.blocks, { type: 'text', text: { en: 'only English', ar: '' } }],
    };
    expect(checkTemplate(oneLanguage, invoiceContract).map((i) => i.code)).toContain('invalid_model');
  });
});
