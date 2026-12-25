'use client';
import {
  Button,
  Card,
  CardContent,
  CardHeader,
  CardTitle,
  EmptyState,
  PageHeader,
  Breadcrumb,
  useToast,
} from '@algonova/ui';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { ObjectKind, ObjectPage } from '../../../lib/objects';
import { usePreferences } from '../../providers';
import { runButtonAction } from './actions';
import { useValue, type FieldInfo } from './object-parts';

const LIST_PATH: Record<ObjectKind, string> = {
  party: '/parties',
  deal: '/deals',
  agreement: '/agreements',
  request: '/requests',
  job: '/jobs',
  invoice: '/invoices',
  entry: '/journal',
};
const VARIANT = {
  primary: 'primary',
  soft: 'secondary',
  next: 'accent',
  quiet: 'ghost',
  danger: 'danger',
} as const;

/**
 * An object page drawn from the screen definition: the sections, fields, labels and buttons come from it, in the chosen
 * language; related records follow as tables. Nothing about a particular record kind is written here.
 */
export function ObjectView({ page }: { page: ObjectPage }) {
  const t = useTranslations('objects');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const router = useRouter();
  const [pending, start] = React.useTransition();
  const v = useValue(page.lists, page.links);
  const field = (code: string) => page.screen.fields.find((f) => f.code === code) as FieldInfo | undefined;
  const headline = String(
    page.record['number'] ??
      page.record['code'] ??
      page.record['reference'] ??
      page.record['title'] ??
      page.record['subject'] ??
      page.screen.title,
  );
  const subtitle =
    (locale === 'ar'
      ? (page.record['name_ar'] as string) || (page.record['name_en'] as string)
      : (page.record['name_en'] as string) || (page.record['name_ar'] as string)) ??
    (page.record['title'] as string) ??
    (page.record['subject'] as string) ??
    '';
  const status = field('status');

  function press(key: string, confirmText?: string) {
    if (confirmText && !window.confirm(confirmText)) return;
    start(async () => {
      const r = await runButtonAction(page.kind, key, String(page.record['id']), crypto.randomUUID());
      if (r.ok) {
        toast({ title: t('done'), tone: 'success' });
        router.refresh();
      } else toast({ title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' });
    });
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        breadcrumb={
          <Breadcrumb
            label={t('breadcrumb')}
            items={[{ label: page.screen.title, href: LIST_PATH[page.kind] }, { label: headline }]}
          />
        }
        title={headline}
        description={subtitle && subtitle !== headline ? subtitle : undefined}
        actions={[
          ...page.screen.buttons
            .filter((b) => page.visibleButtons.includes(b.key))
            .map((b) => (
              <Button
                key={b.key}
                variant={VARIANT[b.variant ?? 'primary']}
                disabled={pending}
                onClick={() => press(b.key, b.confirm?.[locale])}
              >
                {b.labelText}
              </Button>
            )),
          // Print is not a screen-definition button: it opens the stored PDF from the print service (new tab, a new print each time).
          ...(page.kind === 'invoice'
            ? [
                <Button key="print" variant="secondary" asChild>
                  <a href={`/invoices/${String(page.record['id'])}/print`} target="_blank" rel="noopener">
                    {t('print')}
                  </a>
                </Button>,
              ]
            : []),
        ]}
      />
      {status ? <div>{v.render(status, page.record)}</div> : null}
      <div className="grid gap-4 lg:grid-cols-2">
        {page.screen.sections.map((s) => (
          <Card key={s.key}>
            <CardHeader>
              <CardTitle>{s.label}</CardTitle>
            </CardHeader>
            <CardContent>
              <dl className="grid grid-cols-[minmax(7rem,max-content)_1fr] gap-x-4 gap-y-2 text-sm">
                {s.fields.map((code) => {
                  const f = field(code);
                  if (!f) return null;
                  return (
                    <React.Fragment key={code}>
                      <dt className="text-ink-muted">{f.label}</dt>
                      <dd className="min-w-0 break-words text-ink">{v.render(f, page.record)}</dd>
                    </React.Fragment>
                  );
                })}
              </dl>
            </CardContent>
          </Card>
        ))}
      </div>
      {page.related.map((r) => (
        <Card key={r.key}>
          <CardHeader>
            <CardTitle>
              {r.title[locale]} <bdi className="num text-ink-muted">({r.rows.length})</bdi>
            </CardTitle>
          </CardHeader>
          <CardContent>
            {r.rows.length === 0 ? (
              <EmptyState title={t('nothingHere')} />
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead>
                    <tr className="text-start text-ink-muted">
                      {r.columns.map((c) => (
                        <th key={c.key} scope="col" className="px-2 py-1 text-start font-semibold">
                          {c.label[locale]}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {r.rows.map((row, k) => (
                      <tr key={k} className="border-t border-line">
                        {r.columns.map((c) => (
                          <td key={c.key} className="px-2 py-1.5 text-start">
                            {v.cell(row[c.key])}
                          </td>
                        ))}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </CardContent>
        </Card>
      ))}
    </div>
  );
}
