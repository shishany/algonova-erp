'use client';
import {
  Badge,
  Button,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  DataTable,
  type DataTableColumn,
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
import { Copy } from 'lucide-react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CompanyTemplateRow, DeliveredRow, Library } from '../../../../lib/reporting';
import { usePreferences } from '../../../providers';
import { copyTemplateAction } from '../actions';

export function TemplatesView({ library }: { library: Library }) {
  const t = useTranslations('reporting');
  const { locale } = usePreferences();
  const [copying, setCopying] = React.useState<DeliveredRow | null>(null);
  const docType = (k: string) => (t.has(`docTypes.${k}`) ? t(`docTypes.${k}`) : k);
  const title = (x: { en: string; ar: string }) => (locale === 'ar' ? x.ar : x.en);
  const labels = {
    filterPlaceholder: t('colKey'),
    filterLabel: t('colKey'),
    columns: t('colActions'),
    sortBy: (h: string) => h,
    noResults: t('companyEmpty'),
    rowCount: (shown: number, total: number) => `${shown} / ${total}`,
  };

  const deliveredColumns: DataTableColumn<DeliveredRow>[] = [
    {
      id: 'key',
      header: t('colKey'),
      cell: (r) => <bdi className="font-latin">{`${r.key} v${r.version}`}</bdi>,
      sortValue: (r) => r.key,
      filterValue: (r) => r.key,
      hideable: false,
    },
    { id: 'title', header: t('colTitle'), cell: (r) => title(r.title), sortValue: (r) => title(r.title) },
    {
      id: 'type',
      header: t('colType'),
      cell: (r) => docType(r.documentType),
      sortValue: (r) => r.documentType,
    },
    {
      id: 'status',
      header: t('colStatus'),
      cell: (r) => (
        <Badge tone={r.current ? 'accent' : 'outline'}>{r.current ? t('current') : t('earlier')}</Badge>
      ),
    },
    {
      id: 'actions',
      header: t('colActions'),
      hideable: false,
      cell: (r) =>
        r.current ? (
          <Button variant="ghost" size="sm" onClick={() => setCopying(r)}>
            <Copy aria-hidden="true" />
            {t('copy')}
          </Button>
        ) : null,
    },
  ];

  const companyColumns: DataTableColumn<CompanyTemplateRow>[] = [
    {
      id: 'code',
      header: t('colKey'),
      cell: (r) => (
        <Link href={`/reporting/templates/${r.id}`} className="font-bold text-primary hover:underline">
          <bdi className="font-latin">{r.code}</bdi>
        </Link>
      ),
      sortValue: (r) => r.code,
      filterValue: (r) => `${r.code} ${r.title.en} ${r.title.ar}`,
      hideable: false,
    },
    { id: 'title', header: t('colTitle'), cell: (r) => title(r.title), sortValue: (r) => title(r.title) },
    {
      id: 'type',
      header: t('colType'),
      cell: (r) => docType(r.documentType),
      sortValue: (r) => r.documentType,
    },
    {
      id: 'version',
      header: t('colVersion'),
      cell: (r) => r.latest.number,
      sortValue: (r) => r.latest.number,
    },
    {
      id: 'status',
      header: t('colStatus'),
      cell: (r) =>
        r.active ? (
          <StatusPill
            tone={
              r.latest.status === 'published'
                ? 'success'
                : r.latest.status === 'submitted'
                  ? 'warning'
                  : 'neutral'
            }
          >
            {t(`status.${r.latest.status}`)}
          </StatusPill>
        ) : (
          <StatusPill tone="neutral">{t('inactive')}</StatusPill>
        ),
      sortValue: (r) => r.latest.status,
    },
    {
      id: 'inforce',
      header: t('colInForce'),
      cell: (r) => (r.inForce ? <bdi className="font-latin">{`v${r.inForce}`}</bdi> : t('notInForce')),
      sortValue: (r) => r.inForce ?? 0,
    },
  ];

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('description')}
        actions={
          <Button variant="secondary" asChild>
            <Link href="/reporting/brand">{t('brandProfiles')}</Link>
          </Button>
        }
      />
      <Card>
        <CardHeader>
          <CardTitle>{t('company')}</CardTitle>
        </CardHeader>
        <CardContent>
          {library.company.length === 0 ? (
            <CardDescription>{t('companyEmpty')}</CardDescription>
          ) : (
            <DataTable
              columns={companyColumns}
              rows={library.company}
              getRowId={(r) => r.id}
              locale={locale}
              caption={t('company')}
              labels={labels}
            />
          )}
        </CardContent>
      </Card>
      <Card>
        <CardHeader>
          <CardTitle>{t('delivered')}</CardTitle>
          <CardDescription>{t('deliveredText')}</CardDescription>
        </CardHeader>
        <CardContent>
          <DataTable
            columns={deliveredColumns}
            rows={library.delivered}
            getRowId={(r) => `${r.key}@${r.version}`}
            locale={locale}
            caption={t('delivered')}
            labels={labels}
          />
        </CardContent>
      </Card>
      <CopyDialog source={copying} onClose={() => setCopying(null)} />
    </div>
  );
}

function CopyDialog({ source, onClose }: { source: DeliveredRow | null; onClose: () => void }) {
  const t = useTranslations('reporting');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { toast } = useToast();
  const router = useRouter();
  const [error, setError] = React.useState<string | null>(null);
  const [pending, start] = React.useTransition();
  const key = React.useMemo(() => (source ? crypto.randomUUID() : ''), [source]);

  function onSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!source) return;
    const f = new FormData(e.currentTarget);
    const titleEn = String(f.get('titleEn') ?? '').trim();
    const titleAr = String(f.get('titleAr') ?? '').trim();
    start(async () => {
      const r = await copyTemplateAction(
        {
          documentType: source.documentType,
          sourceKey: source.key,
          code: String(f.get('code') ?? '').trim(),
          ...(titleEn && titleAr ? { title: { en: titleEn, ar: titleAr } } : {}),
        },
        key,
      );
      if (r.ok) {
        toast({ title: t('copied'), tone: 'success' });
        onClose();
        router.push(`/reporting/templates/${(r.data as { templateId: string }).templateId}`);
      } else setError(r.code === 'validation' ? r.message : te(r.code as 'failed'));
    });
  }

  return (
    <Dialog open={source !== null} onOpenChange={(o) => (!o ? onClose() : undefined)}>
      <DialogContent closeLabel={tc('close')}>
        <DialogHeader>
          <DialogTitle>{t('copyTitle')}</DialogTitle>
          <DialogDescription>{t('copyText')}</DialogDescription>
        </DialogHeader>
        <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
          <Field id="copy-code" label={t('code')} hint={t('codeHint')} required error={error ?? undefined}>
            <Input name="code" required dir="ltr" className="text-start" pattern="[a-z][a-z0-9_]{1,40}" />
          </Field>
          <Field id="copy-title-en" label={t('titleEn')}>
            <Input name="titleEn" dir="ltr" className="text-start" />
          </Field>
          <Field id="copy-title-ar" label={t('titleAr')}>
            <Input name="titleAr" dir="rtl" />
          </Field>
          <DialogFooter>
            <Button variant="ghost" onClick={onClose}>
              {tc('cancel')}
            </Button>
            <Button type="submit" disabled={pending}>
              {t('copy')}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
