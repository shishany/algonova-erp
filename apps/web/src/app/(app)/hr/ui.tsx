'use client';
import { formatDate } from '@algonova/i18n';
import {
  Button,
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  useToast,
  type StatusTone,
} from '@algonova/ui';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { DocumentRow, EmployeeStatus } from '../../../lib/people';
import { usePreferences } from '../../providers';
import { hrAction, type HrCommand, type HrResult } from './actions';

/** Runs a People command and tells the person what happened; the error text comes from the catalogue, never from code. */
export function useHrAct() {
  const te = useTranslations('errors');
  const { toast } = useToast();
  const [pending, startTransition] = React.useTransition();
  const act = (name: HrCommand, input: unknown, doneTitle: string, after?: (r: HrResult) => void) =>
    startTransition(async () => {
      const r = await hrAction(name, input, crypto.randomUUID());
      toast(
        r.ok
          ? { title: doneTitle, tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), description: r.message, tone: 'error' },
      );
      after?.(r);
    });
  return { act, pending };
}

export const employeeTone: Record<EmployeeStatus, StatusTone> = {
  draft: 'neutral',
  active: 'success',
  on_notice: 'warning',
  left: 'neutral',
  cancelled: 'neutral',
};
export const employeeStatusKey = {
  draft: 'stDraft',
  active: 'stActive',
  on_notice: 'stOnNotice',
  left: 'stLeft',
  cancelled: 'stCancelled',
} as const;
export const documentTone: Record<DocumentRow['state'], StatusTone> = {
  valid: 'success',
  expiring: 'warning',
  lapsed: 'danger',
};
export const documentStateKey = { valid: 'docValid', expiring: 'docExpiring', lapsed: 'docLapsed' } as const;
export const changeKindKey = {
  increment: 'ckIncrement',
  promotion: 'ckPromotion',
  transfer: 'ckTransfer',
  renewal: 'ckRenewal',
  terms_change: 'ckTerms',
  conversion: 'ckConversion',
  pay_structure_change: 'ckPayStructure',
} as const;
export type ChangeKind = keyof typeof changeKindKey;
export const changeTone: Record<string, StatusTone> = {
  pending_approval: 'warning',
  approved: 'success',
  rejected: 'danger',
  cancelled: 'neutral',
};
export const changeStatusKey = {
  pending_approval: 'csPending',
  approved: 'csApproved',
  rejected: 'csRejected',
  cancelled: 'csCancelled',
} as const;

/** A date in the person's language, or a dash. */
export function useDate() {
  const { locale } = usePreferences();
  return (iso: string | null | undefined) => (iso ? formatDate(iso, { locale }) : '—');
}

/** A form in a dialog: title, the fields, Cancel and the one confirm button. */
export function FormDialog({
  open,
  title,
  confirm,
  pending,
  disabled,
  onClose,
  onConfirm,
  children,
}: {
  open: boolean;
  title: string;
  confirm: string;
  pending: boolean;
  disabled?: boolean;
  onClose: () => void;
  onConfirm: () => void;
  children: React.ReactNode;
}) {
  const t = useTranslations('people');
  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent closeLabel={t('cancel')}>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
        </DialogHeader>
        <div className="flex max-h-[60vh] flex-col gap-3 overflow-y-auto p-1">{children}</div>
        <DialogFooter>
          <Button variant="ghost" onClick={onClose}>
            {t('cancel')}
          </Button>
          <Button variant="primary" disabled={pending || disabled} onClick={onConfirm}>
            {confirm}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

/** Days left in words: "12 days left" or "3 days ago". */
export function useDaysLeft() {
  const t = useTranslations('people');
  return (d: number | null) =>
    d === null ? '—' : d >= 0 ? t('daysLeft', { count: d }) : t('daysAgo', { count: -d });
}
