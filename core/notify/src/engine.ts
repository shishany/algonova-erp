import { createHash, randomBytes } from 'node:crypto';
import { smtpAdapter } from './smtp';
import { addBusinessDays, evaluateCondition, type Condition } from '@algonova/expression';
import { CommandError, executeCommand, withActor, type Actor, type CommandContext } from '@algonova/kernel';
import type pg from 'pg';

// Notifications (notifications.md): modules publish events through the outbox; rules decide who hears about them, when and how.
// This file is the rule engine, the delivery queue, the digest and the one-tap links. Nothing here sends directly from a module.

export type Channel = 'in_app' | 'email' | 'push' | 'sms' | 'whatsapp';
export type Language = 'en' | 'ar';

export type Resolver =
  | { kind: 'payload'; key: string }
  | { kind: 'field'; field: string }
  | { kind: 'role'; role: string }
  | { kind: 'followers' }
  | { kind: 'user'; userId: string };

export interface RuleRow {
  id: string;
  company_id: string;
  key: string;
  category: string;
  trigger_kind: 'event' | 'schedule' | 'date_offset';
  event_key: string | null;
  date_field: string | null;
  offsets: { days: number; business?: boolean; direction?: 'before' | 'after' }[] | null;
  entity_key: string | null;
  condition: Condition | null;
  recipients: Resolver[];
  template_key: string;
  channels: Channel[];
  urgent: boolean;
  dedup_minutes: number;
  stats: Record<string, number>;
}

export interface Adapters {
  /** Email through the company's sender identity. In development: the local mail catcher (decision 1). */
  email?: (m: { to: string; subject: string; body: string; from: string }) => Promise<{ providerId: string }>;
  push?: (m: { userId: string; title: string; body: string }) => Promise<{ providerId: string }>;
  sms?: (m: { to: string; body: string }) => Promise<{ providerId: string }>;
  whatsapp?: (m: { to: string; body: string }) => Promise<{ providerId: string }>;
}

const RIYADH_OFFSET_HOURS = 3; // Riyadh has no daylight saving; storage is UTC, schedules are Riyadh (§6 rule 7).

export const riyadhDate = (d: Date): string =>
  new Date(d.getTime() + RIYADH_OFFSET_HOURS * 3_600_000).toISOString().slice(0, 10);
const riyadhMinutes = (d: Date): number => {
  const x = new Date(d.getTime() + RIYADH_OFFSET_HOURS * 3_600_000);
  return x.getUTCHours() * 60 + x.getUTCMinutes();
};
const riyadhWeekday = (d: Date): number =>
  new Date(d.getTime() + RIYADH_OFFSET_HOURS * 3_600_000).getUTCDay();

// ---------------------------------------------------------------------------------------------------------------
// Templates.
export function renderTemplate(
  text: string,
  ctx: {
    record: Record<string, unknown>;
    hidden: ReadonlySet<string>;
    recipient: { name: string };
    link: string;
  },
): string {
  return text.replace(/\{\{\s*([a-z_.]+)\s*\}\}/gi, (_m, path: string) => {
    const [head, field] = path.split('.');
    if (head === 'link') return ctx.link;
    if (head === 'recipient') return field === 'name' ? ctx.recipient.name : '—';
    if (head === 'record' && field) {
      // A placeholder for a field the recipient may not see renders as a dash (§4.1 step 5, check 2).
      if (ctx.hidden.has(field)) return '—';
      const v = ctx.record[field];
      return v === null || v === undefined || v === '' ? '—' : String(v);
    }
    return '—';
  });
}

interface Person {
  id: string;
  name: string;
  email: string | null;
  language: Language;
}

async function loadPerson(admin: pg.Pool, companyId: string, userId: string): Promise<Person | null> {
  const { rows } = await admin.query(
    `select u.id, coalesce(nullif(u.display_name_en, ''), u.email) as name_en, coalesce(nullif(u.display_name_ar, ''), nullif(u.display_name_en, ''), u.email) as name_ar, u.email, u.language
       from core.app_user u join core.membership m on m.user_id = u.id and m.company_id = $1 and m.active and m.status = 'active'
      where u.id = $2 and u.active`,
    [companyId, userId],
  );
  const r = rows[0];
  if (!r) return null;
  const language: Language = r.language === 'en' ? 'en' : 'ar';
  return { id: r.id, name: language === 'ar' ? r.name_ar : r.name_en, email: r.email ?? null, language };
}

/** Rights before delivery: the record, as the recipient sees it under row-level security, and the fields hidden from them. */
async function recordAsRecipient(
  pool: pg.Pool,
  companyId: string,
  userId: string,
  entity: string,
  recordId: string,
): Promise<{ record: Record<string, unknown>; hidden: Set<string> } | null> {
  const actor: Actor = { userId, claims: { aal: 'aal2', aud: 'authenticated' } };
  try {
    return await withActor(pool, actor, companyId, async (client) => {
      const e = await client.query<{ table_name: string }>(
        'select table_name from meta.entity where key = $1',
        [entity],
      );
      const table = e.rows[0]?.table_name;
      if (!table || !/^[a-z_]+\.[a-z_]+$/.test(table)) return null;
      const r = await client.query(`select * from ${table} where id = $1`, [recordId]);
      if (!r.rows[0]) return null;
      const fr = await client.query<{ field_code: string; access: string }>(
        'select * from core.my_field_rights($1)',
        [entity],
      );
      return {
        record: r.rows[0] as Record<string, unknown>,
        hidden: new Set(fr.rows.filter((x) => x.access === 'hidden').map((x) => x.field_code)),
      };
    });
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Quiet hours (§4.5): SMS, WhatsApp and push wait until the quiet period ends; email and in-app are never held.
interface Quiet {
  from: number;
  to: number;
  days: number[];
}
async function quietHours(admin: pg.Pool, companyId: string, on: string): Promise<Quiet> {
  const { rows } = await admin.query(
    `select to_char(from_time, 'HH24:MI') as f, to_char(to_time, 'HH24:MI') as t, days from notify.quiet_hours
      where company_id = $1 and active and valid_from <= $2 and (valid_to is null or valid_to >= $2) order by valid_from desc limit 1`,
    [companyId, on],
  );
  const toMin = (s: string) => Number(s.slice(0, 2)) * 60 + Number(s.slice(3, 5));
  const r = rows[0];
  // Company default 22:00–07:00 Riyadh, and Friday.
  return r
    ? { from: toMin(r.f), to: toMin(r.t), days: r.days ?? [] }
    : { from: 22 * 60, to: 7 * 60, days: [5] };
}

/** When a held message may go: the end of the quiet period, or null when `now` is not quiet. */
export function quietUntil(q: Quiet, now: Date): Date | null {
  const m = riyadhMinutes(now);
  const inNight = q.from > q.to ? m >= q.from || m < q.to : m >= q.from && m < q.to;
  const inDay = q.days.includes(riyadhWeekday(now));
  if (!inNight && !inDay) return null;
  // Walk forward minute by minute in 15-minute steps to the first quiet-free moment (bounded: two days).
  let t = new Date(now.getTime());
  for (let i = 0; i < 4 * 48; i += 1) {
    t = new Date(t.getTime() + 15 * 60_000);
    const mm = riyadhMinutes(t);
    const night = q.from > q.to ? mm >= q.from || mm < q.to : mm >= q.from && mm < q.to;
    if (!night && !q.days.includes(riyadhWeekday(t))) return t;
  }
  return t;
}

// ---------------------------------------------------------------------------------------------------------------
// The rule engine (§4.1).
async function resolveUsers(
  admin: pg.Pool,
  rule: RuleRow,
  payload: Record<string, unknown>,
  record: Record<string, unknown> | null,
): Promise<string[]> {
  const out = new Set<string>();
  for (const r of rule.recipients) {
    if (r.kind === 'payload' && typeof payload[r.key] === 'string') out.add(payload[r.key] as string);
    else if (r.kind === 'field' && record && typeof record[r.field] === 'string')
      out.add(record[r.field] as string);
    else if (r.kind === 'user') out.add(r.userId);
    else if (r.kind === 'role') {
      const { rows } = await admin.query(
        `select distinct m.user_id from core.membership m join core.membership_role mr on mr.company_id = m.company_id and mr.membership_id = m.id and mr.active
           join core.role ro on ro.company_id = mr.company_id and ro.id = mr.role_id and ro.code = $2
          where m.company_id = $1 and m.active and m.status = 'active'`,
        [rule.company_id, r.role],
      );
      rows.forEach((x: { user_id: string }) => out.add(x.user_id));
    } else if (r.kind === 'followers' && record) {
      const { rows } = await admin.query(
        `select user_id from collab.follower where company_id = $1 and entity_key = $2 and record_id = $3 and active`,
        [rule.company_id, rule.entity_key, record.id],
      );
      rows.forEach((x: { user_id: string }) => out.add(x.user_id));
    }
  }
  return [...out];
}

async function channelsFor(
  admin: pg.Pool,
  rule: RuleRow,
  userId: string,
  category: { mandatory: boolean; default_channels: Channel[] },
): Promise<Channel[]> {
  const { rows } = await admin.query(
    `select channels from notify.preference where company_id = $1 and user_id = $2 and category = $3 and active`,
    [rule.company_id, userId, rule.category],
  );
  const wanted: Channel[] = rows[0]?.channels ?? category.default_channels;
  // The person's choice narrows the rule's channels; a mandatory category always arrives in-app (§4.5).
  const allowed = rule.channels.filter((c) => wanted.includes(c));
  if (category.mandatory && !allowed.includes('in_app')) allowed.push('in_app');
  return allowed;
}

export interface DispatchResult {
  events: number;
  queued: number;
  dropped: number;
  deduplicated: number;
}

/** Processes the pending outbox events: finds the company's event rules, resolves recipients and queues messages. */
export async function dispatchEvents(
  admin: pg.Pool,
  now: Date = new Date(),
  appUrl = 'http://localhost:3000',
): Promise<DispatchResult> {
  const res: DispatchResult = { events: 0, queued: 0, dropped: 0, deduplicated: 0 };
  const { rows: events } = await admin.query(
    `select id, company_id, event, payload from core.event_outbox where processed_at is null order by created_at limit 500`,
  );
  for (const ev of events as {
    id: string;
    company_id: string | null;
    event: string;
    payload: Record<string, unknown>;
  }[]) {
    res.events += 1;
    if (ev.company_id) {
      const { rows: rules } = await admin.query<RuleRow>(
        `select * from notify.rule where company_id = $1 and trigger_kind = 'event' and event_key = $2 and active
           and (valid_from is null or valid_from <= $3) and (valid_to is null or valid_to >= $3) order by order_no`,
        [ev.company_id, ev.event, riyadhDate(now)],
      );
      for (const rule of rules)
        await applyRule(admin, rule, { ...ev, company_id: ev.company_id }, res, now, appUrl);
    }
    await admin.query('update core.event_outbox set processed_at = now() where id = $1', [ev.id]);
  }
  return res;
}

async function applyRule(
  admin: pg.Pool,
  rule: RuleRow,
  ev: { company_id: string; event: string; payload: Record<string, unknown> },
  res: DispatchResult,
  now: Date,
  appUrl: string,
  dedupSuffix = '',
): Promise<void> {
  const entity = (ev.payload.documentType ?? ev.payload.entity ?? rule.entity_key) as string | null;
  const recordId = (ev.payload.documentId ?? ev.payload.recordId ?? ev.payload.id) as string | undefined;
  const tpl = (
    await admin.query(`select * from notify.template where company_id = $1 and key = $2 and active`, [
      rule.company_id,
      rule.template_key,
    ])
  ).rows[0];
  const category = (
    await admin.query(`select mandatory, default_channels from notify.category where key = $1`, [
      rule.category,
    ])
  ).rows[0] ?? { mandatory: false, default_channels: ['in_app'] };
  if (!tpl) return;

  // The condition reads the record as the system sees it (the recipient's own view decides what they may open).
  let recordForCondition: Record<string, unknown> | null = null;
  if (entity && recordId) {
    const e = await admin.query<{ table_name: string }>('select table_name from meta.entity where key = $1', [
      entity,
    ]);
    const table = e.rows[0]?.table_name;
    if (table && /^[a-z_]+\.[a-z_]+$/.test(table)) {
      recordForCondition =
        (
          await admin.query(`select * from ${table} where company_id = $1 and id = $2`, [
            rule.company_id,
            recordId,
          ])
        ).rows[0] ?? null;
    }
  }
  if (!evaluateCondition(rule.condition, { fields: { ...(recordForCondition ?? {}), ...ev.payload } }))
    return;

  const users = await resolveUsers(admin, rule, ev.payload, recordForCondition);
  let dropped = 0;
  for (const userId of users) {
    const person = await loadPerson(admin, rule.company_id, userId);
    if (!person) continue;
    let rendered: { record: Record<string, unknown>; hidden: Set<string> } | null = null;
    if (entity && recordId) {
      rendered = await recordAsRecipient(admin, rule.company_id, userId, entity, recordId);
      if (!rendered) {
        dropped += 1; // cannot open the record at the time of sending: dropped and counted (§4.1 step 3)
        res.dropped += 1;
        continue;
      }
    }
    const channels = await channelsFor(admin, rule, userId, category);
    const q = await quietHours(admin, rule.company_id, riyadhDate(now));
    const link = entity && recordId ? `${appUrl}/r/${entity}/${recordId}` : appUrl;
    const vars = {
      record: rendered?.record ?? {},
      hidden: rendered?.hidden ?? new Set<string>(),
      recipient: { name: person.name },
      link,
    };
    const subject = renderTemplate(person.language === 'ar' ? tpl.subject_ar : tpl.subject_en, vars);
    const body = renderTemplate(person.language === 'ar' ? tpl.body_ar : tpl.body_en, vars);
    for (const channel of channels) {
      const dedupKey = `${rule.key}|${recordId ?? ''}|${userId}|${channel}${dedupSuffix}`;
      const dup = await admin.query(
        `select 1 from notify.message where company_id = $1 and dedup_key = $2 and created_at > $3::timestamptz - make_interval(mins => $4) limit 1`,
        [rule.company_id, dedupKey, now.toISOString(), rule.dedup_minutes],
      );
      if (dup.rows[0]) {
        res.deduplicated += 1;
        continue;
      }
      const hold = ['push', 'sms', 'whatsapp'].includes(channel) && !rule.urgent ? quietUntil(q, now) : null;
      await admin.query(
        `insert into notify.message (company_id, rule_id, user_id, channel, language, entity_key, record_id, category, subject, body, dedup_key, status, next_try_at, urgent, source)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,'notify')`,
        [
          rule.company_id,
          rule.id,
          userId,
          channel,
          person.language,
          entity,
          recordId ?? null,
          rule.category,
          subject,
          body,
          dedupKey,
          hold ? 'held' : 'queued',
          (hold ?? now).toISOString(),
          rule.urgent,
        ],
      );
      res.queued += 1;
    }
  }
  if (dropped)
    await admin.query(
      `update notify.rule set stats = jsonb_set(stats, '{dropped}', to_jsonb(coalesce((stats ->> 'dropped')::int, 0) + $2)) where id = $1`,
      [rule.id, dropped],
    );
}

// ---------------------------------------------------------------------------------------------------------------
// Date-offset reminders (§4.2): "7 and 1 business days before a date", never twice for the same record, offset and date.
export async function planDateReminders(
  admin: pg.Pool,
  now: Date = new Date(),
  appUrl = 'http://localhost:3000',
): Promise<DispatchResult> {
  const res: DispatchResult = { events: 0, queued: 0, dropped: 0, deduplicated: 0 };
  const today = riyadhDate(now);
  const { rows: rules } = await admin.query<RuleRow>(
    `select * from notify.rule where trigger_kind = 'date_offset' and active`,
  );
  for (const rule of rules) {
    if (!rule.entity_key || !rule.date_field || !/^[a-z_]+$/.test(rule.date_field)) continue;
    const e = await admin.query<{ table_name: string }>('select table_name from meta.entity where key = $1', [
      rule.entity_key,
    ]);
    const table = e.rows[0]?.table_name;
    if (!table || !/^[a-z_]+\.[a-z_]+$/.test(table)) continue;
    const hol = await admin.query<{ v: string[] | null }>(
      `select core.config_value('calendar.holidays', $1, null) as v`,
      [rule.company_id],
    );
    const holidays = new Set(hol.rows[0]?.v ?? []);
    const { rows: records } = await admin.query(
      `select id, ${rule.date_field}::text as d from ${table} where company_id = $1 and active and ${rule.date_field} is not null`,
      [rule.company_id],
    );
    for (const rec of records as { id: string; d: string }[]) {
      for (const off of rule.offsets ?? []) {
        const sign = off.direction === 'after' ? 1 : -1;
        const sendOn = off.business
          ? addBusinessDays(rec.d, sign * off.days, holidays)
          : addBusinessDays(rec.d, 0, holidays) && shiftCalendar(rec.d, sign * off.days);
        if (sendOn !== today) continue;
        res.events += 1;
        await applyRule(
          admin,
          { ...rule, dedup_minutes: 60 * 24 * 365 },
          {
            company_id: rule.company_id,
            event: 'date_offset',
            payload: { documentType: rule.entity_key, documentId: rec.id },
          },
          res,
          now,
          appUrl,
          `|${off.days}${off.business ? 'b' : 'c'}${off.direction ?? 'before'}|${rec.d}`,
        );
      }
    }
  }
  return res;
}

function shiftCalendar(iso: string, days: number): string {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

// ---------------------------------------------------------------------------------------------------------------
// Delivery (§4.4): claim in batches, hand to the channel adapter, retry with back-off, then failed.
const BACKOFF_MINUTES = [1, 5, 30, 240];

export async function deliverQueued(
  admin: pg.Pool,
  adapters: Adapters,
  now: Date = new Date(),
): Promise<{ sent: number; failed: number; retried: number; held: number }> {
  const out = { sent: 0, failed: 0, retried: 0, held: 0 };
  const client = await admin.connect();
  try {
    await client.query('begin');
    const { rows } = await client.query(
      `select m.*, u.email from notify.message m left join core.app_user u on u.id = m.user_id
        where m.status in ('queued','held') and m.next_try_at <= $1 order by m.next_try_at limit 200 for update of m skip locked`,
      [now.toISOString()],
    );
    for (const m of rows) {
      if (m.channel === 'in_app') {
        await client.query(`update notify.message set status = 'delivered' where id = $1`, [m.id]);
        out.sent += 1;
        continue;
      }
      const q = await quietHours(admin, m.company_id, riyadhDate(now));
      const until = ['push', 'sms', 'whatsapp'].includes(m.channel) && !m.urgent ? quietUntil(q, now) : null;
      if (until) {
        await client.query(`update notify.message set status = 'held', next_try_at = $2 where id = $1`, [
          m.id,
          until.toISOString(),
        ]);
        out.held += 1;
        continue;
      }
      try {
        let providerId = '';
        if (m.channel === 'email') {
          if (!adapters.email || !m.email) throw new Error('No email adapter or address');
          providerId = (
            await adapters.email({
              to: m.email,
              subject: m.subject,
              body: m.body,
              from: 'noreply@algo-nova.com',
            })
          ).providerId;
        } else if (m.channel === 'push') {
          if (!adapters.push) throw new Error('No push adapter');
          providerId = (await adapters.push({ userId: m.user_id, title: m.subject, body: m.body }))
            .providerId;
        } else if (m.channel === 'sms') {
          if (!adapters.sms) throw new Error('No SMS provider is approved');
          providerId = (await adapters.sms({ to: m.external_address ?? '', body: m.body })).providerId;
        } else if (!adapters.whatsapp) throw new Error('No WhatsApp provider is approved');
        else
          providerId = (await adapters.whatsapp({ to: m.external_address ?? '', body: m.body })).providerId;
        await client.query(
          `update notify.message set status = 'sent', provider_id = $2, tries = tries + 1, error = null where id = $1`,
          [m.id, providerId],
        );
        out.sent += 1;
      } catch (e) {
        const tries = m.tries + 1;
        const back = BACKOFF_MINUTES[tries - 1];
        if (back === undefined) {
          await client.query(
            `update notify.message set status = 'failed', tries = $2, error = $3 where id = $1`,
            [m.id, tries, String((e as Error).message)],
          );
          await client.query(`select core.emit_event($1, 'notify.message.failed', $2)`, [
            m.company_id,
            JSON.stringify({ messageId: m.id, channel: m.channel }),
          ]);
          out.failed += 1;
        } else {
          await client.query(
            `update notify.message set status = 'queued', tries = $2, error = $3, next_try_at = $4 where id = $1`,
            [
              m.id,
              tries,
              String((e as Error).message),
              new Date(now.getTime() + back * 60_000).toISOString(),
            ],
          );
          out.retried += 1;
        }
      }
    }
    await client.query('commit');
  } catch (e) {
    await client.query('rollback').catch(() => undefined);
    throw e;
  } finally {
    client.release();
  }
  return out;
}

/** Retry from the delivery monitor: a failed message goes back to the queue (§8). */
export async function retryFailed(admin: pg.Pool, messageId: string, now: Date = new Date()): Promise<void> {
  await admin.query(
    `update notify.message set status = 'queued', tries = 0, error = null, next_try_at = $2 where id = $1 and status = 'failed'`,
    [messageId, now.toISOString()],
  );
}

/** A small SMTP sender for the local mail catcher (decision 1). */
export const localMailAdapter = (host = '127.0.0.1', port = 54324): NonNullable<Adapters['email']> =>
  smtpAdapter(host, port);

// ---------------------------------------------------------------------------------------------------------------
// The digest (§4.3): one message a day per person with what is due, from every module, including a Group section for
// people with the group permission (ADR-0010).
export interface GroupProvider {
  (
    companyIds: string[],
    userId: string,
  ): Promise<{ label: string; company: string; value: string; currency: string; rateDate: string }[]>;
}

export async function buildDigests(
  admin: pg.Pool,
  companyId: string,
  day: string,
  options: { hasGroupAccess?: (userId: string) => Promise<boolean>; groupProvider?: GroupProvider } = {},
): Promise<{ digests: number }> {
  const { rows: people } = await admin.query(
    `select m.user_id, u.language from core.membership m join core.app_user u on u.id = m.user_id
      where m.company_id = $1 and m.active and m.status = 'active' and u.active`,
    [companyId],
  );
  let digests = 0;
  for (const p of people as { user_id: string; language: Language }[]) {
    const pref = await admin.query(
      `select digest_on from notify.preference where company_id = $1 and user_id = $2 and category = 'digest' and active`,
      [companyId, p.user_id],
    );
    if (pref.rows[0] && pref.rows[0].digest_on === false) continue;
    const tasks = (
      await admin.query(
        `select t.id, t.title_en, t.title_ar, t.due_at from workflow.task t where t.company_id = $1 and t.assignee_user = $2 and t.status in ('open','claimed') and (t.snoozed_until is null or t.snoozed_until <= now())`,
        [companyId, p.user_id],
      )
    ).rows;
    const mentions = (
      await admin.query(
        `select entity_key, record_id from collab.mention where company_id = $1 and mentioned_user = $2 and read_at is null`,
        [companyId, p.user_id],
      )
    ).rows;
    const items: { module: string; kind: string; id: string; title: string; overdue?: boolean }[] = [
      ...tasks.map((t) => ({
        module: 'workflow',
        kind: 'approval',
        id: t.id,
        title: p.language === 'ar' ? t.title_ar : t.title_en,
        overdue: !!t.due_at && new Date(t.due_at) < new Date(`${day}T00:00:00Z`),
      })),
      ...mentions.map((m) => ({ module: 'collab', kind: 'mention', id: m.record_id, title: m.entity_key })),
    ];
    let groupSection: unknown = null;
    if (options.hasGroupAccess && (await options.hasGroupAccess(p.user_id)) && options.groupProvider) {
      const g = await options.groupProvider([companyId], p.user_id);
      groupSection = g.length ? g : null;
    }
    if (items.length === 0 && !groupSection) continue;
    const exists = await admin.query(
      `select 1 from notify.digest_run where company_id = $1 and user_id = $2 and day = $3`,
      [companyId, p.user_id, day],
    );
    if (exists.rows[0]) continue;
    const lines = items.map(
      (i) => `- ${i.title}${i.overdue ? (p.language === 'ar' ? ' (متأخر)' : ' (overdue)') : ''}`,
    );
    const body = [p.language === 'ar' ? 'ملخصك اليومي' : 'Your daily summary', ...lines].join('\n');
    const msg = await admin.query<{ id: string }>(
      `insert into notify.message (company_id, user_id, channel, language, category, subject, body, dedup_key, source)
       values ($1,$2,'email',$3,'digest',$4,$5,$6,'notify') returning id`,
      [
        companyId,
        p.user_id,
        p.language,
        p.language === 'ar' ? 'ملخصك اليومي' : 'Your daily summary',
        body,
        `digest|${p.user_id}|${day}`,
      ],
    );
    await admin.query(
      `insert into notify.digest_run (company_id, user_id, day, items, group_section, message_id, source) values ($1,$2,$3,$4,$5,$6,'notify')`,
      [
        companyId,
        p.user_id,
        day,
        JSON.stringify(items),
        groupSection ? JSON.stringify(groupSection) : null,
        msg.rows[0]!.id,
      ],
    );
    digests += 1;
  }
  return { digests };
}

// ---------------------------------------------------------------------------------------------------------------
// One-tap links (§4.6): signed, single-use, tied to the task and the person, expire after 72 hours, below an amount.
const sha = (s: string) => createHash('sha256').update(s).digest('hex');

export async function issueOneTapLinks(
  ctx: CommandContext,
  taskId: string,
  userId: string,
  now: Date = new Date(),
): Promise<{ approve: string; reject: string }> {
  const out: Record<string, string> = {};
  for (const action of ['approve', 'reject'] as const) {
    const token = randomBytes(32).toString('base64url');
    await ctx.client.query(
      `insert into notify.one_tap_token (company_id, task_id, user_id, action, token_hash, expires_at) values ($1,$2,$3,$4,$5,$6)`,
      [
        ctx.companyId,
        taskId,
        userId,
        action,
        sha(token),
        new Date(now.getTime() + 72 * 3_600_000).toISOString(),
      ],
    );
    out[action] = token;
  }
  return out as { approve: string; reject: string };
}

export type OneTapResult =
  | { ok: true; action: 'approve' | 'reject' }
  | { ok: false; reason: 'unknown' | 'used' | 'expired' | 'above_limit' | 'failed'; message: string };

/**
 * Redeems a link. The token is the credential (bound to one task and one person); the action then runs as that person through
 * the same command and checks as in the app, with the channel `email link` in the audit log. Above the company's amount the
 * person must open the app (workflow decision 1).
 */
export async function redeemOneTap(
  admin: pg.Pool,
  pool: pg.Pool,
  token: string,
  run: {
    approve: (taskId: string) => Parameters<typeof executeCommand>[1];
    reject: (taskId: string) => Parameters<typeof executeCommand>[1];
  },
  now: Date = new Date(),
): Promise<OneTapResult> {
  const t = (await admin.query(`select * from notify.one_tap_token where token_hash = $1`, [sha(token)]))
    .rows[0];
  if (!t) return { ok: false, reason: 'unknown', message: 'This link is not valid' };
  if (t.used_at) return { ok: false, reason: 'used', message: 'This link was already used' };
  if (new Date(t.expires_at) < now) return { ok: false, reason: 'expired', message: 'This link has expired' };
  const inst = (
    await admin.query(
      `select i.context from workflow.task k join workflow.instance i on i.company_id = k.company_id and i.id = k.instance_id where k.company_id = $1 and k.id = $2`,
      [t.company_id, t.task_id],
    )
  ).rows[0];
  const limit = (
    await admin.query<{ v: Record<string, string> | null }>(
      `select core.config_value('notify.one_tap_max_amount', $1, null) as v`,
      [t.company_id],
    )
  ).rows[0]?.v;
  const amount = inst?.context?.fields?.netAmount as string | undefined;
  const currency = inst?.context?.currency as string | undefined;
  const max = currency && limit ? limit[currency] : undefined;
  // No limit configured, or an amount above it, or a currency without a limit: the person opens the app.
  if (max === undefined || (amount !== undefined && Number(amount) > Number(max)))
    return { ok: false, reason: 'above_limit', message: 'Please open the app to decide this one' };
  // Mark used first (single use), in the same statement that checks it is still unused.
  const claim = await admin.query(
    `update notify.one_tap_token set used_at = $2 where id = $1 and used_at is null returning id`,
    [t.id, now.toISOString()],
  );
  if (!claim.rows[0]) return { ok: false, reason: 'used', message: 'This link was already used' };
  const actor: Actor = {
    userId: t.user_id,
    claims: { aal: 'aal2', aud: 'authenticated', via: 'email_link' },
  };
  const command = t.action === 'approve' ? run.approve(t.task_id) : run.reject(t.task_id);
  const r = await executeCommand(pool, command as never, {
    actor,
    companyId: t.company_id,
    input:
      t.action === 'approve'
        ? { taskId: t.task_id }
        : { taskId: t.task_id, reason: 'Rejected by one-tap link' },
    idempotencyKey: `one-tap-${t.id}`,
    channel: 'email_link',
  });
  if (!r.ok) {
    await admin.query(`update notify.one_tap_token set used_at = null where id = $1`, [t.id]); // the decision did not happen
    return { ok: false, reason: 'failed', message: r.message };
  }
  return { ok: true, action: t.action };
}

export { CommandError };
