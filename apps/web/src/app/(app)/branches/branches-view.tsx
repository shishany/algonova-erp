'use client';
import type { Branch } from '@algonova/identity';
import {
  Badge,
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
  Switch,
  useToast,
} from '@algonova/ui';
import { Plus } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { usePreferences } from '../../providers';
import { useCompany } from '../app-frame';
import { createBranchAction, setBranchActiveAction } from './actions';

export function BranchesView({ branches }: { branches: Branch[] }) {
  const t = useTranslations('branches');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { locale } = usePreferences();
  const { current } = useCompany();
  const { toast } = useToast();
  const [showInactive, setShowInactive] = React.useState(false);
  const [pending, startTransition] = React.useTransition();

  const rows = showInactive ? branches : branches.filter((b) => b.active);
  const companyName = current ? (locale === 'ar' ? current.nameAr : current.nameEn) : '';

  function toggle(branch: Branch) {
    startTransition(async () => {
      const result = await setBranchActiveAction(
        { id: branch.id, version: branch.version, active: !branch.active },
        crypto.randomUUID(),
      );
      toast(
        result.ok
          ? { title: t('updated'), tone: 'success' }
          : { title: te(result.code as 'failed'), tone: 'error' },
      );
    });
  }

  const columns: DataTableColumn<Branch>[] = [
    {
      id: 'code',
      header: t('code'),
      cell: (b) => <bdi className="font-latin">{b.code}</bdi>,
      sortValue: (b) => b.code,
      filterValue: (b) => b.code,
    },
    {
      id: 'name',
      header: t('nameEn').replace(/\s*\(.*\)/, ''),
      cell: (b) => (
        <span className="flex items-center gap-2">
          {locale === 'ar' ? b.nameAr : b.nameEn}
          {b.isMain ? <Badge tone="accent">{t('main')}</Badge> : null}
        </span>
      ),
      sortValue: (b) => (locale === 'ar' ? b.nameAr : b.nameEn),
      filterValue: (b) => `${b.nameEn} ${b.nameAr}`,
      hideable: false,
    },
    {
      id: 'city',
      header: t('city'),
      cell: (b) => b.city ?? tc('notAvailable'),
      sortValue: (b) => b.city ?? '',
      filterValue: (b) => b.city ?? '',
    },
    {
      id: 'status',
      header: t('status'),
      cell: (b) => (
        <StatusPill tone={b.active ? 'success' : 'neutral'}>
          {b.active ? t('active') : t('inactive')}
        </StatusPill>
      ),
      sortValue: (b) => (b.active ? 0 : 1),
    },
    {
      id: 'actions',
      header: t('actions'),
      hideable: false,
      cell: (b) =>
        b.isMain ? null : (
          <Button variant="ghost" size="sm" disabled={pending} onClick={() => toggle(b)}>
            {b.active ? t('deactivate') : t('reactivate')}
          </Button>
        ),
    },
  ];

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('description', { company: companyName })}
        actions={<AddBranch />}
      />
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(b) => b.id}
        locale={locale}
        caption={t('caption')}
        labels={{
          filterPlaceholder: t('filterPlaceholder'),
          filterLabel: t('filterLabel'),
          columns: t('columns'),
          sortBy: (header) => t('sortBy', { header }),
          noResults: t('noResults'),
          rowCount: (shown, total) => t('rowCount', { shown, total }),
        }}
        toolbar={
          <label className="flex items-center gap-2 text-sm text-ink-muted">
            <Switch checked={showInactive} onCheckedChange={setShowInactive} />
            {t('showInactive')}
          </label>
        }
      />
    </div>
  );
}

function AddBranch() {
  const t = useTranslations('branches');
  const te = useTranslations('errors');
  const tc = useTranslations('common');
  const { toast } = useToast();
  const [open, setOpen] = React.useState(false);
  const [error, setError] = React.useState<string | null>(null);
  const [pending, startTransition] = React.useTransition();
  // One key per opening of the dialog: pressing Save twice cannot add the branch twice.
  const key = React.useMemo(() => (open ? crypto.randomUUID() : ''), [open]);

  function onSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const input = {
      code: String(form.get('code') ?? '')
        .trim()
        .toUpperCase(),
      nameEn: String(form.get('nameEn') ?? ''),
      nameAr: String(form.get('nameAr') ?? ''),
      city: String(form.get('city') ?? '') || undefined,
    };
    startTransition(async () => {
      const result = await createBranchAction(input, key);
      if (result.ok) {
        toast({ title: t('created'), tone: 'success' });
        setOpen(false);
        setError(null);
      } else {
        setError(te(result.code as 'failed'));
      }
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
        <DialogHeader>
          <DialogTitle>{t('addTitle')}</DialogTitle>
          <DialogDescription>{t('addText')}</DialogDescription>
        </DialogHeader>
        <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
          <Field id="branch-code" label={t('code')} required>
            <Input name="code" required maxLength={10} dir="ltr" className="text-start uppercase" />
          </Field>
          <Field id="branch-name-en" label={t('nameEn')} required>
            <Input name="nameEn" required dir="ltr" className="text-start" />
          </Field>
          <Field id="branch-name-ar" label={t('nameAr')} required>
            <Input name="nameAr" required dir="rtl" />
          </Field>
          <Field id="branch-city" label={t('city')} error={error ?? undefined}>
            <Input name="city" />
          </Field>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setOpen(false)}>
              {t('cancel')}
            </Button>
            <Button type="submit" disabled={pending}>
              {t('save')}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
