'use client';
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
  useToast,
} from '@algonova/ui';
import { Plus, Trash2 } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { BrandRow } from '../../../../lib/reporting';
import { usePreferences } from '../../../providers';
import { saveBrandAction, setBrandActiveAction, uploadBrandAssetAction } from '../actions';

const TOKENS = ['ink', 'ink-muted', 'primary', 'navy', 'accent'] as const;
const KINDS = ['logo', 'logo_white', 'mark', 'stamp', 'signature'] as const;
type Kind = (typeof KINDS)[number];
type Line = { en: string; ar: string };
const selectCls = 'h-10 w-full rounded-control border border-line bg-card px-3 text-base text-ink';

export function BrandView({ profiles }: { profiles: BrandRow[] }) {
  const t = useTranslations('reporting.brand');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const router = useRouter();
  const [editing, setEditing] = React.useState<BrandRow | 'new' | null>(null);
  const [pending, start] = React.useTransition();

  function toggle(p: BrandRow) {
    start(async () => {
      const r = await setBrandActiveAction(
        { id: p.id, version: p.version, active: !p.active },
        crypto.randomUUID(),
      );
      if (!r.ok) return toast({ title: te(r.code as 'failed'), tone: 'error' });
      router.refresh();
    });
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('description')}
        actions={
          <Button onClick={() => setEditing('new')}>
            <Plus aria-hidden="true" />
            {t('add')}
          </Button>
        }
      />
      {profiles.length === 0 ? (
        <Card>
          <CardContent className="pt-5">
            <CardDescription>{t('empty')}</CardDescription>
          </CardContent>
        </Card>
      ) : (
        <div className="grid gap-4 md:grid-cols-2">
          {profiles.map((p) => (
            <Card key={p.id}>
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  {locale === 'ar' ? p.nameAr : p.nameEn}
                  <Badge tone="outline">
                    <bdi className="font-latin">{p.code}</bdi>
                  </Badge>
                  {!p.active ? <StatusPill tone="neutral">{t('stop')}</StatusPill> : null}
                </CardTitle>
                <CardDescription>
                  {t('accent')}: {t(`tokens.${p.accent}`)} · {t('text')}: {t(`tokens.${p.text}`)}
                </CardDescription>
              </CardHeader>
              <CardContent className="flex flex-col gap-3">
                <div className="flex flex-wrap gap-3">
                  {KINDS.map((k) =>
                    p.assets[k] ? (
                      <figure key={k} className="flex flex-col items-center gap-1 text-xs text-ink-muted">
                        {/* eslint-disable-next-line @next/next/no-img-element */}
                        <img
                          src={`/reporting/brand/image/${p.assets[k]}`}
                          alt={t(`assets.${k}`)}
                          className="h-12 w-auto rounded-control border border-line bg-card p-1"
                        />
                        <figcaption>{t(`assets.${k}`)}</figcaption>
                      </figure>
                    ) : null,
                  )}
                </div>
                <div className="flex gap-2">
                  <Button variant="secondary" size="sm" onClick={() => setEditing(p)}>
                    {t('edit')}
                  </Button>
                  <Button variant="ghost" size="sm" disabled={pending} onClick={() => toggle(p)}>
                    {p.active ? t('stop') : t('use')}
                  </Button>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
      {editing ? (
        <ProfileDialog
          key={editing === 'new' ? 'new' : editing.id}
          profile={editing === 'new' ? null : editing}
          onClose={() => setEditing(null)}
        />
      ) : null}
    </div>
  );
}

function Lines({ label, lines, onChange }: { label: string; lines: Line[]; onChange: (l: Line[]) => void }) {
  const t = useTranslations('reporting.brand');
  return (
    <fieldset className="flex flex-col gap-2">
      <legend className="text-sm font-bold text-ink">{label}</legend>
      {lines.map((ln, i) => (
        <div key={i} className="grid grid-cols-[1fr_1fr_auto] items-end gap-2">
          <Field id={`${label}-${i}-en`} label={t('lineEn')}>
            <Input
              dir="ltr"
              className="text-start"
              value={ln.en}
              onChange={(e) => onChange(lines.map((x, j) => (j === i ? { ...x, en: e.target.value } : x)))}
            />
          </Field>
          <Field id={`${label}-${i}-ar`} label={t('lineAr')}>
            <Input
              dir="rtl"
              value={ln.ar}
              onChange={(e) => onChange(lines.map((x, j) => (j === i ? { ...x, ar: e.target.value } : x)))}
            />
          </Field>
          <Button
            variant="ghost"
            size="sm"
            aria-label={t('removeLine')}
            onClick={() => onChange(lines.filter((_x, j) => j !== i))}
          >
            <Trash2 aria-hidden="true" />
          </Button>
        </div>
      ))}
      {lines.length < 8 ? (
        <Button
          variant="secondary"
          size="sm"
          className="self-start"
          onClick={() => onChange([...lines, { en: '', ar: '' }])}
        >
          <Plus aria-hidden="true" />
          {t('addLine')}
        </Button>
      ) : null}
    </fieldset>
  );
}

function ProfileDialog({ profile, onClose }: { profile: BrandRow | null; onClose: () => void }) {
  const t = useTranslations('reporting.brand');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { toast } = useToast();
  const router = useRouter();
  const [pending, start] = React.useTransition();
  const [error, setError] = React.useState<string | null>(null);
  const [legal, setLegal] = React.useState<Line[]>(profile?.legal ?? []);
  const [bank, setBank] = React.useState<Line[]>(profile?.bank ?? []);
  const [assets, setAssets] = React.useState<Partial<Record<Kind, string>>>(profile?.assets ?? {});
  const key = React.useMemo(() => crypto.randomUUID(), []);

  async function upload(kind: Kind, file: File | undefined) {
    if (!file) return;
    const buf = new Uint8Array(await file.arrayBuffer());
    let bin = '';
    for (const b of buf) bin += String.fromCharCode(b);
    const r = await uploadBrandAssetAction(
      { kind, name: file.name, contentBase64: btoa(bin) },
      crypto.randomUUID(),
    );
    if (!r.ok) return setError(r.code === 'validation' ? r.message : te(r.code as 'failed'));
    setAssets((a) => ({ ...a, [kind]: (r.data as { id: string }).id }));
    toast({ title: t('uploaded'), tone: 'success' });
  }

  function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const s = (n: string) => String(f.get(n) ?? '').trim();
    start(async () => {
      const r = await saveBrandAction(
        {
          ...(profile ? { id: profile.id, version: profile.version } : {}),
          code: s('code'),
          nameEn: s('nameEn'),
          nameAr: s('nameAr'),
          accent: s('accent'),
          text: s('text'),
          footerEn: s('footerEn') || undefined,
          footerAr: s('footerAr') || undefined,
          legal: legal.filter((l) => l.en.trim() && l.ar.trim()),
          bank: bank.filter((l) => l.en.trim() && l.ar.trim()),
          assets: Object.fromEntries(KINDS.map((k) => [k, assets[k] ?? null])),
        },
        key,
      );
      if (!r.ok) return setError(r.code === 'validation' ? r.message : te(r.code as 'failed'));
      toast({ title: t('saved'), tone: 'success' });
      onClose();
      router.refresh();
    });
  }

  return (
    <Dialog open onOpenChange={(o) => (!o ? onClose() : undefined)}>
      <DialogContent closeLabel={tc('close')} className="max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>{profile ? t('edit') : t('add')}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
          <div className="grid gap-3 sm:grid-cols-3">
            <Field id="b-code" label={t('code')} hint={t('codeHint')} required>
              <Input
                name="code"
                required
                dir="ltr"
                className="text-start"
                defaultValue={profile?.code}
                readOnly={profile !== null}
              />
            </Field>
            <Field id="b-en" label={t('nameEn')} required>
              <Input name="nameEn" required dir="ltr" className="text-start" defaultValue={profile?.nameEn} />
            </Field>
            <Field id="b-ar" label={t('nameAr')} required>
              <Input name="nameAr" required dir="rtl" defaultValue={profile?.nameAr} />
            </Field>
            <Field id="b-accent" label={t('accent')}>
              <select
                id="b-accent"
                name="accent"
                className={selectCls}
                defaultValue={profile?.accent ?? 'primary'}
              >
                {TOKENS.map((k) => (
                  <option key={k} value={k}>
                    {t(`tokens.${k}`)}
                  </option>
                ))}
              </select>
            </Field>
            <Field id="b-text" label={t('text')}>
              <select id="b-text" name="text" className={selectCls} defaultValue={profile?.text ?? 'ink'}>
                {TOKENS.map((k) => (
                  <option key={k} value={k}>
                    {t(`tokens.${k}`)}
                  </option>
                ))}
              </select>
            </Field>
          </div>
          <div className="grid gap-3 sm:grid-cols-2">
            <Field id="b-fen" label={t('footerEn')}>
              <Input name="footerEn" dir="ltr" className="text-start" defaultValue={profile?.footerEn} />
            </Field>
            <Field id="b-far" label={t('footerAr')}>
              <Input name="footerAr" dir="rtl" defaultValue={profile?.footerAr} />
            </Field>
          </div>
          <Lines label={t('legal')} lines={legal} onChange={setLegal} />
          <Lines label={t('bank')} lines={bank} onChange={setBank} />
          <fieldset className="flex flex-col gap-2">
            <legend className="text-sm font-bold text-ink">{t('images')}</legend>
            <p className="text-sm text-ink-muted">{t('imagesText')}</p>
            <div className="grid gap-3 sm:grid-cols-2">
              {KINDS.map((k) => (
                <div key={k} className="flex items-center gap-3">
                  {assets[k] ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img
                      src={`/reporting/brand/image/${assets[k]}`}
                      alt={t('current')}
                      className="h-10 w-auto rounded-control border border-line p-0.5"
                    />
                  ) : (
                    <span className="text-xs text-ink-muted">{t('none')}</span>
                  )}
                  <Field id={`b-img-${k}`} label={t(`assets.${k}`)}>
                    <Input
                      type="file"
                      accept="image/png,image/jpeg"
                      onChange={(e) => void upload(k, e.target.files?.[0])}
                    />
                  </Field>
                </div>
              ))}
            </div>
          </fieldset>
          {error ? (
            <p role="alert" className="text-sm text-danger">
              {error}
            </p>
          ) : null}
          <DialogFooter>
            <Button variant="ghost" onClick={onClose}>
              {tc('cancel')}
            </Button>
            <Button type="submit" disabled={pending}>
              {tc('save')}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
