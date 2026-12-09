import { CommandError, defineCommand, getPool, withActor, type Actor } from '@algonova/kernel';
import type pg from 'pg';
import { z } from 'zod';

export * from './engine';

export interface CategoryDef {
  key: string;
  module: string;
  name: { en: string; ar: string };
  mandatory?: boolean;
  defaultChannels?: ('in_app' | 'email' | 'push' | 'sms' | 'whatsapp')[];
}
const categories = new Map<string, CategoryDef>();
/** A module declares the categories it uses (notifications.md §3). */
export function defineCategory(def: CategoryDef): CategoryDef {
  categories.set(def.key, def);
  return def;
}

// Categories the engine itself and the core services use. Approvals assigned to me, security alerts and system notices are
// mandatory: they cannot be switched off in-app (decision 3).
defineCategory({
  key: 'approvals',
  module: 'workflow',
  name: { en: 'Approvals', ar: 'الاعتمادات' },
  mandatory: true,
  defaultChannels: ['in_app', 'email', 'push'],
});
defineCategory({
  key: 'mentions',
  module: 'collab',
  name: { en: 'Mentions', ar: 'الإشارات' },
  defaultChannels: ['in_app', 'email'],
});
defineCategory({
  key: 'assignments',
  module: 'workflow',
  name: { en: 'Assignments', ar: 'التكليفات' },
  defaultChannels: ['in_app', 'email'],
});
defineCategory({
  key: 'due_dates',
  module: 'core',
  name: { en: 'Due dates', ar: 'تواريخ الاستحقاق' },
  defaultChannels: ['in_app', 'email'],
});
defineCategory({
  key: 'record_updates',
  module: 'core',
  name: { en: 'Record updates', ar: 'تحديثات السجلات' },
  defaultChannels: ['in_app'],
});
defineCategory({
  key: 'security',
  module: 'identity',
  name: { en: 'Security alerts', ar: 'تنبيهات الأمان' },
  mandatory: true,
  defaultChannels: ['in_app', 'email'],
});
defineCategory({
  key: 'system',
  module: 'core',
  name: { en: 'System notices', ar: 'إشعارات النظام' },
  mandatory: true,
  defaultChannels: ['in_app'],
});
defineCategory({
  key: 'digest',
  module: 'notify',
  name: { en: 'Daily summary', ar: 'الملخص اليومي' },
  defaultChannels: ['email'],
});

export async function syncCategories(admin: pg.Pool): Promise<void> {
  for (const c of categories.values()) {
    await admin.query(
      `insert into notify.category (key, module, name_en, name_ar, mandatory, default_channels) values ($1,$2,$3,$4,$5,$6)
       on conflict (key) do update set module=excluded.module, name_en=excluded.name_en, name_ar=excluded.name_ar, mandatory=excluded.mandatory, default_channels=excluded.default_channels`,
      [c.key, c.module, c.name.en, c.name.ar, !!c.mandatory, c.defaultChannels ?? ['in_app']],
    );
  }
}

export interface DefaultTemplate {
  key: string;
  subject: { en: string; ar: string };
  body: { en: string; ar: string };
}
export interface DefaultRule {
  key: string;
  name: { en: string; ar: string };
  category: string;
  event: string;
  entity?: string;
  condition?: unknown;
  recipients: unknown[];
  template: string;
  channels: string[];
  urgent?: boolean;
}
const defaults: { templates: DefaultTemplate[]; rules: DefaultRule[] } = { templates: [], rules: [] };
/** Modules deliver read-only default rules and templates; a company copies and adjusts them (§5). */
export function defineDefaults(d: { templates?: DefaultTemplate[]; rules?: DefaultRule[] }): void {
  defaults.templates.push(...(d.templates ?? []));
  defaults.rules.push(...(d.rules ?? []));
}

defineDefaults({
  templates: [
    {
      key: 'workflow_task_assigned',
      subject: { en: 'Approval needed: {{record.title}}', ar: 'مطلوب اعتماد: {{record.title}}' },
      body: {
        en: 'Hello {{recipient.name}}, {{record.title}} is waiting for your approval. Open it: {{link}}',
        ar: 'مرحبًا {{recipient.name}}، {{record.title}} بانتظار اعتمادك. افتحه: {{link}}',
      },
    },
    {
      key: 'collab_mention',
      subject: { en: 'You were mentioned on {{record.title}}', ar: 'تمت الإشارة إليك في {{record.title}}' },
      body: {
        en: 'Hello {{recipient.name}}, a colleague mentioned you. Open it: {{link}}',
        ar: 'مرحبًا {{recipient.name}}، أشار إليك زميل. افتحه: {{link}}',
      },
    },
    {
      key: 'workflow_decided',
      subject: { en: '{{record.title}} was decided', ar: 'تم البت في {{record.title}}' },
      body: {
        en: 'Hello {{recipient.name}}, there is an update on {{record.title}}. Open it: {{link}}',
        ar: 'مرحبًا {{recipient.name}}، هناك تحديث على {{record.title}}. افتحه: {{link}}',
      },
    },
    {
      key: 'workflow_sla_breached',
      subject: { en: 'Overdue approval: {{record.title}}', ar: 'اعتماد متأخر: {{record.title}}' },
      body: {
        en: 'Hello {{recipient.name}}, {{record.title}} is overdue for your decision. Open it: {{link}}',
        ar: 'مرحبًا {{recipient.name}}، {{record.title}} تأخر قرارك. افتحه: {{link}}',
      },
    },
  ],
  rules: [
    {
      key: 'approval_task_assigned',
      name: { en: 'Approval assigned to me', ar: 'اعتماد مُسند إلي' },
      category: 'approvals',
      event: 'workflow.task.created',
      recipients: [{ kind: 'payload', key: 'assignee' }],
      template: 'workflow_task_assigned',
      channels: ['in_app', 'email', 'push'],
    },
    {
      key: 'mention_created',
      name: { en: 'I was mentioned', ar: 'تمت الإشارة إلي' },
      category: 'mentions',
      event: 'collab.mention.created',
      recipients: [{ kind: 'payload', key: 'user' }],
      template: 'collab_mention',
      channels: ['in_app', 'email'],
    },
    {
      key: 'approval_approved',
      name: { en: 'My request was approved', ar: 'تمت الموافقة على طلبي' },
      category: 'record_updates',
      event: 'workflow.approved',
      recipients: [{ kind: 'payload', key: 'requester' }],
      template: 'workflow_decided',
      channels: ['in_app', 'email'],
    },
    {
      key: 'approval_rejected',
      name: { en: 'My request was rejected', ar: 'تم رفض طلبي' },
      category: 'record_updates',
      event: 'workflow.rejected',
      recipients: [{ kind: 'payload', key: 'requester' }],
      template: 'workflow_decided',
      channels: ['in_app', 'email'],
    },
    {
      key: 'approval_overdue',
      name: { en: 'My approval is overdue', ar: 'اعتمادي متأخر' },
      category: 'approvals',
      event: 'workflow.sla.breached',
      recipients: [{ kind: 'payload', key: 'assignee' }],
      template: 'workflow_sla_breached',
      channels: ['in_app', 'email'],
      urgent: true,
    },
  ],
});

/** Copies the delivered templates and rules into a company, once. Administrator connection. */
export async function provisionNotifyDefaults(admin: pg.Pool, companyId: string): Promise<number> {
  let n = 0;
  for (const t of defaults.templates) {
    const r = await admin.query(
      `insert into notify.template (company_id, key, subject_en, subject_ar, body_en, body_ar, source) values ($1,$2,$3,$4,$5,$6,'seed') on conflict (company_id, key) do nothing`,
      [companyId, t.key, t.subject.en, t.subject.ar, t.body.en, t.body.ar],
    );
    n += r.rowCount ?? 0;
  }
  for (const r of defaults.rules) {
    const x = await admin.query(
      `insert into notify.rule (company_id, key, name_en, name_ar, category, trigger_kind, event_key, entity_key, condition, recipients, template_key, channels, urgent, source)
       values ($1,$2,$3,$4,$5,'event',$6,$7,$8,$9,$10,$11,$12,'seed') on conflict (company_id, key) do nothing`,
      [
        companyId,
        r.key,
        r.name.en,
        r.name.ar,
        r.category,
        r.event,
        r.entity ?? null,
        r.condition ? JSON.stringify(r.condition) : null,
        JSON.stringify(r.recipients),
        r.template,
        r.channels,
        !!r.urgent,
      ],
    );
    n += x.rowCount ?? 0;
  }
  return n;
}

// ---------------------------------------------------------------------------------------------------------------
// Commands (a person's own bell and preferences; rules and templates for administrators).
const bilingual = z.object({ en: z.string().trim().min(1), ar: z.string().trim().min(1) });

export const markRead = defineCommand({
  name: 'notify.message.read',
  permission: 'notify.message.edit',
  schema: z.object({ messageId: z.string().uuid().optional(), all: z.boolean().default(false) }),
  async handler(ctx, i) {
    const r = await ctx.client.query(
      `update notify.message set read_at = now(), status = case when status = 'delivered' then 'read' else status end
        where company_id = $1 and user_id = auth.uid() and channel = 'in_app' and read_at is null and ($2::uuid is null or id = $2)
          and ($3 or $2::uuid is not null) returning id`,
      [ctx.companyId, i.messageId ?? null, i.all],
    );
    return { read: r.rows.length };
  },
});

export const setPreference = defineCommand({
  name: 'notify.preference.set',
  permission: 'notify.preference.edit',
  schema: z.object({
    category: z.string(),
    channels: z.array(z.enum(['in_app', 'email', 'push', 'sms', 'whatsapp'])),
    digestOn: z.boolean().optional(),
    digestTime: z
      .string()
      .regex(/^\d{2}:\d{2}$/)
      .optional(),
  }),
  async handler(ctx, i) {
    const cat = await ctx.client.query<{ mandatory: boolean }>(
      'select mandatory from notify.category where key = $1',
      [i.category],
    );
    if (!cat.rows[0]) throw new CommandError('validation', 'Unknown category');
    // A mandatory category cannot be switched off in-app; the person may choose the other channels (§4.5).
    const channels =
      cat.rows[0].mandatory && !i.channels.includes('in_app') ? ['in_app', ...i.channels] : i.channels;
    await ctx.client.query(
      `insert into notify.preference (company_id, user_id, category, channels, digest_on, digest_time) values ($1, auth.uid(), $2, $3, coalesce($4, true), $5)
       on conflict (company_id, user_id, category) do update set channels = excluded.channels, digest_on = coalesce($4, notify.preference.digest_on), digest_time = coalesce($5, notify.preference.digest_time), active = true`,
      [ctx.companyId, i.category, channels, i.digestOn ?? null, i.digestTime ?? null],
    );
    return { channels };
  },
});

export const upsertTemplate = defineCommand({
  name: 'notify.template.upsert',
  permission: 'notify.template.edit',
  schema: z.object({ key: z.string().regex(/^[a-z_]+$/), subject: bilingual, body: bilingual }),
  async handler(ctx, i) {
    // A template missing either language cannot be published (§6 rule 3): the schema already requires both.
    await ctx.client.query(
      `insert into notify.template (company_id, key, subject_en, subject_ar, body_en, body_ar) values ($1,$2,$3,$4,$5,$6)
       on conflict (company_id, key) do update set subject_en=excluded.subject_en, subject_ar=excluded.subject_ar, body_en=excluded.body_en, body_ar=excluded.body_ar`,
      [ctx.companyId, i.key, i.subject.en, i.subject.ar, i.body.en, i.body.ar],
    );
    return { ok: true };
  },
});

export const upsertRule = defineCommand({
  name: 'notify.rule.upsert',
  permission: 'notify.rule.edit',
  schema: z.object({
    key: z.string().regex(/^[a-z_]+$/),
    name: bilingual,
    category: z.string(),
    triggerKind: z.enum(['event', 'date_offset']),
    eventKey: z.string().optional(),
    entityKey: z.string().optional(),
    dateField: z
      .string()
      .regex(/^[a-z_]+$/)
      .optional(),
    offsets: z
      .array(
        z.object({
          days: z.number().int().min(0),
          business: z.boolean().optional(),
          direction: z.enum(['before', 'after']).optional(),
        }),
      )
      .optional(),
    condition: z.unknown().optional(),
    recipients: z.array(z.record(z.string(), z.unknown())).min(1),
    template: z.string(),
    channels: z.array(z.enum(['in_app', 'email', 'push', 'sms', 'whatsapp'])).min(1),
    urgent: z.boolean().default(false),
    dedupMinutes: z.number().int().min(0).default(10),
  }),
  async handler(ctx, i) {
    const t = await ctx.client.query(
      'select 1 from notify.template where company_id = $1 and key = $2 and active',
      [ctx.companyId, i.template],
    );
    if (!t.rows[0]) throw new CommandError('validation', 'The template does not exist');
    await ctx.client.query(
      `insert into notify.rule (company_id, key, name_en, name_ar, category, trigger_kind, event_key, entity_key, date_field, offsets, condition, recipients, template_key, channels, urgent, dedup_minutes)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
       on conflict (company_id, key) do update set name_en=excluded.name_en, name_ar=excluded.name_ar, category=excluded.category, trigger_kind=excluded.trigger_kind,
         event_key=excluded.event_key, entity_key=excluded.entity_key, date_field=excluded.date_field, offsets=excluded.offsets, condition=excluded.condition,
         recipients=excluded.recipients, template_key=excluded.template_key, channels=excluded.channels, urgent=excluded.urgent, dedup_minutes=excluded.dedup_minutes`,
      [
        ctx.companyId,
        i.key,
        i.name.en,
        i.name.ar,
        i.category,
        i.triggerKind,
        i.eventKey ?? null,
        i.entityKey ?? null,
        i.dateField ?? null,
        i.offsets ? JSON.stringify(i.offsets) : null,
        i.condition ? JSON.stringify(i.condition) : null,
        JSON.stringify(i.recipients),
        i.template,
        i.channels,
        i.urgent,
        i.dedupMinutes,
      ],
    );
    return { ok: true };
  },
});

export interface BellItem {
  id: string;
  subject: string;
  body: string;
  category: string;
  entity: string | null;
  recordId: string | null;
  read: boolean;
  at: string;
}

/** The bell: in-app messages of the signed-in person, newest first, with the unread count. The bell keeps 90 days (§4.4). */
export async function listBell(
  actor: Actor,
  companyId: string,
  limit = 30,
): Promise<{ items: BellItem[]; unread: number }> {
  return withActor(getPool(), actor, companyId, async (client) => {
    const r = await client.query(
      `select id, subject, body, category, entity_key, record_id, read_at, created_at from notify.message
        where company_id = $1 and user_id = auth.uid() and channel = 'in_app' and created_at > now() - interval '90 days'
        order by created_at desc limit $2`,
      [companyId, limit],
    );
    const u = await client.query<{ n: string }>(
      `select count(*) as n from notify.message where company_id = $1 and user_id = auth.uid() and channel = 'in_app' and read_at is null`,
      [companyId],
    );
    return {
      items: r.rows.map((x) => ({
        id: x.id,
        subject: x.subject,
        body: x.body,
        category: x.category,
        entity: x.entity_key,
        recordId: x.record_id,
        read: !!x.read_at,
        at: x.created_at.toISOString(),
      })),
      unread: Number(u.rows[0]!.n),
    };
  });
}
