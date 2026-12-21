'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  EmptyState,
  Field,
  PageHeader,
  controlClass,
  useToast,
} from '@algonova/ui';
import { ArrowLeftRight, Plus, Users } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { PartnersPage } from '../../../../lib/consolidation';
import { usePreferences } from '../../../providers';
import { registerPartnerAction } from '../actions';
import { useCompanyName } from '../shared';

/** Partner setup (consolidation.md §3.2 step 1): which party of each company stands for another group company. */
export function PartnersView({ page }: { page: PartnersPage | null }) {
  const t = useTranslations('consolidation');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const name = useCompanyName(page?.companies ?? []);
  const [open, setOpen] = React.useState(false);
  const [member, setMember] = React.useState('');
  const [partner, setPartner] = React.useState('');
  const [party, setParty] = React.useState('');
  const [pending, startTransition] = React.useTransition();
  if (!page || !page.isParent) {
    return (
      <div className="flex flex-col gap-6">
        <PageHeader title={t('ptTitle')} />
        <EmptyState title={t('notAllowed')} text={t('notInGroup')} />
      </div>
    );
  }
  const parties = page.parties[member] ?? [];
  const save = () =>
    startTransition(async () => {
      const r = await registerPartnerAction(
        { memberCompanyId: member, partnerCompanyId: partner, partyId: party },
        crypto.randomUUID(),
      );
      toast(
        r.ok
          ? { title: t('ptRegistered'), tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
      if (r.ok) {
        setOpen(false);
        setParty('');
      }
    });
  const label = (c: PartnersPage['companies'][number]) => (locale === 'ar' ? c.nameAr : c.nameEn);
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('ptTitle')}
        description={t('ptText')}
        actions={
          <Button variant="primary" onClick={() => setOpen(true)}>
            <Plus aria-hidden="true" />
            {t('ptRegister')}
          </Button>
        }
      />
      {page.rows.length === 0 ? (
        <EmptyState icon={Users} title={t('ptNone')} text={t('ptNoneText')} />
      ) : (
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2" aria-label={t('ptTitle')}>
          {page.rows.map((r) => (
            <li
              key={r.id}
              className="flex flex-col gap-2 rounded-card border border-line bg-card p-4 shadow-card"
            >
              <h3 className="flex items-center gap-2 text-md font-semibold text-ink">
                {name(r.memberId)}
                <ArrowLeftRight className="size-4 text-ink-muted rtl:-scale-x-100" aria-hidden="true" />
                {name(r.partnerId)}
              </h3>
              <p className="text-sm text-ink-muted">
                {t('ptParty')}:{' '}
                <span className="font-semibold text-ink">{r.partyName ?? t('ptNoParty')}</span>{' '}
                {t('ptStandsFor')} {name(r.partnerId)}
              </p>
            </li>
          ))}
        </ul>
      )}
      <Dialog open={open} onOpenChange={setOpen}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('ptRegister')}</DialogTitle>
            <DialogDescription>{t('ptText')}</DialogDescription>
          </DialogHeader>
          <Field id="pt-member" label={t('ptMember')} required>
            <select
              className={controlClass}
              value={member}
              onChange={(e) => (setMember(e.target.value), setParty(''))}
            >
              <option value="">{t('ptChoose')}</option>
              {page.companies.map((c) => (
                <option key={c.id} value={c.id}>
                  {label(c)}
                </option>
              ))}
            </select>
          </Field>
          <Field id="pt-partner" label={t('ptPartner')} required>
            <select className={controlClass} value={partner} onChange={(e) => setPartner(e.target.value)}>
              <option value="">{t('ptChoose')}</option>
              {page.companies
                .filter((c) => c.id !== member)
                .map((c) => (
                  <option key={c.id} value={c.id}>
                    {label(c)}
                  </option>
                ))}
            </select>
          </Field>
          <Field id="pt-party" label={t('ptParty')} hint={t('ptPartyHint')} required>
            <select className={controlClass} value={party} onChange={(e) => setParty(e.target.value)}>
              <option value="">{t('ptChoose')}</option>
              {parties.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.name}
                </option>
              ))}
            </select>
          </Field>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setOpen(false)}>
              {t('cancel')}
            </Button>
            <Button variant="primary" disabled={pending || !member || !partner || !party} onClick={save}>
              {t('ptRegister')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
