'use client';
import {
  Button,
  Checkbox,
  Drawer,
  DrawerContent,
  DrawerDescription,
  DrawerTitle,
  EmptyState,
  PageHeader,
  Textarea,
  useToast,
} from '@algonova/ui';
import { CheckCircle2 } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { TaskRow } from '../../../lib/engine';
import { usePreferences } from '../../providers';
import { approveTaskAction, rejectTaskAction } from '../purchase-requests/actions';

type Preview = {
  fields: { code: string; label: string; type: string; valueList?: string }[];
  row: Record<string, unknown> | null;
};

/** My tasks: preview without leaving the list, approve or reject in one step, approve many at once. */
export function ApprovalsView({ tasks, previews }: { tasks: TaskRow[]; previews: Record<string, Preview> }) {
  const t = useTranslations('approvals');
  const te = useTranslations('errors');
  const { locale } = usePreferences();
  const { toast } = useToast();
  const [picked, setPicked] = React.useState<Set<string>>(new Set());
  const [open, setOpen] = React.useState<TaskRow | null>(null);
  const [reason, setReason] = React.useState('');
  const [pending, startTransition] = React.useTransition();
  const fmt = new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeZone: 'Asia/Riyadh' });

  const toggle = (id: string) =>
    setPicked((s) => {
      const n = new Set(s);
      if (n.has(id)) n.delete(id);
      else n.add(id);
      return n;
    });

  function approve(ids: string[]) {
    startTransition(async () => {
      let failed = 0;
      for (const id of ids) {
        const r = await approveTaskAction({ taskId: id }, crypto.randomUUID());
        if (!r.ok) failed += 1;
      }
      setPicked(new Set());
      setOpen(null);
      toast(
        failed
          ? { title: te('failed'), description: t('someFailed', { count: failed }), tone: 'error' }
          : { title: t('approved', { count: ids.length }), tone: 'success' },
      );
    });
  }
  function reject(task: TaskRow) {
    startTransition(async () => {
      const r = await rejectTaskAction({ taskId: task.id, reason }, crypto.randomUUID());
      if (r.ok) {
        setOpen(null);
        setReason('');
      }
      toast(
        r.ok
          ? { title: t('rejected'), tone: 'success' }
          : { title: te((r.code ?? 'failed') as 'failed'), tone: 'error' },
      );
    });
  }

  const preview = open ? previews[open.id] : undefined;
  const previewRow = preview?.row ?? null;
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title={t('title')}
        description={t('description', { count: tasks.length })}
        actions={
          <Button disabled={pending || picked.size === 0} onClick={() => approve([...picked])}>
            {t('approveSelected', { count: picked.size })}
          </Button>
        }
      />
      {tasks.length === 0 ? (
        <EmptyState icon={CheckCircle2} title={t('emptyTitle')} text={t('emptyText')} />
      ) : (
        <ul className="flex flex-col divide-y divide-line rounded-lg border border-line bg-surface">
          {tasks.map((task) => (
            <li key={task.id} className="flex items-center gap-3 p-3">
              <Checkbox
                checked={picked.has(task.id)}
                onCheckedChange={() => toggle(task.id)}
                aria-label={t('select', { title: task.title })}
              />
              <button
                type="button"
                className="flex min-w-0 flex-1 flex-col text-start"
                onClick={() => setOpen(task)}
              >
                <span className="truncate font-semibold">{task.title}</span>
                <span className="text-sm text-ink-muted">
                  {task.amount ? (
                    <bdi className="num">
                      {task.amount} {task.currency}
                    </bdi>
                  ) : null}
                  {task.dueAt ? <> · {t('due', { date: fmt.format(new Date(task.dueAt)) })}</> : null}
                </span>
              </button>
              <Button size="sm" disabled={pending} onClick={() => approve([task.id])}>
                {t('approve')}
              </Button>
            </li>
          ))}
        </ul>
      )}
      <Drawer open={!!open} onOpenChange={(o) => !o && setOpen(null)}>
        <DrawerContent closeLabel={t('close')}>
          <div className="flex flex-col gap-1 p-4">
            <DrawerTitle>{open?.title}</DrawerTitle>
            <DrawerDescription>{t('previewText')}</DrawerDescription>
          </div>
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 px-4 text-sm">
            {previewRow
              ? preview?.fields
                  .filter(
                    (f) =>
                      previewRow[f.code] !== undefined && previewRow[f.code] !== null && f.code !== 'custom',
                  )
                  .map((f) => (
                    <React.Fragment key={f.code}>
                      <dt className="text-ink-muted">{f.label}</dt>
                      <dd>
                        <bdi>{String(previewRow[f.code]).slice(0, 200)}</bdi>
                      </dd>
                    </React.Fragment>
                  ))
              : null}
          </dl>
          <div className="flex flex-col gap-3 p-4">
            <Textarea
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder={t('reasonPlaceholder')}
              aria-label={t('reason')}
            />
            <div className="flex gap-2">
              <Button disabled={pending} onClick={() => open && approve([open.id])}>
                {t('approve')}
              </Button>
              <Button
                variant="secondary"
                disabled={pending || !reason.trim()}
                onClick={() => open && reject(open)}
              >
                {t('reject')}
              </Button>
            </div>
          </div>
        </DrawerContent>
      </Drawer>
    </div>
  );
}
