'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  Field,
  Input,
  useToast,
} from '@algonova/ui';
import { Plus } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { financeAction } from '../fin/actions';
import { todayRiyadh } from '../fin/ui';

/**
 * New budget (budgets.md §3.1): a fiscal year and a name make the budget and its first draft version in one step
 * (`budget.budget.create`, then `budget.version.create`), and the grid opens on it.
 */
export function NewBudgetButton() {
  const t = useTranslations('financeScreens');
  const te = useTranslations('errors');
  const { toast } = useToast();
  const router = useRouter();
  const [open, setOpen] = React.useState(false);
  const [pending, start] = React.useTransition();
  const year = Number(todayRiyadh().slice(0, 4)) + 1;
  const [fiscalYear, setFiscalYear] = React.useState(String(year));
  const [name, setName] = React.useState('');
  const [rateDate, setRateDate] = React.useState('');
  const ok = /^\d{4}$/.test(fiscalYear) && name.trim().length > 0;
  const create = () =>
    start(async () => {
      const b = await financeAction(
        'createBudget',
        { fiscalYear: Number(fiscalYear), name: name.trim() },
        crypto.randomUUID(),
      );
      const budgetId = b.ok ? (b.data as { id?: string } | undefined)?.id : undefined;
      const v = budgetId
        ? await financeAction(
            'createBudgetVersion',
            {
              budgetId,
              kind: 'original',
              validFrom: `${fiscalYear}-01-01`,
              rateDate: rateDate || `${fiscalYear}-01-01`,
            },
            crypto.randomUUID(),
          )
        : b;
      if (!v.ok) {
        toast({ title: te((v.code ?? 'failed') as 'failed'), description: v.message, tone: 'error' });
        return;
      }
      toast({ title: t('budgetCreated'), tone: 'success' });
      setOpen(false);
      const versionId = (v.data as { id?: string } | undefined)?.id;
      router.push(versionId ? `/budgets/grid?version=${versionId}` : '/budgets');
    });
  return (
    <>
      <Button variant="primary" onClick={() => setOpen(true)}>
        <Plus aria-hidden="true" />
        {t('budgetNew')}
      </Button>
      <Dialog open={open} onOpenChange={setOpen}>
        <DialogContent closeLabel={t('cancel')}>
          <DialogHeader>
            <DialogTitle>{t('budgetNew')}</DialogTitle>
            <DialogDescription>{t('budgetNewText')}</DialogDescription>
          </DialogHeader>
          <div className="flex flex-col gap-3">
            <Field id="nb-year" label={t('budgetYear')} required>
              <Input
                inputMode="numeric"
                maxLength={4}
                value={fiscalYear}
                onChange={(e) => setFiscalYear(e.target.value)}
              />
            </Field>
            <Field id="nb-name" label={t('budgetName')} required>
              <Input value={name} onChange={(e) => setName(e.target.value)} />
            </Field>
            <Field id="nb-rate" label={t('budgetRateDate')} hint={t('budgetRateDateHint')}>
              <Input type="date" value={rateDate} onChange={(e) => setRateDate(e.target.value)} />
            </Field>
          </div>
          <DialogFooter>
            <Button variant="ghost" onClick={() => setOpen(false)}>
              {t('cancel')}
            </Button>
            <Button variant="primary" disabled={pending || !ok} onClick={create}>
              {t('budgetCreate')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  );
}

/** A new forecast version of a budget (`budget.version.create`), opened in the grid. */
export function NewForecastButton({ budgetId, fiscalYear }: { budgetId: string; fiscalYear: number }) {
  const t = useTranslations('financeScreens');
  const te = useTranslations('errors');
  const { toast } = useToast();
  const router = useRouter();
  const [pending, start] = React.useTransition();
  return (
    <Button
      size="sm"
      variant="soft"
      disabled={pending}
      onClick={() =>
        start(async () => {
          const today = todayRiyadh();
          const r = await financeAction(
            'createBudgetVersion',
            { budgetId, kind: 'forecast', validFrom: today, rateDate: today },
            crypto.randomUUID(),
          );
          if (!r.ok) {
            toast({ title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' });
            return;
          }
          toast({ title: t('forecastCreated', { year: fiscalYear }), tone: 'success' });
          const id = (r.data as { id?: string } | undefined)?.id;
          router.push(id ? `/budgets/grid?version=${id}` : '/budgets');
        })
      }
    >
      {t('forecastNew')}
    </Button>
  );
}
