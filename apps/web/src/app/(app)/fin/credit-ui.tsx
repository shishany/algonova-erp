'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  type StatusTone,
} from '@algonova/ui';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { CreditStatus, RiskClass } from '../../../lib/credit-screens';

/** Tones of the credit result: never colour alone, the chip always carries the word (ADR-0010). */
export const creditTone: Record<CreditStatus, StatusTone> = {
  ok: 'success',
  within_tolerance: 'warning',
  over_limit: 'danger',
  blocked: 'danger',
  no_limit: 'neutral',
};
export const creditKey = {
  ok: 'stOk',
  within_tolerance: 'stWithin',
  over_limit: 'stOver',
  blocked: 'stBlocked',
  no_limit: 'stNoLimit',
} as const;
export const classTone: Record<RiskClass, StatusTone> = {
  A: 'success',
  B: 'info',
  C: 'warning',
  D: 'danger',
  unrated: 'neutral',
};

/** A plain decimal with up to four places: the only text the money fields accept (CLAUDE.md rule 5). */
export const isAmount = (v: string) => /^\d+(\.\d{1,4})?$/.test(v.trim());
/** A calendar date as `YYYY-MM-DD`. */
export const isDate = (v: string) => /^\d{4}-\d{2}-\d{2}$/.test(v);

/** Adds days to a `YYYY-MM-DD` date (calendar days, UTC, so it never moves with the clock of the machine). */
export function addDays(date: string, days: number): string {
  const d = new Date(`${date}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/** A dialog with a form body: a title, optional plain text, the fields as children and one confirm button. */
export function FormDialog({
  open,
  title,
  text,
  confirm,
  pending,
  disabled,
  onClose,
  onConfirm,
  children,
}: {
  open: boolean;
  title: string;
  text?: string;
  confirm: string;
  pending: boolean;
  disabled?: boolean;
  onClose: () => void;
  onConfirm: () => void;
  children: React.ReactNode;
}) {
  const t = useTranslations('creditScreens');
  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent closeLabel={t('cancel')}>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {text ? <DialogDescription>{text}</DialogDescription> : null}
        </DialogHeader>
        <div className="flex flex-col gap-3">{children}</div>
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

/** "Class A" or "Class Unrated": the class code is a letter, or the word for a customer nobody has rated yet. */
export function useClassLabel() {
  const t = useTranslations('creditScreens');
  return (c: RiskClass) => t('classLabel', { class: c === 'unrated' ? t('unrated') : c });
}
