'use client';
import {
  Button,
  DataTable,
  type DataTableColumn,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  Field,
  Input,
  PageHeader,
  StatusPill,
  type StatusTone,
  useToast,
} from '@algonova/ui';
import { Plus } from 'lucide-react';
import { useTranslations } from 'next-intl';
import Link from 'next/link';
import * as React from 'react';
import type { PartyRow } from '../../../lib/master';
import { usePreferences } from '../../providers';
import { createPartyAction } from './actions';

const TONES: Record<string, StatusTone> = { draft: 'neutral', active: 'success', blocked: 'danger' };

/** The party list: one record per organisation or person, with its roles as chips. Names show in the chosen language. */
export function PartiesView({ rows }: { rows: PartyRow[] }) {
  const t = useTranslations('parties');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { locale } = usePreferences();
  const nameOf = (r: PartyRow) => (locale === 'ar' ? r.nameAr || r.nameEn : r.nameEn || r.nameAr) ?? '';
  const columns: DataTableColumn<PartyRow>[] = [
    {
      id: 'code',
      header: t('code'),
      cell: (r) => (
        <Link href={`/parties/${r.id}`} className="text-link hover:text-link-hover hover:underline">
          <bdi className="num">{r.code ?? tc('notAvailable')}</bdi>
        </Link>
      ),
      sortValue: (r) => r.code ?? '',
      filterValue: (r) => r.code ?? '',
      hideable: false,
    },
    {
      id: 'name',
      header: t('name'),
      cell: (r) => nameOf(r),
      sortValue: nameOf,
      filterValue: nameOf,
      hideable: false,
    },
    {
      id: 'kind',
      header: t('kind'),
      cell: (r) => t(`kinds.${r.kind}` as 'kinds.person'),
      sortValue: (r) => r.kind,
      filterValue: (r) => r.kind,
    },
    {
      id: 'roles',
      header: t('roles'),
      cell: (r) => r.roles.map((x) => t(`roleNames.${x}` as 'roleNames.customer')).join(', '),
      sortValue: (r) => r.roles.join(),
      filterValue: (r) => r.roles.join(' '),
    },
    {
      id: 'country',
      header: t('country'),
      cell: (r) => r.country,
      sortValue: (r) => r.country,
      filterValue: (r) => r.country,
    },
    {
      id: 'status',
      header: t('status'),
      cell: (r) => (
        <StatusPill tone={TONES[r.status] ?? 'neutral'}>
          {t(`statuses.${r.status}` as 'statuses.draft')}
        </StatusPill>
      ),
      sortValue: (r) => r.status,
      filterValue: (r) => r.status,
    },
    {
      id: 'completeness',
      header: t('completeness'),
      cell: (r) => <bdi className="num">{r.completeness}%</bdi>,
      sortValue: (r) => r.completeness,
      filterValue: (r) => r.completeness,
      numeric: true,
    },
  ];
  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={t('title')} description={t('description')} actions={<CreateParty te={te} />} />
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        locale={locale}
        caption={t('title')}
        labels={{
          filterPlaceholder: t('filterPlaceholder'),
          filterLabel: t('filterLabel'),
          columns: t('columns'),
          sortBy: (header) => t('sortBy', { header }),
          noResults: t('noResults'),
          rowCount: (shown, total) => t('rowCount', { shown, total }),
        }}
      />
    </div>
  );
}

function CreateParty({ te }: { te: (k: 'failed') => string }) {
  const t = useTranslations('parties');
  const tc = useTranslations('common');
  const { toast } = useToast();
  const [open, setOpen] = React.useState(false);
  const [pending, start] = React.useTransition();
  function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const text = (k: string) => String(f.get(k) ?? '').trim() || undefined;
    start(async () => {
      const r = await createPartyAction(
        {
          kind: f.get('kind'),
          nameEn: text('nameEn'),
          nameAr: text('nameAr'),
          country: String(f.get('country') ?? 'SA').toUpperCase(),
          roles: [f.get('role')],
          vat: text('vat'),
          email: text('email'),
          mobile: text('mobile'),
          confirmNew: f.get('confirmNew') === 'on',
        },
        crypto.randomUUID(),
      );
      if (r.ok) {
        setOpen(false);
        toast({ title: t('created'), tone: 'success' });
      } else toast({ title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' });
    });
  }
  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button>
          <Plus aria-hidden="true" />
          {t('add')}
        </Button>
      </DialogTrigger>
      <DialogContent closeLabel={tc('close')}>
        <form onSubmit={submit} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>{t('add')}</DialogTitle>
            <DialogDescription>{t('addText')}</DialogDescription>
          </DialogHeader>
          <Field id="p_kind" label={t('kind')}>
            <select
              id="p_kind"
              name="kind"
              className="h-10 rounded-md border border-line bg-surface px-3"
              defaultValue="organisation"
            >
              <option value="organisation">{t('kinds.organisation')}</option>
              <option value="person">{t('kinds.person')}</option>
            </select>
          </Field>
          <Field id="p_role" label={t('role')}>
            <select
              id="p_role"
              name="role"
              className="h-10 rounded-md border border-line bg-surface px-3"
              defaultValue="customer"
            >
              {(['customer', 'supplier', 'contact', 'employee', 'partner'] as const).map((r) => (
                <option key={r} value={r}>
                  {t(`roleNames.${r}`)}
                </option>
              ))}
            </select>
          </Field>
          <Field id="p_nameEn" label={t('nameEn')}>
            <Input id="p_nameEn" name="nameEn" />
          </Field>
          <Field id="p_nameAr" label={t('nameAr')}>
            <Input id="p_nameAr" name="nameAr" dir="rtl" />
          </Field>
          <Field id="p_country" label={t('country')}>
            <Input id="p_country" name="country" defaultValue="SA" maxLength={2} required />
          </Field>
          <Field id="p_vat" label={t('vat')}>
            <Input id="p_vat" name="vat" inputMode="numeric" />
          </Field>
          <Field id="p_email" label={t('email')}>
            <Input id="p_email" name="email" type="email" />
          </Field>
          <Field id="p_mobile" label={t('mobile')}>
            <Input id="p_mobile" name="mobile" placeholder="+9665…" />
          </Field>
          <label className="flex items-center gap-2 text-sm">
            <input type="checkbox" name="confirmNew" /> {t('confirmNew')}
          </label>
          <DialogFooter>
            <Button type="submit" disabled={pending}>
              {tc('save')}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
