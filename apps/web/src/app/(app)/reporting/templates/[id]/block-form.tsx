'use client';
import { Button, Field, Input, Textarea, cn } from '@algonova/ui';
import type { Block, Column } from '@algonova/reporting/model';
import {
  ASSETS,
  BRAND_PARTS,
  COLOUR_TOKENS,
  FILL_TOKENS,
  FORMATS,
  TEXT_STYLES,
} from '@algonova/reporting/model';
import { Plus, Trash2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import type { ContractFieldRow } from '../../../../../lib/reporting';

// The property form of one block in the designer (report-designer.md §4.3 step 2). Only token names and contract
// fields can be chosen: no colour value, no outside address and no free HTML can be typed here (§4.2, rule 7).

const selectClass =
  'h-10 w-full rounded-control border border-line bg-card px-3 text-base text-ink focus-visible:outline focus-visible:outline-2 focus-visible:outline-primary';

function Select({
  id,
  value,
  onChange,
  options,
  disabled,
}: {
  id: string;
  value: string;
  onChange: (v: string) => void;
  options: Array<{ value: string; label: string }>;
  disabled?: boolean;
}) {
  return (
    <select
      id={id}
      className={cn(selectClass)}
      value={value}
      disabled={disabled}
      onChange={(e) => onChange(e.target.value)}
    >
      {options.map((o) => (
        <option key={o.value} value={o.value}>
          {o.label}
        </option>
      ))}
    </select>
  );
}

export function BlockForm({
  block,
  onChange,
  contract,
  locale,
  readOnly,
}: {
  block: Block;
  onChange: (b: Block) => void;
  contract: ContractFieldRow[];
  locale: 'en' | 'ar';
  readOnly: boolean;
}) {
  const t = useTranslations('reporting.designer');
  const label = (x: { en: string; ar: string }) => (locale === 'ar' ? x.ar : x.en);
  const opts = (keys: readonly string[], ns: string) =>
    keys.map((k) => ({ value: k, label: t(`${ns}.${k}`) }));
  const fieldOptions = [
    { value: '', label: t('props.none') },
    ...contract
      .filter((f) => f.type !== 'list')
      .map((f) => ({ value: f.path, label: `${label(f.label)} (${f.path})` })),
  ];
  const listOptions = [
    { value: '', label: t('props.none') },
    ...contract.filter((f) => f.type === 'list').map((f) => ({ value: f.path, label: label(f.label) })),
  ];
  const styleOptions = [{ value: '', label: t('props.none') }, ...opts(TEXT_STYLES, 'styles')];
  const alignOptions = [{ value: '', label: t('props.none') }, ...opts(['start', 'center', 'end'], 'aligns')];
  const fmt = opts(FORMATS, 'formats');
  const rowId = 'bf';

  switch (block.type) {
    case 'text':
      return (
        <div className="flex flex-col gap-3">
          <Field id={`${rowId}-en`} label={t('props.text')}>
            <Textarea
              dir="ltr"
              className="text-start"
              value={block.text.en}
              disabled={readOnly}
              onChange={(e) => onChange({ ...block, text: { ...block.text, en: e.target.value } })}
            />
          </Field>
          <Field id={`${rowId}-ar`} label={t('props.textAr')}>
            <Textarea
              dir="rtl"
              value={block.text.ar}
              disabled={readOnly}
              onChange={(e) => onChange({ ...block, text: { ...block.text, ar: e.target.value } })}
            />
          </Field>
          <div className="grid grid-cols-3 gap-3">
            <Field id={`${rowId}-style`} label={t('props.style')}>
              <Select
                id={`${rowId}-style`}
                value={block.style ?? ''}
                disabled={readOnly}
                options={styleOptions}
                onChange={(v) =>
                  onChange({ ...block, style: v ? (v as (typeof TEXT_STYLES)[number]) : undefined })
                }
              />
            </Field>
            <Field id={`${rowId}-colour`} label={t('props.colour')}>
              <Select
                id={`${rowId}-colour`}
                value={block.colour ?? ''}
                disabled={readOnly}
                options={[{ value: '', label: t('props.none') }, ...opts(COLOUR_TOKENS, 'colours')]}
                onChange={(v) =>
                  onChange({ ...block, colour: v ? (v as (typeof COLOUR_TOKENS)[number]) : undefined })
                }
              />
            </Field>
            <Field id={`${rowId}-align`} label={t('props.align')}>
              <Select
                id={`${rowId}-align`}
                value={block.align ?? ''}
                disabled={readOnly}
                options={alignOptions}
                onChange={(v) => onChange({ ...block, align: v ? (v as 'start') : undefined })}
              />
            </Field>
          </div>
        </div>
      );
    case 'field':
      return (
        <div className="flex flex-col gap-3">
          <Field id={`${rowId}-field`} label={t('props.field')}>
            <Select
              id={`${rowId}-field`}
              value={block.field}
              disabled={readOnly}
              options={fieldOptions}
              onChange={(v) => onChange({ ...block, field: v })}
            />
          </Field>
          <div className="grid grid-cols-3 gap-3">
            <Field id={`${rowId}-format`} label={t('props.format')}>
              <Select
                id={`${rowId}-format`}
                value={block.format}
                disabled={readOnly}
                options={fmt}
                onChange={(v) =>
                  onChange({ ...block, format: v as Block extends { format: infer F } ? F : never })
                }
              />
            </Field>
            <Field id={`${rowId}-style`} label={t('props.style')}>
              <Select
                id={`${rowId}-style`}
                value={block.style ?? ''}
                disabled={readOnly}
                options={styleOptions}
                onChange={(v) =>
                  onChange({ ...block, style: v ? (v as (typeof TEXT_STYLES)[number]) : undefined })
                }
              />
            </Field>
            <Field id={`${rowId}-align`} label={t('props.align')}>
              <Select
                id={`${rowId}-align`}
                value={block.align ?? ''}
                disabled={readOnly}
                options={alignOptions}
                onChange={(v) => onChange({ ...block, align: v ? (v as 'start') : undefined })}
              />
            </Field>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <Field id={`${rowId}-len`} label={t('props.labelEn')}>
              <Input
                dir="ltr"
                className="text-start"
                disabled={readOnly}
                value={block.label?.en ?? ''}
                onChange={(e) =>
                  onChange({
                    ...block,
                    label:
                      e.target.value || block.label?.ar
                        ? { en: e.target.value, ar: block.label?.ar ?? '' }
                        : undefined,
                  })
                }
              />
            </Field>
            <Field id={`${rowId}-lar`} label={t('props.labelAr')}>
              <Input
                dir="rtl"
                disabled={readOnly}
                value={block.label?.ar ?? ''}
                onChange={(e) =>
                  onChange({
                    ...block,
                    label:
                      e.target.value || block.label?.en
                        ? { en: block.label?.en ?? '', ar: e.target.value }
                        : undefined,
                  })
                }
              />
            </Field>
          </div>
        </div>
      );
    case 'table': {
      const item = contract.find((f) => f.path === block.source)?.item ?? [];
      const colOptions = [
        { value: '', label: t('props.none') },
        ...item.map((i) => ({ value: i.path, label: `${label(i.label)} (${i.path})` })),
      ];
      const setCol = (i: number, patch: Partial<Column>) =>
        onChange({ ...block, columns: block.columns.map((c, j) => (j === i ? { ...c, ...patch } : c)) });
      return (
        <div className="flex flex-col gap-3">
          <Field id={`${rowId}-source`} label={t('props.source')}>
            <Select
              id={`${rowId}-source`}
              value={block.source}
              disabled={readOnly}
              options={listOptions}
              onChange={(v) => onChange({ ...block, source: v })}
            />
          </Field>
          <p className="text-sm font-bold text-ink">{t('props.columns')}</p>
          {block.columns.map((c, i) => (
            <div key={i} className="flex flex-col gap-2 rounded-control border border-line-soft p-3">
              <div className="grid grid-cols-2 gap-2">
                <Field id={`${rowId}-c${i}f`} label={t('props.columnField')}>
                  <Select
                    id={`${rowId}-c${i}f`}
                    value={c.field}
                    disabled={readOnly}
                    options={colOptions}
                    onChange={(v) => setCol(i, { field: v })}
                  />
                </Field>
                <Field id={`${rowId}-c${i}m`} label={t('props.format')}>
                  <Select
                    id={`${rowId}-c${i}m`}
                    value={c.format}
                    disabled={readOnly}
                    options={fmt}
                    onChange={(v) => setCol(i, { format: v as Column['format'] })}
                  />
                </Field>
                <Field id={`${rowId}-c${i}e`} label={t('props.labelEn')}>
                  <Input
                    dir="ltr"
                    className="text-start"
                    disabled={readOnly}
                    value={c.label.en}
                    onChange={(e) => setCol(i, { label: { ...c.label, en: e.target.value } })}
                  />
                </Field>
                <Field id={`${rowId}-c${i}a`} label={t('props.labelAr')}>
                  <Input
                    dir="rtl"
                    disabled={readOnly}
                    value={c.label.ar}
                    onChange={(e) => setCol(i, { label: { ...c.label, ar: e.target.value } })}
                  />
                </Field>
              </div>
              {!readOnly && block.columns.length > 1 ? (
                <Button
                  variant="ghost"
                  size="sm"
                  className="self-end"
                  onClick={() => onChange({ ...block, columns: block.columns.filter((_x, j) => j !== i) })}
                >
                  <Trash2 aria-hidden="true" />
                  {t('remove')}
                </Button>
              ) : null}
            </div>
          ))}
          {!readOnly ? (
            <Button
              variant="secondary"
              size="sm"
              className="self-start"
              onClick={() =>
                onChange({
                  ...block,
                  columns: [
                    ...block.columns,
                    { field: '', label: { en: 'Column', ar: 'عمود' }, format: 'text' },
                  ],
                })
              }
            >
              <Plus aria-hidden="true" />
              {t('props.addColumn')}
            </Button>
          ) : null}
        </div>
      );
    }
    case 'image':
      return (
        <div className="grid grid-cols-3 gap-3">
          <Field id={`${rowId}-asset`} label={t('props.asset')}>
            <Select
              id={`${rowId}-asset`}
              value={block.asset}
              disabled={readOnly}
              options={opts(ASSETS, 'assets')}
              onChange={(v) => onChange({ ...block, asset: v as (typeof ASSETS)[number] })}
            />
          </Field>
          <Field id={`${rowId}-w`} label={t('props.width')}>
            <Input
              type="number"
              min={5}
              max={120}
              disabled={readOnly}
              value={block.widthMm}
              onChange={(e) => onChange({ ...block, widthMm: Number(e.target.value) })}
            />
          </Field>
          <Field id={`${rowId}-align`} label={t('props.align')}>
            <Select
              id={`${rowId}-align`}
              value={block.align ?? ''}
              disabled={readOnly}
              options={alignOptions}
              onChange={(v) => onChange({ ...block, align: v ? (v as 'start') : undefined })}
            />
          </Field>
        </div>
      );
    case 'brand':
      return (
        <div className="grid grid-cols-2 gap-3">
          <Field id={`${rowId}-part`} label={t('props.part')}>
            <Select
              id={`${rowId}-part`}
              value={block.part}
              disabled={readOnly}
              options={opts(BRAND_PARTS, 'parts')}
              onChange={(v) => onChange({ ...block, part: v as (typeof BRAND_PARTS)[number] })}
            />
          </Field>
          <Field id={`${rowId}-style`} label={t('props.style')}>
            <Select
              id={`${rowId}-style`}
              value={block.style ?? ''}
              disabled={readOnly}
              options={styleOptions}
              onChange={(v) =>
                onChange({ ...block, style: v ? (v as (typeof TEXT_STYLES)[number]) : undefined })
              }
            />
          </Field>
        </div>
      );
    case 'group':
      return (
        <div className="grid grid-cols-3 gap-3">
          <Field id={`${rowId}-layout`} label={t('props.layout')}>
            <Select
              id={`${rowId}-layout`}
              value={block.layout}
              disabled={readOnly}
              options={opts(['columns', 'stack', 'box'], 'layouts')}
              onChange={(v) => onChange({ ...block, layout: v as 'columns' })}
            />
          </Field>
          <Field id={`${rowId}-fill`} label={t('props.fill')}>
            <Select
              id={`${rowId}-fill`}
              value={block.fill ?? 'none'}
              disabled={readOnly}
              options={opts(FILL_TOKENS, 'fills')}
              onChange={(v) => onChange({ ...block, fill: v as (typeof FILL_TOKENS)[number] })}
            />
          </Field>
          {block.layout === 'columns' ? (
            <Field id={`${rowId}-cols`} label={t('props.cols')}>
              <Input
                type="number"
                min={1}
                max={4}
                disabled={readOnly}
                value={block.columns ?? (block.children.length || 1)}
                onChange={(e) => onChange({ ...block, columns: Number(e.target.value) })}
              />
            </Field>
          ) : null}
        </div>
      );
    case 'condition':
      return (
        <div className="grid grid-cols-2 gap-3">
          <Field id={`${rowId}-wf`} label={t('props.field')}>
            <Select
              id={`${rowId}-wf`}
              value={block.when.field}
              disabled={readOnly}
              options={fieldOptions}
              onChange={(v) => onChange({ ...block, when: { ...block.when, field: v } })}
            />
          </Field>
          <Field id={`${rowId}-op`} label={t('props.op')}>
            <Select
              id={`${rowId}-op`}
              value={block.when.op}
              disabled={readOnly}
              options={opts(['exists', 'equals', 'not_equals'], 'ops')}
              onChange={(v) => onChange({ ...block, when: { ...block.when, op: v as 'exists' } })}
            />
          </Field>
          {block.when.op !== 'exists' ? (
            <Field id={`${rowId}-val`} label={t('props.value')}>
              <Input
                dir="ltr"
                className="text-start"
                disabled={readOnly}
                value={block.when.value ?? ''}
                onChange={(e) => onChange({ ...block, when: { ...block.when, value: e.target.value } })}
              />
            </Field>
          ) : null}
          <Field id={`${rowId}-lang`} label={t('props.language')}>
            <Select
              id={`${rowId}-lang`}
              value={block.language ?? ''}
              disabled={readOnly}
              options={[
                { value: '', label: t('props.anyLanguage') },
                { value: 'en', label: t('previewEn') },
                { value: 'ar', label: t('previewAr') },
              ]}
              onChange={(v) => onChange({ ...block, language: v ? (v as 'en') : undefined })}
            />
          </Field>
        </div>
      );
    case 'page_break':
      return null;
  }
}
