import { describe, expect, it } from 'vitest';
import { checkTemplate, fieldUses } from './check';
import { diffModels, toModel } from './designer';
import { compile, palette } from './compile';
import { diffImages } from './visual';
import type { DataContract, Template } from './model';
import { PNG } from 'pngjs';

const contract: DataContract = {
  documentType: 'doc',
  version: 1,
  fields: [
    { key: 'no', label: { en: 'Number', ar: 'الرقم' }, type: 'text', requiredByLaw: true },
    { key: 'name', label: { en: 'Name', ar: 'الاسم' }, type: 'bilingual' },
    {
      key: 'rows',
      label: { en: 'Rows', ar: 'البنود' },
      type: 'list',
      item: [{ key: 'd', label: { en: 'D', ar: 'د' }, type: 'text' }],
    },
  ],
};
const base: Template = {
  key: 'custom.t',
  version: 1,
  documentType: 'doc',
  kind: 'document',
  contractVersion: 1,
  title: { en: 'T', ar: 'ت' },
  page: { size: 'A4', orientation: 'portrait', marginMm: 14 },
  blocks: [
    { type: 'field', field: 'no', format: 'text' },
    { type: 'group', layout: 'stack', children: [{ type: 'field', field: 'name', format: 'bilingual' }] },
  ],
};
const sample = { no: '1', name: { en: 'A', ar: 'ا' }, rows: [{ d: 'x' }] };

describe('designer checks (§4.3 step 3)', () => {
  it('passes a complete template and runs a test render in each language', () => {
    expect(checkTemplate(base, contract, { sample })).toEqual([]);
  });
  it('names the block of an unknown field, at any depth, and the field a law requires', () => {
    const bad: Template = {
      ...base,
      blocks: [
        { type: 'group', layout: 'stack', children: [{ type: 'field', field: 'ghost', format: 'text' }] },
      ],
    };
    const issues = checkTemplate(bad, contract);
    expect(issues).toContainEqual(
      expect.objectContaining({ code: 'unknown_field', block: 'blocks[0].children[0]', field: 'ghost' }),
    );
    expect(issues).toContainEqual(expect.objectContaining({ code: 'missing_required', field: 'no' }));
  });
  it('lists every use of a field with its block', () => {
    expect(fieldUses(base.blocks)).toEqual([
      { field: 'no', block: 'blocks[0]' },
      { field: 'name', block: 'blocks[1].children[0]' },
    ]);
  });
});

describe('change summary (§4.3 step 4)', () => {
  it('lists added, removed and changed blocks and page changes', () => {
    const next = toModel({
      ...base,
      page: { ...base.page, marginMm: 20 },
      blocks: [
        { type: 'field', field: 'no', format: 'money' },
        { type: 'text', text: { en: 'x', ar: 'س' } },
      ],
    });
    const d = diffModels(toModel(base), next);
    expect(d).toContainEqual({ path: 'blocks[0]', change: 'changed', blockType: 'field' });
    expect(d).toContainEqual({ path: 'blocks[1]', change: 'changed', blockType: 'text' });
    expect(d).toContainEqual({ path: 'page', change: 'changed', blockType: 'page' });
    expect(diffModels(toModel(base), toModel(base))).toEqual([]);
    expect(diffModels(null, toModel(base)).every((c) => c.change === 'added')).toBe(true);
  });
});

describe('brand profile in the page (§4.8)', () => {
  const brand = {
    accent: 'navy' as const,
    text: 'ink' as const,
    footer: { en: 'Client footer', ar: 'تذييل' },
    legal: [{ en: 'CR 1', ar: 'سجل 1' }],
    assets: {},
  };
  const withBrand: Template = {
    ...base,
    blocks: [
      { type: 'brand', part: 'legal' },
      { type: 'image', asset: 'stamp', widthMm: 30 },
      { type: 'image', asset: 'logo', widthMm: 30 },
    ],
  };
  it('uses token names for colours, prints the legal lines, and takes the logo from the profile', () => {
    expect(palette(brand).primary).toBe(palette(null).navy);
    const { html } = compile(withBrand, sample, {
      language: 'both',
      digits: 'western',
      brand,
      brandImages: { logo: 'data:image/png;base64,AAAA' },
    });
    expect(html).toContain('سجل 1');
    expect(html).toContain('src="data:image/png;base64,AAAA"');
    expect(html).not.toContain('asset:stamp'); // no stamp in the profile: nothing is printed for it
  });
  it('without a profile the Algonova logo prints and the brand block is empty', () => {
    const { html } = compile(withBrand, sample, { language: 'en', digits: 'western' });
    expect(html).toContain('asset:logo');
    expect(html).not.toContain('class="br');
  });
});

describe('visual difference', () => {
  const page = (w: number, h: number, shade: number) => {
    const p = new PNG({ width: w, height: h });
    p.data.fill(shade);
    return PNG.sync.write(p);
  };
  it('reports zero for identical pages and a share for changed ones, even at different heights', () => {
    expect(diffImages(page(10, 10, 255), page(10, 10, 255)).ratio).toBe(0);
    expect(diffImages(page(10, 10, 255), page(10, 10, 0)).ratio).toBe(1);
    expect(diffImages(page(10, 10, 255), page(10, 20, 255)).ratio).toBe(0);
  });
});
