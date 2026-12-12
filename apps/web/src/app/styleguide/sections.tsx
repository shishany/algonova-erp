'use client';
import { type Locale } from '@algonova/i18n/config';
import {
  type Currency,
  formatDate,
  formatDateTime,
  formatHijri,
  formatMoney,
  formatNumber,
  formatPct,
  formatQuantity,
} from '@algonova/i18n/format';
import {
  Badge,
  Breadcrumb,
  Button,
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
  checkPairs,
  Checkbox,
  type DataTableColumn,
  DataTable,
  DatePicker,
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  Drawer,
  DrawerContent,
  DrawerDescription,
  DrawerTitle,
  DrawerTrigger,
  EmptyState,
  Field,
  Input,
  KpiCard,
  SplitCreateButton,
  Label,
  Logo,
  PageHeader,
  radius,
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
  StatusPill,
  type StatusTone,
  spacing,
  Switch,
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
  Textarea,
  typeScale,
  useToast,
} from '@algonova/ui';
import { Download, FileText, Plus, Receipt, Users, Wallet } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { usePreferences } from '../providers';

function Section({ id, title, children }: { id: string; title: string; children: React.ReactNode }) {
  return (
    <section aria-labelledby={id} className="flex flex-col gap-4">
      <h2 id={id} className="border-b border-line pb-2 text-xl font-bold text-ink">
        {title}
      </h2>
      {children}
    </section>
  );
}

function Sub({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-3">
      <h3 className="text-sm font-semibold uppercase tracking-wide text-ink-muted">{title}</h3>
      {children}
    </div>
  );
}

/** A segmented control for the preview settings (radio group, keyboard accessible). */
function Segmented<T extends string>({
  label,
  value,
  options,
  onChange,
}: {
  label: string;
  value: T;
  options: { value: T; label: string; lang?: string }[];
  onChange: (v: T) => void;
}) {
  return (
    <div role="radiogroup" aria-label={label} className="flex flex-col gap-1">
      <span className="text-xs font-semibold text-ink-muted">{label}</span>
      <div className="inline-flex rounded-control border border-line-control bg-card p-0.5">
        {options.map((o) => (
          <button
            key={o.value}
            type="button"
            role="radio"
            aria-checked={value === o.value}
            lang={o.lang}
            onClick={() => onChange(o.value)}
            className={
              value === o.value
                ? 'rounded-sm bg-primary px-3 py-1.5 text-sm font-semibold text-primary-fg'
                : 'rounded-sm px-3 py-1.5 text-sm text-ink-2 hover:bg-hover'
            }
          >
            {o.label}
          </button>
        ))}
      </div>
    </div>
  );
}

function Swatch({ token, name, fg }: { token: string; name: string; fg?: string }) {
  return (
    <div className="flex flex-col overflow-hidden rounded-control border border-line bg-card">
      <div
        className="flex h-16 items-end p-2 text-sm font-semibold"
        style={{ background: `var(--${token})`, color: fg ? `var(--${fg})` : undefined }}
      >
        {fg ? <span aria-hidden="true">{'Aa'}</span> : null}
      </div>
      <div className="flex flex-col gap-0.5 p-2">
        <span className="text-sm font-semibold text-ink">{name}</span>
        <code className="num text-start text-xs text-ink-muted">{`--${token}`}</code>
      </div>
    </div>
  );
}

interface Invoice {
  id: string;
  customer: string;
  branch: string;
  date: string;
  amount: string;
  currency: Currency;
  status: 'draft' | 'pending' | 'approved' | 'posted' | 'overdue';
}

const statusTone: Record<Invoice['status'], StatusTone> = {
  draft: 'neutral',
  pending: 'warning',
  approved: 'info',
  posted: 'success',
  overdue: 'danger',
};

export function StyleguideSections() {
  const t = useTranslations('styleguide');
  const tc = useTranslations('common');
  const { locale, setLocale, dir, setDir, theme, setTheme } = usePreferences();
  const { toast } = useToast();
  const [date, setDate] = React.useState('2026-12-08');
  const [currency, setCurrency] = React.useState<Currency>('SAR');
  const [checked, setChecked] = React.useState(true);
  const [active, setActive] = React.useState(true);
  const [motionKey, setMotionKey] = React.useState(0);
  const f = { locale };

  const invoices: Invoice[] = [
    {
      id: 'INV-2026-0142',
      customer: t('table.customers.c1'),
      branch: t('table.branches.riyadh'),
      date: '2026-12-01',
      amount: '125000.00',
      currency: 'SAR',
      status: 'pending',
    },
    {
      id: 'INV-2026-0141',
      customer: t('table.customers.c2'),
      branch: t('table.branches.amman'),
      date: '2026-11-28',
      amount: '8450.750',
      currency: 'JOD',
      status: 'posted',
    },
    {
      id: 'INV-2026-0140',
      customer: t('table.customers.c3'),
      branch: t('table.branches.muscat'),
      date: '2026-11-25',
      amount: '3120.500',
      currency: 'OMR',
      status: 'approved',
    },
    {
      id: 'INV-2026-0139',
      customer: t('table.customers.c4'),
      branch: t('table.branches.jeddah'),
      date: '2026-11-19',
      amount: '46980.25',
      currency: 'SAR',
      status: 'overdue',
    },
    {
      id: 'INV-2026-0138',
      customer: t('table.customers.c5'),
      branch: t('table.branches.riyadh'),
      date: '2026-11-12',
      amount: '1250000.00',
      currency: 'SAR',
      status: 'posted',
    },
    {
      id: 'INV-2026-0137',
      customer: t('table.customers.c6'),
      branch: t('table.branches.riyadh'),
      date: '2026-11-03',
      amount: '980.00',
      currency: 'SAR',
      status: 'draft',
    },
  ];

  const columns: DataTableColumn<Invoice>[] = [
    {
      id: 'number',
      header: t('table.number'),
      hideable: false,
      cell: (r) => <span className="num font-semibold">{r.id}</span>,
      sortValue: (r) => r.id,
      filterValue: (r) => r.id,
    },
    {
      id: 'customer',
      header: t('table.customer'),
      cell: (r) => r.customer,
      sortValue: (r) => r.customer,
      filterValue: (r) => r.customer,
    },
    {
      id: 'branch',
      header: t('table.branch'),
      defaultHidden: true,
      cell: (r) => r.branch,
      sortValue: (r) => r.branch,
    },
    { id: 'date', header: t('table.date'), cell: (r) => formatDate(r.date, f), sortValue: (r) => r.date },
    {
      id: 'amount',
      header: t('table.amount'),
      numeric: true,
      cell: (r) => formatMoney({ amount: r.amount, currency: r.currency }, f),
      sortValue: (r) => r.amount,
    },
    {
      id: 'status',
      header: t('table.status'),
      cell: (r) => <StatusPill tone={statusTone[r.status]}>{t(`display.${r.status}`)}</StatusPill>,
      sortValue: (r) => r.status,
    },
  ];

  const sample = '2026-12-08T14:05:00+03:00';
  const formatterRows: [string, string, string][] = [
    [t('formatters.money'), 'SAR 1234567.5', formatMoney({ amount: '1234567.5', currency: 'SAR' }, f)],
    [t('formatters.money'), 'JOD 8450.75', formatMoney({ amount: '8450.75', currency: 'JOD' }, f)],
    [t('formatters.money'), 'OMR -3120.5', formatMoney({ amount: '-3120.5', currency: 'OMR' }, f)],
    [
      t('formatters.compact'),
      'SAR 12400000',
      formatMoney({ amount: '12400000', currency: 'SAR' }, { ...f, compact: true }),
    ],
    [t('formatters.number'), '1234.567', formatNumber('1234.567', f)],
    [t('formatters.quantity'), '42.500 (3)', formatQuantity('42.5', { ...f, decimals: 3 })],
    [t('formatters.percent'), '0.15', formatPct('0.15', { ...f, decimals: 0 })],
    [t('formatters.date'), '2026-12-08', formatDate('2026-12-08', f)],
    [t('formatters.dateFull'), '2026-12-08', formatDate('2026-12-08', { ...f, style: 'full' })],
    [t('formatters.hijri'), '2026-12-08', formatHijri('2026-12-08', f)],
    [t('formatters.dateTime'), sample, formatDateTime(sample, f)],
    [
      t('formatters.arabicDigits'),
      'SAR 1234567.5',
      formatMoney({ amount: '1234567.5', currency: 'SAR' }, { ...f, digits: 'arab' }),
    ],
  ];

  return (
    <div className="mx-auto flex max-w-6xl flex-col gap-10">
      <PageHeader
        title={t('title')}
        description={t('description')}
        breadcrumb={
          <Breadcrumb
            label={t('breadcrumb')}
            items={[
              { label: t('crumbs.home'), href: '#' },
              { label: t('crumbs.platform'), href: '#' },
              { label: t('crumbs.styleguide') },
            ]}
          />
        }
        actions={
          <Button variant="secondary">
            <Download aria-hidden="true" />
            {tc('export')}
          </Button>
        }
      />

      <Card className="flex flex-wrap items-end gap-6 p-4" role="group" aria-label={t('controls.label')}>
        <Segmented<Locale>
          label={t('controls.language')}
          value={locale}
          onChange={setLocale}
          options={[
            { value: 'en', label: tc('languages.en'), lang: 'en' },
            { value: 'ar', label: tc('languages.ar'), lang: 'ar' },
          ]}
        />
        <Segmented
          label={t('controls.direction')}
          value={dir}
          onChange={setDir}
          options={[
            { value: 'ltr', label: t('controls.ltr') },
            { value: 'rtl', label: t('controls.rtl') },
          ]}
        />
        <Segmented
          label={t('controls.theme')}
          value={theme}
          onChange={setTheme}
          options={[
            { value: 'light', label: t('controls.light') },
            { value: 'dark', label: t('controls.dark') },
          ]}
        />
      </Card>

      <Section id="brand" title={t('sections.brand')}>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <Card className="flex flex-col items-center justify-center gap-3 p-6">
            <Logo height={36} />
            <span className="text-sm text-ink-muted">{t('brand.logo')}</span>
          </Card>
          <div className="flex flex-col items-center justify-center gap-3 rounded-card bg-sidebar p-6">
            <Logo tone="white" height={36} />
            <span className="text-sm text-sidebar-muted">{t('brand.logoWhite')}</span>
          </div>
          <Card className="flex flex-col items-center justify-center gap-3 p-6">
            <Logo markOnly height={48} />
            <span className="text-sm text-ink-muted">{t('brand.mark')}</span>
          </Card>
          <Card className="flex flex-col items-center justify-center gap-3 p-6">
            <Logo height={28} product={tc('product')} />
            <span className="text-sm text-ink-muted">{t('brand.withProduct')}</span>
          </Card>
        </div>
      </Section>

      <Section id="colours" title={t('sections.colours')}>
        <Sub title={t('colours.brand')}>
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">
            <Swatch token="brand-ocean" name={t('colours.ocean')} fg="on-primary" />
            <Swatch token="brand-navy" name={t('colours.navy')} fg="on-navy" />
            <Swatch token="brand-sky" name={t('colours.sky')} fg="on-sky" />
            <Swatch token="brand-gold" name={t('colours.gold')} fg="on-gold" />
            <Swatch token="brand-charcoal" name={t('colours.charcoal')} fg="on-charcoal" />
          </div>
        </Sub>
        <Sub title={t('colours.semantic')}>
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">
            {(
              [
                ['primary', 'on-primary'],
                ['primary-tint', 'primary-strong'],
                ['surface-page', 'text-primary'],
                ['surface-card', 'text-primary'],
                ['surface-subtle', 'text-muted'],
                ['surface-sidebar', 'text-on-sidebar'],
                ['surface-toast', 'text-on-toast'],
                ['line', undefined],
                ['line-control', undefined],
                ['link', undefined],
                ['text-secondary', undefined],
                ['text-muted', undefined],
              ] as const
            ).map(([token, fg]) => (
              <Swatch key={token} token={token} name={token} fg={fg} />
            ))}
          </div>
        </Sub>
        <Sub title={t('colours.status')}>
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">
            {(['success', 'warning', 'danger', 'info', 'neutral'] as const).map((s) => (
              <Swatch key={s} token={`${s}-bg`} name={s} fg={s} />
            ))}
          </div>
        </Sub>
        <Sub title={t('colours.neutral')}>
          <div className="grid grid-cols-6 overflow-hidden rounded-control border border-line sm:grid-cols-11">
            {(['0', '50', '100', '200', '300', '400', '500', '600', '700', '800', '900'] as const).map(
              (step) => (
                <div key={step} className="flex flex-col">
                  <div className="h-12" style={{ background: `var(--neutral-${step})` }} />
                  <span className="num bg-card p-1 text-center text-xs text-ink-muted">{step}</span>
                </div>
              ),
            )}
          </div>
        </Sub>
      </Section>

      <Section id="typography" title={t('sections.typography')}>
        <Card className="flex flex-col divide-y divide-line-soft">
          {(Object.keys(typeScale) as (keyof typeof typeScale)[])
            .slice()
            .reverse()
            .map((k) => (
              <div key={k} className="flex items-baseline gap-4 px-5 py-3">
                <code className="num w-24 shrink-0 text-start text-xs text-ink-muted">{`${k} · ${typeScale[k][0]}`}</code>
                <p
                  className="min-w-0 truncate text-ink"
                  style={{ fontSize: `var(--text-${k})`, lineHeight: `var(--leading-${k})` }}
                >
                  {t('type.sample')}
                </p>
              </div>
            ))}
          <div className="flex flex-wrap gap-6 px-5 py-3">
            {(['font-normal', 'font-medium', 'font-semibold', 'font-bold'] as const).map((w) => (
              <span key={w} className={`text-md ${w}`}>
                {t('type.numbers')}
              </span>
            ))}
          </div>
        </Card>
      </Section>

      <Section id="shape" title={t('sections.shape')}>
        <div className="grid gap-4 lg:grid-cols-2">
          <Card className="p-5">
            <Sub title={t('shape.spacing')}>
              <div className="flex flex-col gap-2">
                {(Object.entries(spacing) as [string, string][]).slice(1).map(([k, v]) => (
                  <div key={k} className="flex items-center gap-3">
                    <code className="num w-20 shrink-0 text-start text-xs text-ink-muted">{`${k} · ${v}`}</code>
                    <div className="h-3 rounded-sm bg-primary" style={{ inlineSize: v }} />
                  </div>
                ))}
              </div>
            </Sub>
          </Card>
          <Card className="flex flex-col gap-6 p-5">
            <Sub title={t('shape.radius')}>
              <div className="flex flex-wrap gap-4">
                {(Object.entries(radius) as [string, string][]).map(([k, v]) => (
                  <div key={k} className="flex flex-col items-center gap-1">
                    <div
                      className="size-14 border-2 border-primary bg-primary-tint"
                      style={{ borderRadius: v }}
                    />
                    <code className="num text-xs text-ink-muted">{k}</code>
                  </div>
                ))}
              </div>
            </Sub>
            <Sub title={t('shape.shadow')}>
              <div className="flex flex-wrap gap-4">
                {(['shadow-sm', 'shadow-card', 'shadow-overlay'] as const).map((s) => (
                  <div key={s} className={`grid h-14 w-24 place-items-center rounded-control bg-card ${s}`}>
                    <code className="num text-xs text-ink-muted">{s.replace('shadow-', '')}</code>
                  </div>
                ))}
              </div>
            </Sub>
            <Sub title={t('shape.motion')}>
              <div className="flex flex-col gap-2">
                {(['fast', 'base', 'slow'] as const).map((d) => (
                  <div key={d} className="flex items-center gap-3">
                    <span className="w-16 shrink-0 text-sm text-ink-2">{t(`shape.${d}`)}</span>
                    <div className="relative h-2 flex-1 overflow-hidden rounded-pill bg-line-soft">
                      <div
                        key={motionKey}
                        className="absolute inset-y-0 w-1/3 animate-slide-across rounded-pill bg-primary"
                        style={{ animationDuration: `calc(var(--duration-${d}) * 4)` }}
                      />
                    </div>
                  </div>
                ))}
                <Button
                  size="sm"
                  variant="secondary"
                  className="self-start"
                  onClick={() => setMotionKey((k) => k + 1)}
                >
                  {t('shape.play')}
                </Button>
              </div>
            </Sub>
          </Card>
        </div>
      </Section>

      <Section id="buttons" title={t('sections.buttons')}>
        <Card className="flex flex-col gap-4 p-5">
          <div className="flex flex-wrap items-center gap-3">
            <Button variant="primary">{t('buttons.primary')}</Button>
            <Button variant="secondary">{t('buttons.secondary')}</Button>
            <Button variant="ghost">{t('buttons.ghost')}</Button>
            <Button variant="link">{t('buttons.link')}</Button>
            <Button variant="danger">{t('buttons.danger')}</Button>
            <Button variant="accent">{t('buttons.accent')}</Button>
            <Button variant="soft">{t('buttons.soft')}</Button>
            <Button variant="next">{t('buttons.next')}</Button>
            <Button variant="quiet">{t('buttons.quiet')}</Button>
            <SplitCreateButton
              menuLabel={t('buttons.splitMore')}
              options={[
                { key: 'invoice', label: t('buttons.splitCreate'), onSelect: () => undefined },
                { key: 'journal', label: t('buttons.splitJournal'), onSelect: () => undefined },
              ]}
            />
          </div>
          <div className="flex flex-wrap items-center gap-3">
            <Button variant="primary" size="sm">
              {t('buttons.small')}
            </Button>
            <Button variant="primary" size="md">
              {t('buttons.medium')}
            </Button>
            <Button variant="primary" size="lg">
              {t('buttons.large')}
            </Button>
            <Button variant="primary" disabled>
              {t('buttons.disabled')}
            </Button>
            <Button variant="primary">
              <Plus aria-hidden="true" />
              {t('buttons.withIcon')}
            </Button>
            <Button variant="secondary" size="icon" aria-label={t('buttons.iconOnly')}>
              <Plus aria-hidden="true" />
            </Button>
          </div>
        </Card>
      </Section>

      <Section id="forms" title={t('sections.forms')}>
        <Card className="grid gap-5 p-5 md:grid-cols-2">
          <Field
            id="sg-name"
            label={t('forms.name')}
            hint={t('forms.nameHint')}
            required
            requiredLabel={tc('required')}
          >
            <Input placeholder={t('forms.namePlaceholder')} />
          </Field>
          <Field id="sg-email" label={t('forms.email')} error={t('forms.emailError')}>
            <Input type="email" defaultValue="finance@" />
          </Field>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="sg-currency">{t('forms.currency')}</Label>
            <Select value={currency} onValueChange={(v) => setCurrency(v as Currency)}>
              <SelectTrigger id="sg-currency">
                <SelectValue placeholder={t('forms.currencyPlaceholder')} />
              </SelectTrigger>
              <SelectContent>
                {(['SAR', 'JOD', 'OMR'] as const).map((c) => (
                  <SelectItem key={c} value={c}>
                    {t(`forms.currencies.${c}`)}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="sg-date">{t('forms.date')}</Label>
            <DatePicker
              id="sg-date"
              value={date}
              onValueChange={setDate}
              locale={locale}
              showHijri
              hijriLabel={t('forms.hijri')}
            />
          </div>
          <Field id="sg-notes" label={t('forms.notes')} className="md:col-span-2">
            <Textarea placeholder={t('forms.notesPlaceholder')} />
          </Field>
          <div className="flex flex-wrap items-center gap-6 md:col-span-2">
            <div className="flex items-center gap-2">
              <Checkbox id="sg-agree" checked={checked} onCheckedChange={(v) => setChecked(v === true)} />
              <Label htmlFor="sg-agree" className="font-normal">
                {t('forms.agree')}
              </Label>
            </div>
            <div className="flex items-center gap-2">
              <Checkbox id="sg-partial" checked="indeterminate" />
              <Label htmlFor="sg-partial" className="font-normal">
                {t('forms.partial')}
              </Label>
            </div>
            <div className="flex items-center gap-2">
              <Switch id="sg-active" checked={active} onCheckedChange={setActive} />
              <Label htmlFor="sg-active" className="font-normal">
                {t('forms.active')}
              </Label>
            </div>
          </div>
        </Card>
      </Section>

      <Section id="display" title={t('sections.display')}>
        <div className="grid gap-4 lg:grid-cols-2">
          <Card className="flex flex-col gap-4 p-5">
            <Sub title={t('display.badges')}>
              <div className="flex flex-wrap gap-2">
                <Badge tone="info">{t('display.new')}</Badge>
                <Badge tone="outline">{t('display.count')}</Badge>
                <Badge tone="accent">{t('display.new')}</Badge>
                <Badge tone="neutral">{t('display.draft')}</Badge>
              </div>
            </Sub>
            <Sub title={t('display.statuses')}>
              <div className="flex flex-wrap gap-2">
                <StatusPill tone="neutral">{t('display.draft')}</StatusPill>
                <StatusPill tone="warning">{t('display.pending')}</StatusPill>
                <StatusPill tone="info">{t('display.approved')}</StatusPill>
                <StatusPill tone="success">{t('display.posted')}</StatusPill>
                <StatusPill tone="danger">{t('display.rejected')}</StatusPill>
              </div>
            </Sub>
          </Card>
          <Card>
            <CardHeader>
              <CardTitle>{t('display.cardTitle')}</CardTitle>
              <CardDescription>{t('display.cardDescription')}</CardDescription>
            </CardHeader>
            <CardContent className="text-base text-ink-2">{t('display.cardBody')}</CardContent>
            <CardFooter>
              <Button size="sm" variant="primary">
                {tc('edit')}
              </Button>
              <Button size="sm" variant="ghost">
                {tc('cancel')}
              </Button>
            </CardFooter>
          </Card>
        </div>
        <Sub title={t('display.kpis')}>
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <KpiCard
              label={t('display.revenue')}
              value={formatMoney({ amount: '2480500', currency: 'SAR' }, { ...f, compact: true })}
              deltaText={t('display.vsLastMonth', { value: formatPct(0.143, { ...f, signed: true }) })}
              trend="up"
              tone="success"
              spark={[12, 14, 13, 17, 16, 19, 22]}
              icon={<Wallet />}
            />
            <KpiCard
              label={t('display.receivables')}
              value={formatMoney({ amount: '845300.50', currency: 'SAR' }, { ...f, compact: true })}
              deltaText={t('display.ofTarget', { value: formatPct(0.87, { ...f, decimals: 0 }) })}
              tone="warning"
              spark={[9, 8, 10, 11, 10, 12, 13]}
              icon={<Receipt />}
            />
            <KpiCard
              label={t('display.overdueInvoices')}
              value={formatNumber(17, f)}
              deltaText={t('display.vsLastMonth', {
                value: formatPct(0.21, { ...f, signed: true, decimals: 0 }),
              })}
              trend="up"
              tone="danger"
              spark={[5, 7, 6, 9, 12, 14, 17]}
              icon={<FileText />}
            />
            <KpiCard label={t('display.headcount')} value="" loading icon={<Users />} />
          </div>
        </Sub>
      </Section>

      <Section id="navigation" title={t('sections.navigation')}>
        <Card className="p-5">
          <Tabs defaultValue="overview" dir={dir}>
            <TabsList>
              {(['overview', 'lines', 'approvals', 'history'] as const).map((k) => (
                <TabsTrigger key={k} value={k}>
                  {t(`navigation.${k}`)}
                </TabsTrigger>
              ))}
            </TabsList>
            {(['overview', 'lines', 'approvals', 'history'] as const).map((k) => (
              <TabsContent key={k} value={k} className="text-base text-ink-2">
                {t(`navigation.${k}Text`)}
              </TabsContent>
            ))}
          </Tabs>
        </Card>
      </Section>

      <Section id="data" title={t('sections.data')}>
        <DataTable
          columns={columns}
          rows={invoices}
          getRowId={(r) => r.id}
          locale={locale}
          caption={t('table.caption')}
          labels={{
            filterLabel: t('table.filter'),
            filterPlaceholder: t('table.filterPlaceholder'),
            columns: t('table.columns'),
            sortBy: (column) => t('table.sortBy', { column }),
            noResults: t('table.noResults'),
            noResultsHint: t('table.noResultsHint'),
            rowCount: (shown, total) => t('table.rowCount', { shown, total }),
          }}
        />
      </Section>

      <Section id="overlays" title={t('sections.overlays')}>
        <div className="grid gap-4 lg:grid-cols-2">
          <Card className="flex flex-wrap items-start gap-3 p-5">
            <Dialog>
              <DialogTrigger asChild>
                <Button variant="primary">{t('overlays.openDialog')}</Button>
              </DialogTrigger>
              <DialogContent closeLabel={tc('close')}>
                <DialogHeader>
                  <DialogTitle>{t('overlays.dialogTitle')}</DialogTitle>
                  <DialogDescription>{t('overlays.dialogText')}</DialogDescription>
                </DialogHeader>
                <DialogFooter>
                  <DialogClose asChild>
                    <Button variant="ghost">{tc('cancel')}</Button>
                  </DialogClose>
                  <DialogClose asChild>
                    <Button variant="primary">{t('overlays.approve')}</Button>
                  </DialogClose>
                </DialogFooter>
              </DialogContent>
            </Dialog>
            <Drawer>
              <DrawerTrigger asChild>
                <Button variant="secondary">{t('overlays.openDrawer')}</Button>
              </DrawerTrigger>
              <DrawerContent closeLabel={tc('close')}>
                <DrawerTitle>{t('overlays.drawerTitle')}</DrawerTitle>
                <DrawerDescription>{t('overlays.drawerText')}</DrawerDescription>
                <StatusPill tone="warning" className="self-start">
                  {t('display.pending')}
                </StatusPill>
                <p className="num text-start text-2xl font-bold">
                  {formatMoney({ amount: '125000', currency: 'SAR' }, f)}
                </p>
              </DrawerContent>
            </Drawer>
            <Button
              variant="secondary"
              onClick={() => toast({ title: t('overlays.toastTitle'), description: t('overlays.toastText') })}
            >
              {t('overlays.showToast')}
            </Button>
            <Button
              variant="secondary"
              onClick={() =>
                toast({
                  title: t('overlays.errorTitle'),
                  description: t('overlays.errorText'),
                  tone: 'error',
                })
              }
            >
              {t('overlays.showError')}
            </Button>
          </Card>
          <Card>
            <EmptyState
              icon={FileText}
              title={t('overlays.emptyTitle')}
              text={t('overlays.emptyText')}
              action={
                <Button variant="primary">
                  <Plus aria-hidden="true" />
                  {t('overlays.emptyAction')}
                </Button>
              }
            />
          </Card>
        </div>
      </Section>

      <Section id="formatters" title={t('sections.formatters')}>
        <Card className="overflow-hidden">
          <table className="w-full border-collapse text-base">
            <thead>
              <tr className="bg-subtle">
                <th className="px-4 py-2.5 text-start text-xs font-semibold uppercase tracking-wide text-ink-muted">
                  {t('formatters.kind')}
                </th>
                <th className="px-4 py-2.5 text-start text-xs font-semibold uppercase tracking-wide text-ink-muted">
                  {t('formatters.input')}
                </th>
                <th className="px-4 py-2.5 text-start text-xs font-semibold uppercase tracking-wide text-ink-muted">
                  {t('formatters.output')}
                </th>
              </tr>
            </thead>
            <tbody>
              {formatterRows.map(([kind, input, output], i) => (
                <tr key={i} className="border-t border-line-soft">
                  <td className="px-4 py-2.5 text-ink-2">{kind}</td>
                  <td className="px-4 py-2.5">
                    <code className="num text-sm text-ink-muted">{input}</code>
                  </td>
                  <td className="px-4 py-2.5 font-semibold text-ink">{output}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      </Section>

      <Section id="contrast" title={t('sections.contrast')}>
        <p className="text-base text-ink-muted">{t('contrast.intro')}</p>
        <Card className="max-h-[28rem] overflow-auto">
          <table className="w-full border-collapse text-sm">
            <thead className="sticky top-0 bg-subtle">
              <tr>
                {(['theme', 'text', 'background', 'ratio', 'result'] as const).map((h) => (
                  <th
                    key={h}
                    className="px-4 py-2 text-start text-xs font-semibold uppercase tracking-wide text-ink-muted"
                  >
                    {t(`contrast.${h}`)}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {checkPairs().map((r) => (
                <tr key={`${r.theme}-${r.text}-${r.background}`} className="border-t border-line-soft">
                  <td className="px-4 py-1.5 text-ink-2">{t(`controls.${r.theme}`)}</td>
                  <td className="px-4 py-1.5">
                    <code className="num text-xs">{r.text}</code>
                  </td>
                  <td className="px-4 py-1.5">
                    <code className="num text-xs">{r.background}</code>
                  </td>
                  <td className="px-4 py-1.5 font-latin tabular-nums">{`${formatNumber(r.ratio, { ...f, decimals: 2 })}:1`}</td>
                  <td className="px-4 py-1.5">
                    <StatusPill tone={r.pass ? 'success' : 'danger'}>
                      {t(r.pass ? 'contrast.pass' : 'contrast.fail')}
                    </StatusPill>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      </Section>
    </div>
  );
}
