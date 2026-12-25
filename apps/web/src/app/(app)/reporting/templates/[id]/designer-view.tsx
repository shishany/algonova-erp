'use client';
import type { Block, StoredModel } from '@algonova/reporting/model';
import {
  addBlock,
  blockAt,
  moveBlock,
  newBlock,
  removeBlock,
  replaceBlock,
  type BlockPath,
} from '@algonova/reporting/blocks';
import {
  Badge,
  Button,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  Field,
  Input,
  PageHeader,
  StatusPill,
  Textarea,
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
  cn,
  useToast,
} from '@algonova/ui';
import { ArrowDown, ArrowUp, Check, CircleAlert, Plus, Trash2 } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DesignerData } from '../../../../../lib/reporting';
import { usePreferences } from '../../../../providers';
import {
  publishTemplateAction,
  returnTemplateAction,
  saveTemplateAction,
  setTemplateActiveAction,
  submitTemplateAction,
} from '../../actions';
import { BlockForm } from './block-form';

const BLOCK_TYPES = ['text', 'field', 'table', 'image', 'brand', 'group', 'condition', 'page_break'] as const;
const same = (a: BlockPath, b: BlockPath | null) =>
  b !== null && a.length === b.length && a.every((x, i) => x === b[i]);

/** Every contract field the model uses (client copy of the engine's walk: the engine itself is server-only). */
function usedFields(blocks: Block[]): Set<string> {
  const out = new Set<string>();
  const walk = (list: Block[]) => {
    for (const b of list) {
      if (b.type === 'field') out.add(b.field);
      else if (b.type === 'table') {
        out.add(b.source);
        for (const c of b.columns) out.add(`${b.source}.${c.field}`);
        for (const f of b.footerRows ?? []) out.add(f.field);
      } else if (b.type === 'group') walk(b.children);
      else if (b.type === 'condition') {
        out.add(b.when.field);
        walk(b.children);
      }
    }
  };
  walk(blocks);
  return out;
}

export function DesignerView({ data }: { data: DesignerData }) {
  const t = useTranslations('reporting');
  const td = useTranslations('reporting.designer');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const router = useRouter();
  const [pending, start] = React.useTransition();

  const status = data.current.status;
  const readOnly = status === 'submitted' || !data.canDesign;
  const [model, setModel] = React.useState<StoredModel>(data.model);
  const [brandId, setBrandId] = React.useState(data.template.brandProfileId ?? '');
  const [selected, setSelected] = React.useState<BlockPath | null>(null);
  const [dirty, setDirty] = React.useState(false);
  const [stamp, setStamp] = React.useState(0);
  const [submitOpen, setSubmitOpen] = React.useState(false);
  const [returnOpen, setReturnOpen] = React.useState(false);
  const [error, setError] = React.useState<string | null>(null);
  const label = (x: { en: string; ar: string }) => (locale === 'ar' ? x.ar : x.en);
  const l = locale === 'ar' ? 'ar' : 'en';

  const used = React.useMemo(() => usedFields(model.blocks), [model.blocks]);
  const change = (next: StoredModel) => {
    setModel(next);
    setDirty(true);
  };
  const setBlocks = (blocks: Block[]) => change({ ...model, blocks });
  const sel = selected ? blockAt(model.blocks, selected) : undefined;

  const failure = (r: { code: string; message: string }) =>
    toast({ title: r.code === 'validation' ? r.message : te(r.code as 'failed'), tone: 'error' });

  function save() {
    start(async () => {
      const r = await saveTemplateAction(
        {
          templateId: data.template.id,
          ...(status === 'draft' ? { version: data.current.rowVersion } : {}),
          model,
          brandProfileId: brandId || null,
        },
        crypto.randomUUID(),
      );
      if (!r.ok) return failure(r);
      toast({ title: td('saved'), tone: 'success' });
      setDirty(false);
      setStamp((s) => s + 1);
      router.refresh();
    });
  }

  function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const effectiveFrom = String(new FormData(e.currentTarget).get('effectiveFrom') ?? '');
    start(async () => {
      const r = await submitTemplateAction(
        { versionId: data.current.id, effectiveFrom },
        crypto.randomUUID(),
      );
      if (!r.ok) return setError(r.code === 'validation' ? r.message : te(r.code as 'failed'));
      toast({ title: td('submitted'), tone: 'success' });
      setSubmitOpen(false);
      router.refresh();
    });
  }

  function publish() {
    start(async () => {
      const r = await publishTemplateAction({ versionId: data.current.id }, crypto.randomUUID());
      if (!r.ok)
        return r.code === 'forbidden' ? toast({ title: td('secondApprover'), tone: 'error' }) : failure(r);
      toast({ title: td('published'), tone: 'success' });
      router.refresh();
    });
  }

  function giveBack(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const note = String(new FormData(e.currentTarget).get('note') ?? '');
    start(async () => {
      const r = await returnTemplateAction({ versionId: data.current.id, note }, crypto.randomUUID());
      if (!r.ok) return failure(r);
      toast({ title: td('returned'), tone: 'success' });
      setReturnOpen(false);
      router.refresh();
    });
  }

  function toggleActive() {
    start(async () => {
      const r = await setTemplateActiveAction(
        { templateId: data.template.id, version: data.template.version, active: !data.template.active },
        crypto.randomUUID(),
      );
      if (!r.ok) return failure(r);
      toast({ title: data.template.active ? td('stopped') : td('use'), tone: 'success' });
      router.refresh();
    });
  }

  const issueText = (i: DesignerData['issues'][number]) => {
    const all = data.contract.flatMap((c) => [c, ...(c.item ?? [])]);
    const field = i.field ? all.find((c) => c.path === i.field) : undefined;
    const name = field ? label(field.label) : (i.field ?? '');
    return td(`issue.${i.code}`, { field: name, block: i.block ?? '', message: i.message });
  };

  const summary = (b: Block): string => {
    switch (b.type) {
      case 'text':
        return label(b.text);
      case 'field':
        return b.field || '—';
      case 'table':
        return `${b.source || '—'} · ${b.columns.length}`;
      case 'image':
        return td(`assets.${b.asset}`);
      case 'brand':
        return td(`parts.${b.part}`);
      case 'group':
        return `${td(`layouts.${b.layout}`)} · ${b.children.length}`;
      case 'condition':
        return `${b.when.field || '—'} · ${b.children.length}`;
      case 'page_break':
        return '';
    }
  };

  function renderTree(blocks: Block[], prefix: BlockPath): React.ReactNode {
    return (
      <ul className="flex flex-col gap-1">
        {blocks.map((b, i) => {
          const path = [...prefix, i];
          const open = same(path, selected);
          return (
            <li key={path.join('.')}>
              <div
                className={cn(
                  'flex items-center gap-2 rounded-control border px-2 py-1.5',
                  open ? 'border-primary bg-primary-soft' : 'border-line-soft bg-card',
                )}
              >
                <button
                  type="button"
                  className="min-w-0 flex-1 text-start text-sm"
                  aria-pressed={open}
                  onClick={() => setSelected(path)}
                >
                  <span className="font-bold text-ink">{td(`blockTypes.${b.type}`)}</span>
                  <span className="ms-2 truncate text-ink-muted">{summary(b)}</span>
                </button>
                {!readOnly ? (
                  <span className="flex shrink-0 gap-0.5">
                    <Button
                      variant="ghost"
                      size="sm"
                      aria-label={td('moveUp')}
                      onClick={() => setBlocks(moveBlock(model.blocks, path, -1))}
                    >
                      <ArrowUp aria-hidden="true" />
                    </Button>
                    <Button
                      variant="ghost"
                      size="sm"
                      aria-label={td('moveDown')}
                      onClick={() => setBlocks(moveBlock(model.blocks, path, 1))}
                    >
                      <ArrowDown aria-hidden="true" />
                    </Button>
                    <Button
                      variant="ghost"
                      size="sm"
                      aria-label={td('remove')}
                      onClick={() => {
                        setBlocks(removeBlock(model.blocks, path));
                        setSelected(null);
                      }}
                    >
                      <Trash2 aria-hidden="true" />
                    </Button>
                  </span>
                ) : null}
              </div>
              {b.type === 'group' || b.type === 'condition' ? (
                <div className="ms-5 mt-1 border-s border-line-soft ps-2">
                  {renderTree(b.children, path)}
                  {!readOnly ? <AddMenu parent={path} /> : null}
                </div>
              ) : null}
            </li>
          );
        })}
      </ul>
    );
  }

  function AddMenu({ parent }: { parent: BlockPath }) {
    return (
      <label className="mt-1 flex items-center gap-2 text-sm text-ink-muted">
        <Plus className="size-4" aria-hidden="true" />
        <span className="sr-only">{parent.length ? td('addInside') : td('addBlock')}</span>
        <select
          className="h-9 rounded-control border border-line bg-card px-2 text-sm text-ink"
          value=""
          aria-label={parent.length ? td('addInside') : td('addBlock')}
          onChange={(e) => {
            if (!e.target.value) return;
            setBlocks(addBlock(model.blocks, parent, newBlock(e.target.value as Block['type'])));
          }}
        >
          <option value="">{parent.length ? td('addInside') : td('addBlock')}</option>
          {BLOCK_TYPES.map((k) => (
            <option key={k} value={k}>
              {td(`blockTypes.${k}`)}
            </option>
          ))}
        </select>
      </label>
    );
  }

  const imageUrl = (lang: string, extra = '') =>
    `/reporting/templates/${data.template.id}/image?lang=${lang}&v=${data.current.id}${extra}&t=${stamp}`;
  const needsApprover = status === 'submitted';
  const own = data.current.status === 'submitted';
  const fields = data.contract;

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={label(data.template.title)}
        description={
          data.template.copiedFrom
            ? td('copiedFrom', { from: data.template.copiedFrom })
            : td('versionLabel', { n: data.current.number })
        }
        actions={
          <div className="flex flex-wrap items-center gap-2">
            <Button variant="ghost" asChild>
              <Link href="/reporting/templates">{td('back')}</Link>
            </Button>
            <StatusPill
              tone={status === 'published' ? 'success' : status === 'submitted' ? 'warning' : 'neutral'}
            >
              {`${td('versionLabel', { n: data.current.number })} · ${t(`status.${status}`)}`}
            </StatusPill>
            {data.canDesign && status !== 'submitted' ? (
              <Button variant="secondary" disabled={pending || !dirty} onClick={save}>
                {td('saveDraft')}
              </Button>
            ) : null}
            {data.canDesign && status === 'draft' ? (
              <Button
                disabled={pending || dirty || data.issues.length > 0}
                onClick={() => {
                  setError(null);
                  setSubmitOpen(true);
                }}
              >
                {td('submit')}
              </Button>
            ) : null}
            {own && data.canPublish ? (
              <>
                <Button variant="secondary" disabled={pending} onClick={() => setReturnOpen(true)}>
                  {td('returnBack')}
                </Button>
                <Button disabled={pending} onClick={publish}>
                  {td('publish')}
                </Button>
              </>
            ) : null}
          </div>
        }
      />

      {status === 'published' ? <p className="text-sm text-ink-muted">{td('newDraft')}</p> : null}
      {needsApprover ? <p className="text-sm text-ink-muted">{td('waiting')}</p> : null}
      {data.current.reviewNote && status === 'draft' ? (
        <p className="text-sm text-warning">{td('reviewNote', { note: data.current.reviewNote })}</p>
      ) : null}

      <Tabs defaultValue="design">
        <TabsList>
          <TabsTrigger value="design">{td('blocks')}</TabsTrigger>
          <TabsTrigger value="review">{td('changes')}</TabsTrigger>
          <TabsTrigger value="history">{td('history')}</TabsTrigger>
        </TabsList>

        <TabsContent value="design">
          <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_minmax(0,1fr)]">
            <div className="flex flex-col gap-6">
              <Card>
                <CardHeader>
                  <CardTitle>{td('blocks')}</CardTitle>
                </CardHeader>
                <CardContent className="flex flex-col gap-2">
                  {model.blocks.length === 0 ? (
                    <CardDescription>{td('noBlocks')}</CardDescription>
                  ) : (
                    renderTree(model.blocks, [])
                  )}
                  {!readOnly ? <AddMenu parent={[]} /> : null}
                </CardContent>
              </Card>
              <Card>
                <CardHeader>
                  <CardTitle>{td('editing')}</CardTitle>
                </CardHeader>
                <CardContent>
                  {sel && selected ? (
                    <BlockForm
                      block={sel}
                      contract={fields}
                      locale={l}
                      readOnly={readOnly}
                      onChange={(b) => setBlocks(replaceBlock(model.blocks, selected, b))}
                    />
                  ) : (
                    <CardDescription>{td('selectBlock')}</CardDescription>
                  )}
                </CardContent>
              </Card>
              <Card>
                <CardHeader>
                  <CardTitle>{td('pageSetup')}</CardTitle>
                </CardHeader>
                <CardContent className="grid gap-3 sm:grid-cols-2">
                  <Field id="pg-title-en" label={`${td('title')} (EN)`}>
                    <Input
                      dir="ltr"
                      className="text-start"
                      disabled={readOnly}
                      value={model.title.en}
                      onChange={(e) => change({ ...model, title: { ...model.title, en: e.target.value } })}
                    />
                  </Field>
                  <Field id="pg-title-ar" label={`${td('title')} (AR)`}>
                    <Input
                      dir="rtl"
                      disabled={readOnly}
                      value={model.title.ar}
                      onChange={(e) => change({ ...model, title: { ...model.title, ar: e.target.value } })}
                    />
                  </Field>
                  <Field id="pg-size" label={td('size')}>
                    <select
                      id="pg-size"
                      className="h-10 w-full rounded-control border border-line bg-card px-3"
                      disabled={readOnly}
                      value={model.page.size}
                      onChange={(e) =>
                        change({ ...model, page: { ...model.page, size: e.target.value as 'A4' } })
                      }
                    >
                      <option value="A4">{'A4'}</option>
                      <option value="A5">{'A5'}</option>
                    </select>
                  </Field>
                  <Field id="pg-orient" label={td('orientation')}>
                    <select
                      id="pg-orient"
                      className="h-10 w-full rounded-control border border-line bg-card px-3"
                      disabled={readOnly}
                      value={model.page.orientation}
                      onChange={(e) =>
                        change({
                          ...model,
                          page: { ...model.page, orientation: e.target.value as 'portrait' },
                        })
                      }
                    >
                      <option value="portrait">{td('portrait')}</option>
                      <option value="landscape">{td('landscape')}</option>
                    </select>
                  </Field>
                  <Field id="pg-margin" label={td('margin')}>
                    <Input
                      type="number"
                      min={5}
                      max={40}
                      disabled={readOnly}
                      value={model.page.marginMm}
                      onChange={(e) =>
                        change({ ...model, page: { ...model.page, marginMm: Number(e.target.value) } })
                      }
                    />
                  </Field>
                  <Field id="pg-brand" label={td('brand')}>
                    <select
                      id="pg-brand"
                      className="h-10 w-full rounded-control border border-line bg-card px-3"
                      disabled={readOnly}
                      value={brandId}
                      onChange={(e) => {
                        setBrandId(e.target.value);
                        setDirty(true);
                      }}
                    >
                      <option value="">{td('noBrand')}</option>
                      {data.brands.map((b) => (
                        <option key={b.id} value={b.id}>
                          {locale === 'ar' ? b.nameAr : b.nameEn}
                        </option>
                      ))}
                    </select>
                  </Field>
                  <Field id="pg-foot-en" label={td('footerEn')}>
                    <Input
                      dir="ltr"
                      className="text-start"
                      disabled={readOnly}
                      value={model.footer?.en ?? ''}
                      onChange={(e) =>
                        change({
                          ...model,
                          footer:
                            e.target.value || model.footer?.ar
                              ? { en: e.target.value, ar: model.footer?.ar ?? '' }
                              : undefined,
                        })
                      }
                    />
                  </Field>
                  <Field id="pg-foot-ar" label={td('footerAr')}>
                    <Input
                      dir="rtl"
                      disabled={readOnly}
                      value={model.footer?.ar ?? ''}
                      onChange={(e) =>
                        change({
                          ...model,
                          footer:
                            e.target.value || model.footer?.en
                              ? { en: model.footer?.en ?? '', ar: e.target.value }
                              : undefined,
                        })
                      }
                    />
                  </Field>
                </CardContent>
              </Card>
            </div>

            <div className="flex flex-col gap-6">
              <Card>
                <CardHeader>
                  <CardTitle>{td('checks')}</CardTitle>
                  <CardDescription>
                    {dirty
                      ? td('saveDraft')
                      : data.issues.length === 0
                        ? td('checksOk')
                        : td('checksFail', { count: data.issues.length })}
                  </CardDescription>
                </CardHeader>
                <CardContent>
                  {!dirty && data.issues.length > 0 ? (
                    <ul className="flex flex-col gap-1.5 text-sm">
                      {data.issues.map((i, k) => (
                        <li key={k} className="flex items-start gap-2 text-danger">
                          <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden="true" />
                          <span>{issueText(i)}</span>
                        </li>
                      ))}
                    </ul>
                  ) : null}
                </CardContent>
              </Card>
              <Card>
                <CardHeader>
                  <CardTitle>{td('fields')}</CardTitle>
                  <CardDescription>{td('fieldsText')}</CardDescription>
                </CardHeader>
                <CardContent>
                  <ul className="flex flex-col gap-1 text-sm">
                    {fields.map((f) => (
                      <li key={f.path} className="flex items-center justify-between gap-2">
                        <span>
                          {label(f.label)} <bdi className="font-latin text-ink-muted">{f.path}</bdi>
                        </span>
                        <span className="flex items-center gap-1.5">
                          {f.requiredByLaw ? <Badge tone="accent">{td('requiredByLaw')}</Badge> : null}
                          {used.has(f.path) ? (
                            <span className="flex items-center gap-1 text-success">
                              <Check className="size-4" aria-hidden="true" />
                              {td('placed')}
                            </span>
                          ) : (
                            <span className="text-ink-muted">{td('notPlaced')}</span>
                          )}
                        </span>
                      </li>
                    ))}
                  </ul>
                </CardContent>
              </Card>
              <Card>
                <CardHeader>
                  <CardTitle>{td('preview')}</CardTitle>
                  <CardDescription>{td('previewText')}</CardDescription>
                </CardHeader>
                <CardContent>
                  <Tabs defaultValue="en">
                    <TabsList>
                      <TabsTrigger value="en">{td('previewEn')}</TabsTrigger>
                      <TabsTrigger value="ar">{td('previewAr')}</TabsTrigger>
                      <TabsTrigger value="both">{td('previewBoth')}</TabsTrigger>
                    </TabsList>
                    {(['en', 'ar', 'both'] as const).map((lang) => (
                      <TabsContent key={lang} value={lang}>
                        {/* The page image is drawn on the server from sample data, so it carries the page's own direction. */}
                        {/* eslint-disable-next-line @next/next/no-img-element */}
                        <img
                          src={imageUrl(lang)}
                          alt={`${td('preview')} — ${td(lang === 'en' ? 'previewEn' : lang === 'ar' ? 'previewAr' : 'previewBoth')}`}
                          className="w-full rounded-control border border-line"
                        />
                      </TabsContent>
                    ))}
                  </Tabs>
                </CardContent>
              </Card>
            </div>
          </div>
        </TabsContent>

        <TabsContent value="review">
          <Card>
            <CardHeader>
              <CardTitle>{td('changes')}</CardTitle>
              <CardDescription>
                {data.current.against
                  ? td('against', {
                      what:
                        data.current.against === 'delivered' ? td('againstDelivered') : data.current.against,
                    })
                  : ''}
              </CardDescription>
            </CardHeader>
            <CardContent className="flex flex-col gap-4">
              {data.current.changes === null ? (
                <CardDescription>{td('noChanges')}</CardDescription>
              ) : data.current.changes.length === 0 ? (
                <CardDescription>{td('noChanges')}</CardDescription>
              ) : (
                <ul className="flex flex-col gap-1 text-sm">
                  {data.current.changes.map((c) => (
                    <li key={c.path}>
                      <bdi className="font-latin">{c.path}</bdi> · {td(`blockTypes.${c.blockType as 'text'}`)}{' '}
                      · {td(`changeKinds.${c.change}`)}
                    </li>
                  ))}
                </ul>
              )}
              {data.current.changes !== null ? (
                <>
                  <h3 className="text-md font-bold text-ink">{td('visual')}</h3>
                  <div className="grid gap-3 md:grid-cols-3">
                    {(['old', 'page', 'diff'] as const).map((mode) => (
                      <figure key={mode} className="flex flex-col gap-1">
                        <figcaption className="text-sm text-ink-muted">
                          {mode === 'old'
                            ? td('oldPage')
                            : mode === 'page'
                              ? td('newPage')
                              : td('difference')}
                        </figcaption>
                        {/* eslint-disable-next-line @next/next/no-img-element */}
                        <img
                          src={imageUrl(
                            l,
                            `&mode=${mode}&against=${data.current.against && data.current.against !== 'delivered' ? (data.versions.find((v) => `${data.template.code}@${v.number}` === data.current.against)?.id ?? 'delivered') : 'delivered'}`,
                          )}
                          alt={
                            mode === 'old'
                              ? td('oldPage')
                              : mode === 'page'
                                ? td('newPage')
                                : td('difference')
                          }
                          className="w-full rounded-control border border-line"
                        />
                      </figure>
                    ))}
                  </div>
                </>
              ) : null}
            </CardContent>
          </Card>
        </TabsContent>

        <TabsContent value="history">
          <Card>
            <CardHeader>
              <CardTitle>{td('history')}</CardTitle>
            </CardHeader>
            <CardContent className="flex flex-col gap-3">
              <ul className="flex flex-col gap-1.5 text-sm">
                {data.versions.map((v) => (
                  <li key={v.id} className="flex flex-wrap items-center gap-2">
                    <bdi className="font-latin font-bold">{`v${v.number}`}</bdi>
                    <StatusPill
                      tone={
                        v.status === 'published'
                          ? 'success'
                          : v.status === 'submitted'
                            ? 'warning'
                            : 'neutral'
                      }
                    >
                      {t(`status.${v.status}`)}
                    </StatusPill>
                    {v.effectiveFrom ? (
                      <span className="text-ink-muted">
                        {td('effectiveFrom')}: <bdi className="font-latin">{v.effectiveFrom}</bdi>
                      </span>
                    ) : null}
                  </li>
                ))}
              </ul>
              {data.canDesign ? (
                <Button variant="ghost" className="self-start" disabled={pending} onClick={toggleActive}>
                  {data.template.active ? td('stop') : td('use')}
                </Button>
              ) : null}
            </CardContent>
          </Card>
        </TabsContent>
      </Tabs>

      <Dialog open={submitOpen} onOpenChange={setSubmitOpen}>
        <DialogContent closeLabel={tc('close')}>
          <DialogHeader>
            <DialogTitle>{td('submitTitle')}</DialogTitle>
            <DialogDescription>{td('submitText')}</DialogDescription>
          </DialogHeader>
          <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
            <Field
              id="eff"
              label={td('effectiveFrom')}
              hint={td('effectiveHint')}
              error={error ?? undefined}
              required
            >
              <Input type="date" name="effectiveFrom" required dir="ltr" className="text-start" />
            </Field>
            <DialogFooter>
              <Button variant="ghost" onClick={() => setSubmitOpen(false)}>
                {tc('cancel')}
              </Button>
              <Button type="submit" disabled={pending}>
                {td('submit')}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <Dialog open={returnOpen} onOpenChange={setReturnOpen}>
        <DialogContent closeLabel={tc('close')}>
          <DialogHeader>
            <DialogTitle>{td('returnBack')}</DialogTitle>
          </DialogHeader>
          <form onSubmit={giveBack} className="flex flex-col gap-4" noValidate>
            <Field id="note" label={td('returnNote')} required>
              <Textarea name="note" required />
            </Field>
            <DialogFooter>
              <Button type="submit" disabled={pending}>
                {td('returnBack')}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  );
}
