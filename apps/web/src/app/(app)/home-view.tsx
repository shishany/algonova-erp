'use client';
import {
  Badge,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  PageHeader,
  StatusPill,
} from '@algonova/ui';
import { useTranslations } from 'next-intl';
import { usePreferences } from '../providers';
import { useCompany } from './app-frame';

export function HomeView({ branchCount }: { branchCount: number }) {
  const t = useTranslations('home');
  const { locale } = usePreferences();
  const { current } = useCompany();
  if (!current) return null;
  const name = locale === 'ar' ? current.nameAr : current.nameEn;
  const rows: [string, React.ReactNode][] = [
    [
      t('code'),
      <bdi key="c" className="font-latin">
        {current.code}
      </bdi>,
    ],
    [
      t('baseCurrency'),
      <Badge key="b" tone="info">
        {current.baseCurrency}
      </Badge>,
    ],
    [t('branches'), new Intl.NumberFormat(locale).format(branchCount)],
    [
      t('session'),
      <StatusPill key="s" tone="success">
        {t('twoFactorOn')}
      </StatusPill>,
    ],
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('title')} description={t('description', { company: name })} />
      <Card className="max-w-2xl">
        <CardHeader>
          <CardTitle>{name}</CardTitle>
          <CardDescription>{t('company')}</CardDescription>
        </CardHeader>
        <CardContent>
          <dl className="grid grid-cols-[auto_1fr] gap-x-6 gap-y-3 text-base">
            {rows.map(([label, value]) => (
              <div key={label} className="contents">
                <dt className="text-ink-muted">{label}</dt>
                <dd className="text-ink">{value}</dd>
              </div>
            ))}
          </dl>
        </CardContent>
      </Card>
    </div>
  );
}
