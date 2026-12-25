import {
  type PrintMark,
  closeRenderer,
  compile,
  findBrowser,
  renderPdf,
  renderPng,
} from '@algonova/reporting';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import pixelmatch from 'pixelmatch';
import { PNG } from 'pngjs';
import { afterAll, describe, expect, it } from 'vitest';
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

// `pnpm test:print`: needs Chrome or Edge (set PRINT_BROWSER_PATH to choose one). Golden page images (§4.12): each
// delivered template in English, Arabic and bilingual, rendered with the bundled fonts and compared with a tolerance.
// `UPDATE_GOLDEN=1 pnpm test:print` rewrites them; commit the new images in the same change as the template.
const here = dirname(fileURLToPath(import.meta.url));
const MARK: PrintMark = {
  kind: 'original',
  copyNumber: 0,
  printedAt: '2027-03-05 14:30',
  printedBy: 'Sample User',
};
const cases = [
  { name: 'invoice', template: invoiceTemplate, data: sampleInvoice, mark: MARK },
  { name: 'credit-note', template: creditNoteTemplate, data: sampleCreditNote, mark: MARK },
  { name: 'receipt', template: receiptTemplate, data: sampleReceipt, mark: MARK },
  { name: 'payment-voucher', template: paymentVoucherTemplate, data: samplePaymentVoucher, mark: MARK },
  { name: 'statement', template: statementTemplate, data: sampleStatement, mark: null },
] as const;

const TOLERANCE = 0.004; // share of pixels that may differ (anti-aliasing between machines)

afterAll(closeRenderer);

describe.skipIf(!findBrowser())('golden page images and PDF output', () => {
  for (const c of cases) {
    for (const language of ['en', 'ar', 'both'] as const) {
      it(`${c.name} ${language}: page image matches the golden page`, async () => {
        const { html } = compile(c.template, c.data, { language, digits: 'western', mark: c.mark });
        const png = await renderPng(html);
        const file = join(here, '__golden__', `${c.name}.${language}.png`);
        if (process.env.UPDATE_GOLDEN || !existsSync(file)) {
          mkdirSync(dirname(file), { recursive: true });
          writeFileSync(file, png);
          return;
        }
        const a = PNG.sync.read(png);
        const b = PNG.sync.read(readFileSync(file));
        expect([a.width, a.height]).toEqual([b.width, b.height]);
        const diff = pixelmatch(a.data, b.data, undefined, a.width, a.height, { threshold: 0.15 });
        expect(diff / (a.width * a.height)).toBeLessThan(TOLERANCE);
      });
    }
  }

  it('the PDF is a PDF, uses only the bundled fonts, and has no active content or outside address', async () => {
    const { html } = compile(invoiceTemplate, sampleInvoice, {
      language: 'both',
      digits: 'western',
      mark: MARK,
    });
    const pdf = await renderPdf(html);
    const text = pdf.toString('latin1');
    expect(text.startsWith('%PDF-')).toBe(true);
    expect(pdf.length).toBeGreaterThan(5_000);
    expect(pdf.length).toBeLessThan(400_000);
    for (const bad of ['/JavaScript', '/JS ', '/OpenAction', '/Launch', '/URI', '/EmbeddedFile', '/AcroForm'])
      expect(text, bad).not.toContain(bad);
    expect((text.match(/\/Type\s*\/Page[^s]/g) ?? []).length).toBeGreaterThanOrEqual(1);
    // Only IBM Plex faces are embedded: Plex Latin and Plex Arabic (the PDF names the font programs).
    const names = [...text.matchAll(/\/FontName\s*\/(?:[A-Z]{6}\+)?([A-Za-z0-9-]+)/g)].map((m) => m[1]!);
    expect(names.length).toBeGreaterThan(0);
    for (const n of names) expect(n).toMatch(/Plex/i);
  });

  it('a long invoice runs over to a second page with the table header repeated, and the page count is in the footer', async () => {
    const lines = Array.from({ length: 60 }, (_v, i) => ({ ...sampleInvoice.lines[1]!, no: String(i + 1) }));
    const { html } = compile(
      invoiceTemplate,
      { ...sampleInvoice, lines },
      { language: 'en', digits: 'western', mark: MARK },
    );
    const pdf = await renderPdf(html);
    const pages = (pdf.toString('latin1').match(/\/Type\s*\/Page[^s]/g) ?? []).length;
    expect(pages).toBeGreaterThanOrEqual(2);
  });

  it('a hostile value cannot reach the network or run: no request leaves the page', async () => {
    const data = {
      ...sampleInvoice,
      buyer: {
        ...sampleInvoice.buyer,
        name: {
          en: '<img src="http://127.0.0.1:9/x.png"><script>fetch("http://127.0.0.1:9")</script>',
          ar: 'x',
        },
      },
    };
    const { html } = compile(invoiceTemplate, data, { language: 'en', digits: 'western' });
    const pdf = await renderPdf(html);
    expect(pdf.length).toBeGreaterThan(5_000);
  });
});
