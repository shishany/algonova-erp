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
  Textarea,
  useToast,
} from '@algonova/ui';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { usePreferences } from '../../providers';
import { financeAction, type ActionResult, type FinanceCommand } from './actions';

/** Today's date in Riyadh, as `YYYY-MM-DD` (CLAUDE.md rule 6: business dates are in Riyadh time). */
export const todayRiyadh = () =>
  new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Riyadh', dateStyle: 'short' }).format(new Date());

/** The name to show in the person's language. */
export function useLocalName() {
  const { locale } = usePreferences();
  return (en: string | null, ar: string | null) => (locale === 'ar' ? (ar ?? en ?? '—') : (en ?? ar ?? '—'));
}

/** Runs a command and tells the person what happened; the error text comes from the catalogue, never from code. */
export function useAct() {
  const te = useTranslations('errors');
  const { toast } = useToast();
  const [pending, startTransition] = React.useTransition();
  const act = (name: FinanceCommand, input: unknown, doneTitle: string, after?: (r: ActionResult) => void) =>
    startTransition(async () => {
      const r = await financeAction(name, input, crypto.randomUUID());
      toast(
        r.ok
          ? { title: doneTitle, tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
      after?.(r);
    });
  return { act, pending };
}

/** A dialog that asks for a reason of at least three characters, then runs `onConfirm(reason)`. */
export function ReasonDialog({
  open,
  title,
  text,
  label,
  confirm,
  pending,
  onClose,
  onConfirm,
}: {
  open: boolean;
  title: string;
  text?: string;
  label: string;
  confirm: string;
  pending: boolean;
  onClose: () => void;
  onConfirm: (reason: string) => void;
}) {
  const t = useTranslations('financeScreens');
  const [reason, setReason] = React.useState('');
  React.useEffect(() => {
    if (!open) setReason('');
  }, [open]);
  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent closeLabel={t('cancel')}>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {text ? <DialogDescription>{text}</DialogDescription> : null}
        </DialogHeader>
        <Field id="reason" label={label} required>
          <Textarea value={reason} onChange={(e) => setReason(e.target.value)} />
        </Field>
        <DialogFooter>
          <Button variant="ghost" onClick={onClose}>
            {t('cancel')}
          </Button>
          <Button
            variant="primary"
            disabled={pending || reason.trim().length < 3}
            onClick={() => onConfirm(reason.trim())}
          >
            {confirm}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

/** A small label and value pair used inside cards. */
export function Fact({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div>
      <dt className="text-ink-muted">{label}</dt>
      <dd className="num font-semibold text-ink">{children}</dd>
    </div>
  );
}

/** Adds up amounts per currency (no total ever crosses currencies — CLAUDE.md rule 5). Exact to four places. */
export function sumByCurrency(
  items: { amount: string; currency: string }[],
): { currency: string; amount: string }[] {
  const m = new Map<string, bigint>();
  for (const i of items) {
    const [w = '0', f = ''] = i.amount.split('.');
    const neg = w.startsWith('-');
    const v = BigInt(w.replace('-', '') + f.padEnd(4, '0').slice(0, 4)) * (neg ? -1n : 1n);
    m.set(i.currency, (m.get(i.currency) ?? 0n) + v);
  }
  return [...m.entries()].map(([currency, v]) => {
    const neg = v < 0n;
    const a = (neg ? -v : v).toString().padStart(5, '0');
    return { currency, amount: `${neg ? '-' : ''}${a.slice(0, -4)}.${a.slice(-4)}` };
  });
}
