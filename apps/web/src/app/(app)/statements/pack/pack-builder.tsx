'use client';
import { formatDate } from '@algonova/i18n';
import { Button, EmptyState, Field, Input, PageHeader, StatusPill, WorkCard } from '@algonova/ui';
import { FileText, Printer } from 'lucide-react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DefinitionEditorData } from '../../../../lib/finance-forms';
import { usePreferences } from '../../../providers';
import { SelectField, useLocalText } from '../../fin/form-ui';
import { useAct } from '../../fin/ui';

interface Issued {
  id: string;
  hash: string;
  provisional: boolean;
  html: string;
}

/**
 * The pack builder (financial-statements.md §3.8): a template, a period, a context and the languages; issuing it
 * (`statements.pack.issue`) records who issued it with its hash, and the printable pack is shown here to print.
 */
export function PackBuilder({ data, inGroup }: { data: DefinitionEditorData | null; inGroup: boolean }) {
  const t = useTranslations('financeScreens');
  const { locale } = usePreferences();
  const text = useLocalText();
  const { act, pending } = useAct();
  const year = (data?.today ?? '').slice(0, 4);
  const [template, setTemplate] = React.useState('standard');
  const [from, setFrom] = React.useState(year ? `${year}-01-01` : '');
  const [to, setTo] = React.useState(data?.today ?? '');
  const [context, setContext] = React.useState<'company' | 'group'>(inGroup ? 'group' : 'company');
  const [languages, setLanguages] = React.useState<'en' | 'ar' | 'both'>('both');
  const [issued, setIssued] = React.useState<Issued | null>(null);
  const frame = React.useRef<HTMLIFrameElement>(null);
  if (!data) return <EmptyState title={t('notAllowed')} text={t('notAllowedText')} />;
  const templates = data.packTemplates.length
    ? data.packTemplates
    : [{ key: 'standard', en: 'Standard pack', ar: 'الحزمة القياسية' }];
  const ok = from !== '' && to !== '' && from <= to;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('packTitle')}
        description={t('packText')}
        actions={
          <Button variant="ghost" asChild>
            <Link href="/statements">{t('defBack')}</Link>
          </Button>
        }
      />
      <WorkCard title={t('packSettings')}>
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-5">
          <SelectField
            id="p-template"
            label={t('packTemplate')}
            blank={false}
            value={template}
            onChange={setTemplate}
            choices={templates.map((x) => ({ value: x.key, label: text(x) }))}
          />
          <Field id="p-from" label={t('packFrom')} required>
            <Input type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
          </Field>
          <Field id="p-to" label={t('packTo')} required>
            <Input type="date" value={to} onChange={(e) => setTo(e.target.value)} />
          </Field>
          <SelectField
            id="p-context"
            label={t('packContext')}
            blank={false}
            value={context}
            onChange={(v) => setContext(v as 'company' | 'group')}
            choices={[
              { value: 'company', label: t('packCompany') },
              { value: 'group', label: t('packGroup') },
            ]}
          />
          <SelectField
            id="p-lang"
            label={t('packLanguages')}
            blank={false}
            value={languages}
            onChange={(v) => setLanguages(v as 'en' | 'ar' | 'both')}
            choices={[
              { value: 'both', label: t('packBoth') },
              { value: 'en', label: t('packEnglish') },
              { value: 'ar', label: t('packArabic') },
            ]}
          />
        </div>
        <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
          <p className="text-xs text-ink-muted">{t('packNote')}</p>
          <Button
            variant="primary"
            disabled={pending || !ok}
            onClick={() =>
              act('issuePack', { template, from, to, context, languages }, t('packIssued'), (r) => {
                if (r.ok) setIssued(r.data as Issued);
              })
            }
          >
            <FileText aria-hidden="true" />
            {t('packIssue')}
          </Button>
        </div>
      </WorkCard>

      {issued ? (
        <WorkCard title={t('packPreview')}>
          <div className="mb-3 flex flex-wrap items-center gap-2 text-sm">
            {issued.provisional ? <StatusPill tone="warning">{t('packProvisional')}</StatusPill> : null}
            <span className="num text-ink-muted" dir="ltr">
              {issued.hash.slice(0, 16)}
            </span>
            <Button size="sm" variant="soft" onClick={() => frame.current?.contentWindow?.print()}>
              <Printer aria-hidden="true" />
              {t('packPrint')}
            </Button>
          </div>
          <iframe
            ref={frame}
            title={t('packPreview')}
            sandbox="allow-same-origin allow-modals"
            srcDoc={issued.html}
            className="h-[70vh] w-full rounded-control border border-line bg-white"
          />
        </WorkCard>
      ) : null}

      {data.issued.length > 0 ? (
        <WorkCard title={t('packHistory')}>
          <ul className="flex flex-col gap-2 text-sm">
            {data.issued.map((p) => (
              <li key={p.id} className="flex flex-wrap items-center justify-between gap-2">
                <span>
                  {formatDate(p.from, { locale })} → {formatDate(p.to, { locale })}
                </span>
                <span className="text-ink-muted">
                  {p.languages} · {formatDate(p.issuedOn, { locale })}
                </span>
              </li>
            ))}
          </ul>
        </WorkCard>
      ) : null}
    </div>
  );
}
