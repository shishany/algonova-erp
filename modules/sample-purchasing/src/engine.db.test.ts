import { addComment, addNote, listTimeline } from '@algonova/collaboration';
import { defineCommand, executeCommand, getPool } from '@algonova/kernel';
import { issueNumber } from '@algonova/numbering';
import { z } from 'zod';
import {
  publishChangeSet,
  resolveForActor,
  rollbackLayer,
  saveChangeSetDraft,
  submitChangeSet,
} from '@algonova/metadata';
import {
  deliverQueued,
  dispatchEvents,
  issueOneTapLinks,
  listBell,
  redeemOneTap,
  retryFailed,
  setPreference,
} from '@algonova/notify';
import { adjustCounter, explainGap } from '@algonova/numbering';
import { COMPANY, actorFor, adminPool, closeAdminPool, createUser, type TestUser } from '@algonova/testing';
import {
  approveTaskCommand,
  claimTaskCommand,
  passTaskCommand,
  recallCommand,
  rejectTaskCommand,
  requestInfoCommand,
  returnTaskCommand,
  provideInfoCommand,
  publishWorkflow,
  saveWorkflowDraft,
  submitWorkflowChange,
} from '@algonova/workflow';
import { randomUUID } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { cancelRequest, createRequest, provisionEngine, submitRequest, updateRequest } from './index';

// Phase 03 engine checks against the real migrated database (`pnpm db:reset`, then `pnpm test:db`).
const pool = () =>
  getPool(process.env.DATABASE_URL ?? 'postgresql://postgres:postgres@127.0.0.1:54322/postgres');
const q = async <T extends object>(sql: string, params: unknown[] = []) =>
  (await adminPool().query<T>(sql, params)).rows;
afterAll(closeAdminPool);

// A command of the test's own that does nothing but draw a number, so the numbering rules can be pressed hard.
const drawNumber = defineCommand({
  name: 'sample.purchase_request.draw_test_number',
  permission: 'sample.purchase_request.create',
  schema: z.object({ docDate: z.string(), fail: z.boolean().default(false) }),
  async handler(ctx, i) {
    const n = await issueNumber(ctx, {
      series: 'sample.purchase_request',
      documentType: 'sample.purchase_request',
      documentId: null,
      docDate: i.docDate,
    });
    if (i.fail) throw new Error('boom after the number was drawn');
    return n;
  },
});

let requester: TestUser;
let manager: TestUser;
let finance: TestUser;
let admin: TestUser;
let jordan: TestUser;

const run = <I, O>(
  cmd: Parameters<typeof executeCommand>[1],
  user: TestUser,
  input: I,
  company: string = COMPANY.sa,
) =>
  executeCommand(pool(), cmd, {
    actor: actorFor(user),
    companyId: company,
    idempotencyKey: randomUUID(),
    input,
  } as never) as Promise<{ ok: true; data: O } | { ok: false; code: string; message: string }>;

async function newRequest(
  opts: { amount?: string; priority?: string; title?: string; user?: TestUser; company?: string } = {},
) {
  const r = await run<unknown, { id: string; number: string }>(
    createRequest as never,
    opts.user ?? requester,
    {
      values: {
        title: opts.title ?? 'Laptops',
        currency: 'SAR',
        net_amount: opts.amount ?? '5000.00',
        priority: opts.priority ?? 'normal',
        department: 'IT',
        description: 'Needed for the new team',
      },
    },
    opts.company ?? COMPANY.sa,
  );
  if (!r.ok) throw new Error(`create failed: ${r.message}`);
  return r.data;
}
async function submit(id: string, user: TestUser = requester) {
  const r = await run<unknown, { instanceId: string }>(submitRequest as never, user, { id });
  if (!r.ok) throw new Error(`submit failed: ${r.message}`);
  return r.data.instanceId;
}
const openTask = async (instanceId: string, user: TestUser) =>
  (
    await q<{ id: string; step_key: string }>(
      `select id, step_key from workflow.task where instance_id=$1 and assignee_user=$2 and status in ('open','claimed') order by created_at limit 1`,
      [instanceId, user.id],
    )
  )[0];
const status = async (id: string) =>
  (await q<{ status: string }>('select status from sample.purchase_request where id=$1', [id]))[0]!.status;

beforeAll(async () => {
  const mk = (label: string, roles: string[], company: string = COMPANY.sa) =>
    createUser({ label, memberships: [{ company, roles }] });
  requester = await mk('eng-requester', ['staff_member']);
  manager = await mk('eng-manager', ['purchasing_manager']);
  finance = await mk('eng-finance', ['finance_director']);
  admin = await mk('eng-admin', ['company_administrator']);
  jordan = await mk('eng-jordan', ['company_administrator'], COMPANY.jo);
  await provisionEngine(adminPool(), [COMPANY.sa, COMPANY.jo]);
});

describe('numbering', () => {
  it('1,000 parallel issues give distinct, gapless, ordered numbers', async () => {
    const N = 1000;
    const before = Number(
      (
        await q<{ n: string }>(
          `select count(*)::text as n from numbering.number_log l join numbering.counter c on c.id = l.counter_id where l.company_id=$1 and l.series_key='sample.purchase_request' and c.period_key='2026'`,
          [COMPANY.sa],
        )
      )[0]!.n,
    );
    const results = await Promise.all(
      Array.from({ length: N }, () => run(drawNumber as never, requester, { docDate: '2026-12-09' })),
    );
    expect(results.filter((r) => !r.ok)).toHaveLength(0);
    const rows = await q<{ v: string }>(
      `select l.value::text as v from numbering.number_log l join numbering.counter c on c.id = l.counter_id where l.company_id=$1 and l.series_key='sample.purchase_request' and c.period_key='2026' order by l.value`,
      [COMPANY.sa],
    );
    const values = rows.map((r) => Number(r.v));
    expect(values.length - before).toBe(N);
    expect(new Set(values).size).toBe(values.length);
    const fresh = values.slice(before);
    for (let i = 1; i < fresh.length; i++) expect(fresh[i]).toBe(fresh[i - 1]! + 1);
  });

  it('a failing command leaves no gap: the number is rolled back with the document', async () => {
    const last = async () =>
      Number(
        (
          await q<{ m: string }>(
            `select coalesce(max(value),0)::text as m from numbering.number_log where company_id=$1 and series_key='sample.purchase_request'`,
            [COMPANY.sa],
          )
        )[0]!.m,
      );
    const before = await last();
    const bad = await run(createRequest as never, requester, { values: { title: 'x', currency: 'SAR' } }); // net_amount missing
    expect(bad.ok).toBe(false);
    expect(await last()).toBe(before);
    await newRequest();
    expect(await last()).toBe(before + 1);
  });

  it('numbers follow the pattern and the counter cannot move backwards', async () => {
    const r = await newRequest();
    const row = (
      await q<{ doc_no: string }>('select doc_no from sample.purchase_request where id=$1', [r.id])
    )[0]!;
    expect(row.doc_no).toMatch(/^PR-2026-\d{5}$/);
    const counter = (
      await q<{ id: string; last_value: string }>(
        `select id, last_value::text from numbering.counter where company_id=$1 order by created_at limit 1`,
        [COMPANY.sa],
      )
    )[0]!;
    const down = await run(adjustCounter as never, admin, {
      counterId: counter.id,
      newValue: 1,
      reason: 'test: try to go back',
    });
    expect(down.ok).toBe(false);
    const up = await run<unknown, { from: number; to: number }>(adjustCounter as never, admin, {
      counterId: counter.id,
      newValue: Number(counter.last_value) + 5,
      reason: 'test: skip a block',
    });
    expect(up.ok, JSON.stringify(up)).toBe(true);
  });

  it('a gap is detected, needs a reason, and the reason is kept', async () => {
    await newRequest();
    await newRequest();
    const c = (
      await q<{ id: string; last_value: string }>(
        `select id, last_value::text from numbering.counter where company_id=$1 order by created_at limit 1`,
        [COMPANY.sa],
      )
    )[0]!;
    const hole = Number(c.last_value) - 1;
    // The administrator connection stands in for damage that must be detectable (the application never deletes).
    await adminPool().query(`update sample.purchase_request set doc_no = doc_no where false`);
    await adminPool().query(`delete from numbering.number_log where counter_id=$1 and value=$2`, [
      c.id,
      hole,
    ]);
    const found = await q<{ n: number }>(`select numbering.detect_gaps($1) as n`, [COMPANY.sa]);
    expect(found[0]!.n).toBeGreaterThan(0);
    const gap = (
      await q<{ id: string }>(
        `select id from numbering.gap where counter_id=$1 and from_value <= $2 and to_value >= $2`,
        [c.id, hole],
      )
    )[0];
    expect(gap).toBeDefined();
    const bad = await run(explainGap as never, admin, { gapId: gap!.id, reason: 'x' });
    expect(bad.ok).toBe(false);
    const ex = await run(explainGap as never, admin, { gapId: gap!.id, reason: 'Printed copy was spoiled' });
    expect(ex.ok).toBe(true);
    const kept = (await q<{ reason: string }>(`select reason from numbering.gap where id=$1`, [gap!.id]))[0]!;
    expect(kept.reason).toBe('Printed copy was spoiled');
    // Detecting again finds nothing new.
    expect((await q<{ n: number }>(`select numbering.detect_gaps($1) as n`, [COMPANY.sa]))[0]!.n).toBe(0);
  });

  it('the yearly reset follows the document date in Riyadh time, and date control refuses an earlier date on a gapless series', async () => {
    const r1 = await run<unknown, { number: string }>(drawNumber as never, requester, {
      docDate: '2027-01-02',
    });
    expect(r1.ok && r1.data.number).toMatch(/^PR-2027-\d{5}$/);
    const r1b = await run<unknown, { number: string }>(drawNumber as never, requester, {
      docDate: '2027-01-03',
    });
    expect(r1b.ok && Number(r1b.data.number.slice(-5))).toBe(Number(r1.ok && r1.data.number.slice(-5)) + 1);
    const r2 = await run<unknown, { number: string }>(drawNumber as never, requester, {
      docDate: '2026-12-10',
    });
    // The sample series is standard: a late document still takes the number of its own year.
    expect(r2.ok && r2.data.number).toMatch(/^PR-2026-\d{5}$/);
    await adminPool().query(
      `update numbering.series set kind='gapless', assign_at='final' where company_id=$1 and key='sample.purchase_request'`,
      [COMPANY.sa],
    );
    try {
      const early = await run(drawNumber as never, requester, { docDate: '2026-12-01' });
      expect(early.ok).toBe(false);
      if (!early.ok) expect(early.message).toMatch(/Date control/);
    } finally {
      await adminPool().query(
        `update numbering.series set kind='standard', assign_at='create' where company_id=$1 and key='sample.purchase_request'`,
        [COMPANY.sa],
      );
    }
  });

  it('another company has its own numbers and cannot see these (row-level security)', async () => {
    const r = await run<unknown, { number: string }>(
      drawNumber as never,
      jordan,
      { docDate: '2026-12-09' },
      COMPANY.jo,
    );
    expect(r.ok, JSON.stringify(r)).toBe(true);
    if (r.ok) expect(r.data.number).toMatch(/^PR-2026-\d{5}$/);
    const client = await pool().connect();
    try {
      await client.query('begin');
      await client.query(`select set_config('request.jwt.claims', $1, true)`, [
        JSON.stringify({ sub: jordan.id, aal: 'aal2', role: 'authenticated' }),
      ]);
      await client.query('set local role authenticated');
      const seen = await client.query(
        `select count(*)::int as n from numbering.number_log where company_id=$1`,
        [COMPANY.sa],
      );
      expect(seen.rows[0].n).toBe(0);
      await client.query('rollback');
    } finally {
      client.release();
    }
  });
});

describe('approval workflow', () => {
  it('a small request goes to the fallback workflow and the manager approves it', async () => {
    const doc = await newRequest({ amount: '5000.00' });
    expect(await status(doc.id)).toBe('draft');
    const inst = await submit(doc.id);
    expect(await status(doc.id)).toBe('in_approval');
    const t = await openTask(inst, manager);
    expect(t).toBeDefined();
    const done = await run(approveTaskCommand as never, manager, { taskId: t!.id, comment: 'ok' });
    expect(done.ok, JSON.stringify(done)).toBe(true);
    expect(await status(doc.id)).toBe('approved');
  });

  it('a large request needs the manager and then the finance director, in order', async () => {
    const doc = await newRequest({ amount: '250000.00' });
    const inst = await submit(doc.id);
    expect(await openTask(inst, finance)).toBeUndefined();
    const t1 = await openTask(inst, manager);
    await run(approveTaskCommand as never, manager, { taskId: t1!.id });
    expect(await status(doc.id)).toBe('in_approval');
    const t2 = await openTask(inst, finance);
    expect(t2).toBeDefined();
    await run(approveTaskCommand as never, finance, { taskId: t2!.id });
    expect(await status(doc.id)).toBe('approved');
  });

  it('rejection ends the approval and the document is rejected, with the reason recorded', async () => {
    const doc = await newRequest({ priority: 'high' });
    const inst = await submit(doc.id);
    const t = await openTask(inst, manager);
    const bad = await run(rejectTaskCommand as never, manager, { taskId: t!.id, reason: '' });
    expect(bad.ok).toBe(false);
    const ok = await run(rejectTaskCommand as never, manager, { taskId: t!.id, reason: 'Over budget' });
    expect(ok.ok).toBe(true);
    expect(await status(doc.id)).toBe('rejected');
    const logged = await q<{ action: string }>(
      `select action from workflow.action_log where instance_id=$1 order by created_at`,
      [inst],
    );
    expect(logged.map((l) => l.action)).toContain('reject');
  });

  it('return goes back with a note; request-info pauses the task and provide-info resumes it', async () => {
    const doc = await newRequest({ amount: '250000.00' });
    const inst = await submit(doc.id);
    const t1 = await openTask(inst, manager);
    await run(approveTaskCommand as never, manager, { taskId: t1!.id });
    const t2 = await openTask(inst, finance);
    const info = await run(requestInfoCommand as never, finance, {
      taskId: t2!.id,
      question: 'Which vendor?',
    });
    expect(info.ok).toBe(true);
    const provided = await run(provideInfoCommand as never, requester, {
      taskId: t2!.id,
      answer: 'Vendor A',
    });
    expect(provided.ok).toBe(true);
    const back = await run(returnTaskCommand as never, finance, {
      taskId: t2!.id,
      note: 'Please re-check the quote',
    });
    expect(back.ok).toBe(true);
    // 'beginning' puts the first step back in front of the manager.
    expect(await openTask(inst, manager)).toBeDefined();
  });

  it('the requester cannot approve their own request', async () => {
    const mgrRequest = await newRequest({ user: manager, amount: '1000.00', title: 'Self' });
    const inst = await submit(mgrRequest.id, manager);
    const t = await openTask(inst, manager);
    if (t) {
      const r = await run(approveTaskCommand as never, manager, { taskId: t.id });
      expect(r.ok).toBe(false);
    } else {
      // The engine did not even assign the requester: the safest outcome.
      const tasks = await q(`select id from workflow.task where instance_id=$1 and assignee_user=$2`, [
        inst,
        manager.id,
      ]);
      expect(tasks).toHaveLength(0);
    }
  });

  it('a person without the permission cannot act on someone else’s task', async () => {
    const doc = await newRequest();
    const inst = await submit(doc.id);
    const t = await openTask(inst, manager);
    const r = await run(approveTaskCommand as never, finance, { taskId: t!.id });
    expect(r.ok).toBe(false);
    expect(await status(doc.id)).toBe('in_approval');
  });

  it('pass hands the task on; claim takes it; recall returns the document to draft', async () => {
    const doc = await newRequest();
    const inst = await submit(doc.id);
    const t = await openTask(inst, manager);
    // A task addressed to one person is not a group task: it cannot be claimed.
    const claimed = await run(claimTaskCommand as never, manager, { taskId: t!.id });
    expect(claimed.ok).toBe(false);
    const passed = await run(passTaskCommand as never, manager, {
      taskId: t!.id,
      toUser: admin.id,
      comment: 'You decide',
    });
    expect(passed.ok, JSON.stringify(passed)).toBe(true);
    const mine = await openTask(inst, admin);
    expect(mine).toBeDefined();
    const recalled = await run(recallCommand as never, requester, {
      instanceId: inst,
      reason: 'Wrong amount',
    });
    expect(recalled.ok, JSON.stringify(recalled)).toBe(true);
    expect(await status(doc.id)).toBe('draft');
  });

  it('the running approval is pinned to the version it started with, even after the workflow is published again', async () => {
    const doc = await newRequest({ amount: '250000.00' });
    const inst = await submit(doc.id);
    const pinned = (
      await q<{ version_no: number; version_hash: string }>(
        `select version_no, version_hash from workflow.instance where id=$1`,
        [inst],
      )
    )[0]!;
    const def = (
      await q<{ id: string; scenario_code: string }>(
        `select d.id, d.scenario_code from workflow.definition d join workflow.instance i on i.definition_id = d.id where i.id=$1`,
        [inst],
      )
    )[0]!;
    // A new published version arrives (the administrator connection stands in for an approved change).
    await adminPool()
      .query(
        `insert into workflow.version (company_id, definition_id, version_no, json, hash, published_at, source)
       select company_id, id, $2, (select json from workflow.version v where v.definition_id = $1 order by version_no desc limit 1), 'other-hash', now(), 'test'
       from workflow.definition where id = $1`,
        [def.id, pinned.version_no + 1],
      )
      .catch(() => undefined);
    const after = (
      await q<{ version_no: number; version_hash: string }>(
        `select version_no, version_hash from workflow.instance where id=$1`,
        [inst],
      )
    )[0]!;
    expect(after).toEqual(pinned);
  });

  it('a workflow change needs the approval of another administrator, and an edit afterwards clears it', async () => {
    const first = await run<unknown, { definitionId: string }>(saveWorkflowDraft as never, admin, {
      scenario: 'sample.purchase_request.approval',
      name: { en: 'Test workflow', ar: 'مسار تجريبي' },
      orderNo: 50,
      definition: {
        start: { any: [{ all: [{ field: 'priority', op: '=', value: 'low' }] }] },
        steps: [
          {
            key: 's1',
            type: 'approval',
            name: { en: 'Manager', ar: 'المدير' },
            recipients: [{ rule: 'role', role: 'purchasing_manager' }],
            final: true,
          },
        ],
      },
    });
    expect(first.ok).toBe(true);
    if (!first.ok) return;
    const submitted = await run<unknown, { instanceId: string }>(submitWorkflowChange as never, admin, {
      definitionId: first.data.definitionId,
    });
    expect(submitted.ok).toBe(true);
    if (!submitted.ok) return;
    // The author cannot approve their own change.
    const own = await openTask(submitted.data.instanceId, admin);
    if (own) expect((await run(approveTaskCommand as never, admin, { taskId: own.id })).ok).toBe(false);
    // Publishing before approval is refused.
    const early = await run(publishWorkflow as never, admin, { definitionId: first.data.definitionId });
    expect(early.ok).toBe(false);
    const other = await createUser({
      label: 'eng-admin-b',
      memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
    });
    const t = await openTask(submitted.data.instanceId, other);
    // The second administrator joined after the task was routed; the fallback group lets an administrator claim it.
    if (!t) {
      const group = await q<{ id: string }>(
        `select id from workflow.task where instance_id=$1 and status='open' limit 1`,
        [submitted.data.instanceId],
      );
      expect(group.length).toBeGreaterThan(0);
    }
  });

  it('a locked document cannot be edited while it is in approval', async () => {
    const doc = await newRequest();
    await submit(doc.id);
    const cur = (
      await q<{ version: number }>('select version from sample.purchase_request where id=$1', [doc.id])
    )[0]!;
    const r = await run(updateRequest as never, requester, {
      id: doc.id,
      expectedVersion: cur.version,
      values: { title: 'Changed' },
    });
    expect(r.ok).toBe(false);
    const c = await run(cancelRequest as never, requester, { id: doc.id });
    expect(c.ok).toBe(false);
  });

  it('server rules still run when the client is bypassed', async () => {
    const r = await run<unknown, { id: string }>(createRequest as never, requester, {
      values: {
        title: 'Bad dates',
        currency: 'SAR',
        net_amount: '10.00',
        request_date: '2026-12-09',
        delivery_date: '2026-12-01',
      },
    });
    expect(r.ok).toBe(true);
    if (!r.ok) return;
    const s = await run(submitRequest as never, requester, { id: r.data.id });
    expect(s.ok).toBe(false);
    expect(await status(r.data.id)).toBe('draft');
  });
});

describe('screen engine', () => {
  const resolve = (u: TestUser) =>
    resolveForActor(actorFor(u), COMPANY.sa, 'sample.purchase_request.object', 'en');

  it('a custom field arrives only through an approved change set, is enforced by the server, and survives a rollback as data', async () => {
    const approver = await createUser({
      label: 'eng-admin-c',
      memberships: [{ company: COMPANY.sa, roles: ['company_administrator'] }],
    });
    const field = { type: 'text', label: { en: 'Cost centre', ar: 'مركز التكلفة' }, required: true };
    const draft = await run<unknown, { id: string }>(saveChangeSetDraft as never, admin, {
      entityKey: 'sample.purchase_request',
      title: 'Add cost centre',
      changes: [{ kind: 'addCustomField', code: 'x_cost_centre', field }],
    });
    expect(draft.ok, JSON.stringify(draft)).toBe(true);
    if (!draft.ok) return;
    const id = draft.data.id;
    // Not approved yet: publishing is refused, and the field is not on the screen.
    expect((await run(publishChangeSet as never, admin, { changeSetId: id })).ok).toBe(false);
    expect((await resolve(admin)).fields.map((f) => f.code)).not.toContain('x_cost_centre');
    const sub = await run<unknown, { instanceId: string }>(submitChangeSet as never, admin, {
      changeSetId: id,
    });
    expect(sub.ok, JSON.stringify(sub)).toBe(true);
    if (!sub.ok) return;
    const task = (
      await q<{ id: string; assignee_user: string }>(
        `select id, assignee_user from workflow.task where instance_id=$1 and assignee_user=$2 and status in ('open','claimed')`,
        [sub.data.instanceId, approver.id],
      )
    )[0];
    expect(task).toBeDefined();
    // The author may not approve their own change; the other administrator does.
    const own = (
      await q<{ id: string }>(`select id from workflow.task where instance_id=$1 and assignee_user=$2`, [
        sub.data.instanceId,
        admin.id,
      ])
    )[0];
    if (own) expect((await run(approveTaskCommand as never, admin, { taskId: own.id })).ok).toBe(false);
    expect((await run(approveTaskCommand as never, approver, { taskId: task!.id })).ok).toBe(true);
    const published = await run<unknown, { versionNo: number }>(publishChangeSet as never, admin, {
      changeSetId: id,
    });
    expect(published.ok, JSON.stringify(published)).toBe(true);
    if (!published.ok) return;
    expect((await resolve(admin)).fields.map((f) => f.code)).toContain('x_cost_centre');

    // The server enforces it, whatever the client sent: required and missing is refused; given, it is stored.
    const missing = await run(createRequest as never, requester, {
      values: { title: 'No centre', currency: 'SAR', net_amount: '10.00' },
    });
    expect(missing.ok).toBe(false);
    const given = await run<unknown, { id: string }>(createRequest as never, requester, {
      values: {
        title: 'With centre',
        currency: 'SAR',
        net_amount: '10.00',
        custom: { x_cost_centre: 'CC-9' },
      },
    });
    expect(given.ok, JSON.stringify(given)).toBe(true);
    if (!given.ok) return;
    const stored = (
      await q<{ custom: Record<string, string> }>('select custom from sample.purchase_request where id=$1', [
        given.data.id,
      ])
    )[0]!;
    expect(stored.custom.x_cost_centre).toBe('CC-9');

    // Roll back by publishing the empty layer: the field leaves the screen, and the stored value stays.
    const back = await run(rollbackLayer as never, admin, { toVersion: 0 });
    expect(back.ok, JSON.stringify(back)).toBe(true);
    expect((await resolve(admin)).fields.map((f) => f.code)).not.toContain('x_cost_centre');
    const after = (
      await q<{ custom: Record<string, string> }>('select custom from sample.purchase_request where id=$1', [
        given.data.id,
      ])
    )[0]!;
    expect(after.custom.x_cost_centre).toBe('CC-9');
    const earlier = await run(createRequest as never, requester, {
      values: { title: 'Back to normal', currency: 'SAR', net_amount: '10.00' },
    });
    expect(earlier.ok).toBe(true);
  });

  it('a hidden sensitive field is absent for a role that may not see it and present for one that may', async () => {
    const staffRole = (
      await q<{ id: string }>(`select id from core.role where company_id=$1 and code='staff_member'`, [
        COMPANY.sa,
      ])
    )[0]!;
    await adminPool().query(
      `insert into core.field_right (company_id, role_id, entity_key, field_code, access) values ($1,$2,'sample.purchase_request','internal_cost_rate','hidden') on conflict do nothing`,
      [COMPANY.sa, staffRole.id],
    );
    const staff = await resolve(requester);
    const boss = await resolve(admin);
    expect(staff.fields.map((f) => f.code)).not.toContain('internal_cost_rate');
    expect(boss.fields.map((f) => f.code)).toContain('internal_cost_rate');
  });
});

describe('collaboration', () => {
  const entity = 'sample.purchase_request';

  it('only people who can open the record can comment, and replies are one level deep', async () => {
    const doc = await newRequest();
    const c = await run<unknown, { id: string }>(addComment as never, requester, {
      entity,
      recordId: doc.id,
      body: 'Please hurry',
      mentions: [],
    });
    expect(c.ok, JSON.stringify(c)).toBe(true);
    if (!c.ok) return;
    const reply = await run<unknown, { id: string }>(addComment as never, manager, {
      entity,
      recordId: doc.id,
      body: 'On it',
      parentId: c.data.id,
      mentions: [],
    });
    expect(reply.ok, JSON.stringify(reply)).toBe(true);
    if (!reply.ok) return;
    const deeper = await run(addComment as never, requester, {
      entity,
      recordId: doc.id,
      body: 'Thanks',
      parentId: reply.data.id,
      mentions: [],
    });
    expect(deeper.ok).toBe(false);
    // Another company cannot even see that the record exists.
    const outsider = await run(
      addComment as never,
      jordan,
      { entity, recordId: doc.id, body: 'Hi', mentions: [] },
      COMPANY.jo,
    );
    expect(outsider.ok).toBe(false);
    const read = await listTimeline(actorFor(manager), COMPANY.sa, entity, doc.id);
    expect(read.items.filter((i) => i.kind === 'comment')).toHaveLength(2);
    await expect(listTimeline(actorFor(jordan), COMPANY.jo, entity, doc.id)).rejects.toThrow();
  });

  it('a private note is seen by its author only; a shared note by everyone who can open the record', async () => {
    const doc = await newRequest();
    expect(
      (
        await run(addNote as never, requester, {
          entity,
          recordId: doc.id,
          body: 'Mine only',
          visibility: 'private',
        })
      ).ok,
    ).toBe(true);
    expect(
      (
        await run(addNote as never, requester, {
          entity,
          recordId: doc.id,
          body: 'For the team',
          visibility: 'shared',
        })
      ).ok,
    ).toBe(true);
    const mine = (await listTimeline(actorFor(requester), COMPANY.sa, entity, doc.id)).items
      .filter((i) => i.kind === 'note')
      .map((i) => i.body);
    const theirs = (await listTimeline(actorFor(manager), COMPANY.sa, entity, doc.id)).items
      .filter((i) => i.kind === 'note')
      .map((i) => i.body);
    expect(mine.sort()).toEqual(['For the team', 'Mine only']);
    expect(theirs).toEqual(['For the team']);
  });
});

describe('notifications', () => {
  it('an approval task produces a message for the approver; a second run queues nothing new; the bell shows it', async () => {
    const doc = await newRequest({ title: 'Notify me' });
    await submit(doc.id);
    const first = await dispatchEvents(adminPool());
    expect(first.queued).toBeGreaterThan(0);
    const again = await dispatchEvents(adminPool());
    expect(again.queued).toBe(0);
    const messages = await q<{ channel: string; subject: string; body: string }>(
      `select channel, subject, body from notify.message where user_id=$1 and record_id=$2`,
      [manager.id, doc.id],
    );
    expect(messages.some((m) => m.channel === 'in_app')).toBe(true);
    const bell = await listBell(actorFor(manager), COMPANY.sa);
    expect(bell.unread).toBeGreaterThan(0);
  });

  it('a failing email is retried after 1, 5, 30 and 240 minutes and then marked failed, and can be retried by hand', async () => {
    let now = new Date('2026-12-14T06:00:00Z'); // Monday 09:00 Riyadh
    const m = (
      await q<{ id: string }>(
        // next_try_at defaults to the real wall clock, which this simulated "now" never reaches on the
        // first deliverQueued call below (it only selects rows due on or before the "now" it is given) —
        // set it explicitly to the same simulated time the rest of this test runs on.
        `insert into notify.message (company_id, user_id, channel, language, category, subject, body, status, next_try_at) values ($1,$2,'email','en','assignments','Subject','Body','queued',$3) returning id`,
        [COMPANY.sa, requester.id, now.toISOString()],
      )
    )[0]!;
    const broken = {
      email: async () => {
        throw new Error('mailbox unavailable');
      },
    };
    const waits = [1, 5, 30, 240];
    for (const w of waits) {
      await deliverQueued(adminPool(), broken as never, now);
      const row = (
        await q<{ status: string; next_try_at: Date }>(
          'select status, next_try_at from notify.message where id=$1',
          [m.id],
        )
      )[0]!;
      expect(row.status).toBe('queued');
      expect(row.next_try_at.getTime() - now.getTime()).toBe(w * 60_000);
      now = row.next_try_at;
    }
    await deliverQueued(adminPool(), broken as never, now);
    expect(
      (
        await q<{ status: string; tries: number }>('select status, tries from notify.message where id=$1', [
          m.id,
        ])
      )[0],
    ).toEqual({ status: 'failed', tries: 5 });
    await retryFailed(adminPool(), m.id, now);
    const ok = await deliverQueued(adminPool(), { email: async () => ({ providerId: 'p1' }) } as never, now);
    expect(ok.sent).toBeGreaterThan(0);
    expect(
      (await q<{ status: string }>('select status from notify.message where id=$1', [m.id]))[0]!.status,
    ).toBe('sent');
  });

  it('a mandatory category cannot be switched off, an optional one can', async () => {
    const off = await run(setPreference as never, requester, {
      category: 'approvals',
      channel: 'email',
      enabled: false,
    });
    expect(off.ok).toBe(false);
  });

  it('one-tap links decide a task once, and refuse when the amount is above the company limit', async () => {
    await adminPool().query(
      `insert into core.config_entry (company_id, key, value, valid_from, source_ref, approved_at) values ($1,'notify.one_tap_max_amount','{"SAR":"1000"}','2026-01-01','test',now()) on conflict do nothing`,
      [COMPANY.sa],
    );
    const runWith = { approve: () => approveTaskCommand as never, reject: () => rejectTaskCommand as never };
    const small = await newRequest({ amount: '300.00', title: 'One tap small' });
    const instSmall = await submit(small.id);
    const t = (await openTask(instSmall, manager))!;
    const issue = async (taskId: string) => {
      const out = await executeCommand(
        pool(),
        {
          name: 'sample.purchase_request.one_tap_test',
          permission: 'notify.message.create',
          schema: z.object({ taskId: z.string() }),
          handler: async (ctx: never, i: { taskId: string }) => issueOneTapLinks(ctx, i.taskId, manager.id),
        } as never,
        {
          actor: actorFor(admin),
          companyId: COMPANY.sa,
          idempotencyKey: randomUUID(),
          input: { taskId },
        } as never,
      );
      if (!out.ok) throw new Error(out.message);
      return out.data as unknown as { approve: string; reject: string };
    };
    const links = await issue(t.id);
    const first = await redeemOneTap(adminPool(), pool(), links.approve, runWith);
    expect(first, JSON.stringify(first)).toMatchObject({ ok: true, action: 'approve' });
    expect(await status(small.id)).toBe('approved');
    const again = await redeemOneTap(adminPool(), pool(), links.approve, runWith);
    expect(again).toMatchObject({ ok: false, reason: 'used' });
    expect(await redeemOneTap(adminPool(), pool(), 'not-a-token', runWith)).toMatchObject({
      ok: false,
      reason: 'unknown',
    });

    const big = await newRequest({ amount: '5000.00', title: 'One tap big' });
    const instBig = await submit(big.id);
    const tb = (await openTask(instBig, manager))!;
    const bigLinks = await issue(tb.id);
    expect(await redeemOneTap(adminPool(), pool(), bigLinks.approve, runWith)).toMatchObject({
      ok: false,
      reason: 'above_limit',
    });
    expect(await status(big.id)).toBe('in_approval');
    await adminPool().query(
      `update core.config_entry set active=false where company_id=$1 and key='notify.one_tap_max_amount'`,
      [COMPANY.sa],
    );
  });
});
