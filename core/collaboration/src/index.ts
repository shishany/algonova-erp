import {
  CommandError,
  defineCommand,
  getPool,
  withActor,
  type Actor,
  type CommandContext,
} from '@algonova/kernel';
import { z } from 'zod';

// Collaboration (collaboration.md): comments, mentions, notes, attachment records, following. Every item points to its record by
// (entity_key, record_id) and carries the record's company, so row-level security applies. Reading an item also needs the
// right to open its record, checked through the entity's own table (and so its row scope).

const TABLE = /^[a-z_]+\.[a-z_]+$/;

/** The right to open a record, through the entity's own table under row-level security. */
export async function assertCanOpen(
  client: CommandContext['client'],
  entityKey: string,
  recordId: string,
): Promise<void> {
  const e = await client.query<{ table_name: string }>('select table_name from meta.entity where key = $1', [
    entityKey,
  ]);
  const table = e.rows[0]?.table_name;
  if (!table || !TABLE.test(table)) throw new CommandError('not_found', 'Unknown record type');
  const r = await client.query(`select 1 from ${table} where id = $1`, [recordId]);
  if (!r.rows[0]) throw new CommandError('not_found', 'The record does not exist or you cannot open it');
}

const record = { entity: z.string().regex(TABLE), recordId: z.string().uuid() };

async function ensureMembers(ctx: CommandContext, users: string[]): Promise<void> {
  if (users.length === 0) return;
  const { rows } = await ctx.client.query<{ user_id: string }>(
    `select user_id from core.membership where company_id = $1 and user_id = any($2) and active and status = 'active'`,
    [ctx.companyId, users],
  );
  if (rows.length !== new Set(users).size)
    throw new CommandError('validation', 'Every mention must be a person of this company');
}

/** Mentions notify; a mentioned person who cannot open the record is not notified (notifications.md §6 rule 2). */
async function recordMentions(
  ctx: CommandContext,
  p: { entity: string; recordId: string; commentId?: string; noteId?: string; mentions: string[] },
): Promise<void> {
  for (const user of new Set(p.mentions)) {
    await ctx.client.query(
      `insert into collab.mention (company_id, entity_key, record_id, comment_id, note_id, mentioned_user) values ($1,$2,$3,$4,$5,$6)`,
      [ctx.companyId, p.entity, p.recordId, p.commentId ?? null, p.noteId ?? null, user],
    );
    await ctx.emit('collab.mention.created', {
      entity: p.entity,
      recordId: p.recordId,
      user,
      commentId: p.commentId,
      noteId: p.noteId,
    });
  }
}

async function follow(ctx: CommandContext, entity: string, recordId: string, user: string): Promise<void> {
  await ctx.client.query(
    `insert into collab.follower (company_id, entity_key, record_id, user_id, last_seen_at) values ($1,$2,$3,$4,now())
     on conflict (company_id, entity_key, record_id, user_id) do update set active = true`,
    [ctx.companyId, entity, recordId, user],
  );
}

export const addComment = defineCommand({
  name: 'collab.comment.add',
  permission: 'collab.comment.create',
  schema: z.object({
    ...record,
    body: z.string().trim().min(1).max(10_000),
    parentId: z.string().uuid().optional(),
    mentions: z.array(z.string().uuid()).default([]),
  }),
  async handler(ctx, i) {
    await assertCanOpen(ctx.client, i.entity, i.recordId);
    if (i.parentId) {
      const p = await ctx.client.query<{ parent_id: string | null; record_id: string }>(
        'select parent_id, record_id from collab.comment where company_id=$1 and id=$2',
        [ctx.companyId, i.parentId],
      );
      if (!p.rows[0] || p.rows[0].record_id !== i.recordId)
        throw new CommandError('not_found', 'Unknown comment');
      if (p.rows[0].parent_id) throw new CommandError('validation', 'Replies are one level deep');
    }
    await ensureMembers(ctx, i.mentions);
    const r = await ctx.client.query<{ id: string }>(
      `insert into collab.comment (company_id, entity_key, record_id, parent_id, body) values ($1,$2,$3,$4,$5) returning id`,
      [ctx.companyId, i.entity, i.recordId, i.parentId ?? null, i.body],
    );
    const commentId = r.rows[0]!.id;
    await recordMentions(ctx, { entity: i.entity, recordId: i.recordId, commentId, mentions: i.mentions });
    await follow(ctx, i.entity, i.recordId, ctx.actor.userId);
    await ctx.emit('collab.comment.added', {
      entity: i.entity,
      recordId: i.recordId,
      commentId,
      by: ctx.actor.userId,
    });
    return { id: commentId };
  },
});

export const acknowledgeComment = defineCommand({
  name: 'collab.comment.acknowledge',
  permission: 'collab.comment.create',
  schema: z.object({ commentId: z.string().uuid() }),
  async handler(ctx, i) {
    const r = await ctx.client.query(
      `update collab.comment set acknowledged_by = array_append(acknowledged_by, $3::uuid) where company_id=$1 and id=$2 and not ($3::uuid = any (acknowledged_by)) returning id`,
      [ctx.companyId, i.commentId, ctx.actor.userId],
    );
    return { changed: r.rows.length > 0 };
  },
});

export const addNote = defineCommand({
  name: 'collab.note.add',
  permission: 'collab.note.create',
  schema: z.object({
    ...record,
    body: z.string().trim().min(1),
    visibility: z.enum(['private', 'shared']).default('private'),
    remindAt: z.string().optional(),
    mentions: z.array(z.string().uuid()).default([]),
  }),
  async handler(ctx, i) {
    await assertCanOpen(ctx.client, i.entity, i.recordId);
    if (i.mentions.length && i.visibility === 'private')
      throw new CommandError('validation', 'A private note cannot mention anyone');
    await ensureMembers(ctx, i.mentions);
    const r = await ctx.client.query<{ id: string }>(
      `insert into collab.note (company_id, entity_key, record_id, visibility, body, remind_at) values ($1,$2,$3,$4,$5,$6) returning id`,
      [ctx.companyId, i.entity, i.recordId, i.visibility, i.body, i.remindAt ?? null],
    );
    await recordMentions(ctx, {
      entity: i.entity,
      recordId: i.recordId,
      noteId: r.rows[0]!.id,
      mentions: i.mentions,
    });
    return { id: r.rows[0]!.id };
  },
});

export const completeNote = defineCommand({
  name: 'collab.note.done',
  permission: 'collab.note.edit',
  schema: z.object({ noteId: z.string().uuid() }),
  async handler(ctx, i) {
    const r = await ctx.client.query(
      `update collab.note set done_at = now() where company_id=$1 and id=$2 and created_by = auth.uid() and done_at is null returning id`,
      [ctx.companyId, i.noteId],
    );
    if (!r.rows[0]) throw new CommandError('not_found', 'Not your note, or already done');
    return { ok: true };
  },
});

/** Attachment categories set the allowed types and size (collaboration.md §3). */
export const ATTACHMENT_CATEGORIES: Record<string, { types: RegExp; maxBytes: number }> = {
  general: {
    types:
      /^(application\/pdf|image\/(png|jpeg)|text\/plain|application\/vnd\.openxmlformats-officedocument\..+)$/,
    maxBytes: 25 * 1024 * 1024,
  },
  image: { types: /^image\/(png|jpeg)$/, maxBytes: 10 * 1024 * 1024 },
  contract: { types: /^application\/pdf$/, maxBytes: 50 * 1024 * 1024 },
};

export const addAttachment = defineCommand({
  name: 'collab.attachment.add',
  permission: 'collab.attachment.create',
  schema: z.object({
    ...record,
    attachmentId: z.string().uuid().optional(),
    name: z.string().trim().min(1).max(255),
    category: z.string().default('general'),
    contentType: z.string(),
    sizeBytes: z.number().int().nonnegative(),
    sha256: z.string().regex(/^[0-9a-f]{64}$/),
    storagePath: z.string().min(1),
  }),
  async handler(ctx, i) {
    await assertCanOpen(ctx.client, i.entity, i.recordId);
    const cat = ATTACHMENT_CATEGORIES[i.category];
    if (!cat) throw new CommandError('validation', `Unknown category ${i.category}`);
    if (!cat.types.test(i.contentType))
      throw new CommandError('validation', `This category does not accept ${i.contentType}`);
    if (i.sizeBytes > cat.maxBytes)
      throw new CommandError('validation', 'The file is too large for this category');
    let id = i.attachmentId;
    let version = 1;
    if (id) {
      const cur = await ctx.client.query<{ current_version: number }>(
        `update collab.attachment set current_version = current_version + 1 where company_id=$1 and id=$2 and entity_key=$3 and record_id=$4 returning current_version`,
        [ctx.companyId, id, i.entity, i.recordId],
      );
      if (!cur.rows[0]) throw new CommandError('not_found', 'Unknown attachment');
      version = cur.rows[0].current_version;
    } else {
      const r = await ctx.client.query<{ id: string }>(
        `insert into collab.attachment (company_id, entity_key, record_id, category, name) values ($1,$2,$3,$4,$5) returning id`,
        [ctx.companyId, i.entity, i.recordId, i.category, i.name],
      );
      id = r.rows[0]!.id;
    }
    await ctx.client.query(
      `insert into collab.attachment_version (company_id, attachment_id, version_no, storage_path, size_bytes, content_type, sha256) values ($1,$2,$3,$4,$5,$6,$7)`,
      [ctx.companyId, id, version, i.storagePath, i.sizeBytes, i.contentType, i.sha256],
    );
    await ctx.emit('collab.attachment.added', {
      entity: i.entity,
      recordId: i.recordId,
      attachmentId: id,
      version,
    });
    return { id, version };
  },
});

export const setChecklistItem = defineCommand({
  name: 'collab.checklist.set',
  permission: 'collab.attachment.create',
  schema: z.object({
    ...record,
    name: z.object({ en: z.string().min(1), ar: z.string().min(1) }),
    state: z.enum(['required', 'received', 'not_needed']),
    attachmentId: z.string().uuid().optional(),
  }),
  async handler(ctx, i) {
    await assertCanOpen(ctx.client, i.entity, i.recordId);
    const r = await ctx.client.query<{ id: string }>(
      `insert into collab.checklist_item (company_id, entity_key, record_id, name_en, name_ar, state, attachment_id) values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [ctx.companyId, i.entity, i.recordId, i.name.en, i.name.ar, i.state, i.attachmentId ?? null],
    );
    return { id: r.rows[0]!.id };
  },
});

export const followRecord = defineCommand({
  name: 'collab.follow',
  permission: 'collab.follower.create',
  schema: z.object({ ...record, follow: z.boolean().default(true) }),
  async handler(ctx, i) {
    await assertCanOpen(ctx.client, i.entity, i.recordId);
    if (i.follow) await follow(ctx, i.entity, i.recordId, ctx.actor.userId);
    else
      await ctx.client.query(
        `update collab.follower set active = false where company_id=$1 and entity_key=$2 and record_id=$3 and user_id=auth.uid()`,
        [ctx.companyId, i.entity, i.recordId],
      );
    return { following: i.follow };
  },
});

export interface TimelineItem {
  kind: 'comment' | 'note' | 'attachment';
  id: string;
  at: string;
  by: string | null;
  body: string;
  parentId?: string | null;
  meta?: Record<string, unknown>;
}

/** The collaboration timeline of a record (collaboration.md §4): visible only to people who can open the record. */
export async function listTimeline(
  actor: Actor,
  companyId: string,
  entity: string,
  recordId: string,
): Promise<{ items: TimelineItem[]; unread: number }> {
  return withActor(getPool(), actor, companyId, async (client) => {
    await assertCanOpen(client, entity, recordId);
    const seen = await client.query<{ last_seen_at: string | null }>(
      `select last_seen_at from collab.follower where company_id=$1 and entity_key=$2 and record_id=$3 and user_id=auth.uid()`,
      [companyId, entity, recordId],
    );
    const c = await client.query(
      `select id, created_at, created_by, body, parent_id from collab.comment where company_id=$1 and entity_key=$2 and record_id=$3 and active`,
      [companyId, entity, recordId],
    );
    const n = await client.query(
      `select id, created_at, created_by, body, visibility from collab.note where company_id=$1 and entity_key=$2 and record_id=$3 and active`,
      [companyId, entity, recordId],
    );
    const a = await client.query(
      `select id, created_at, created_by, name, category, current_version from collab.attachment where company_id=$1 and entity_key=$2 and record_id=$3 and active`,
      [companyId, entity, recordId],
    );
    const items: TimelineItem[] = [
      ...c.rows.map((r) => ({
        kind: 'comment' as const,
        id: r.id,
        at: r.created_at.toISOString(),
        by: r.created_by,
        body: r.body,
        parentId: r.parent_id,
      })),
      ...n.rows.map((r) => ({
        kind: 'note' as const,
        id: r.id,
        at: r.created_at.toISOString(),
        by: r.created_by,
        body: r.body,
        meta: { visibility: r.visibility },
      })),
      ...a.rows.map((r) => ({
        kind: 'attachment' as const,
        id: r.id,
        at: r.created_at.toISOString(),
        by: r.created_by,
        body: r.name,
        meta: { category: r.category, version: r.current_version },
      })),
    ].sort((x, y) => x.at.localeCompare(y.at));
    const since = seen.rows[0]?.last_seen_at ? new Date(seen.rows[0].last_seen_at).toISOString() : null;
    const unread = since ? items.filter((i) => i.at > since && i.by !== actor.userId).length : 0;
    return { items, unread };
  });
}

export const COLLAB_EVENTS = [
  'collab.comment.added',
  'collab.mention.created',
  'collab.attachment.added',
] as const;
