import { createHash } from 'node:crypto';
import { CommandError, defineCommand, type CommandContext } from '@algonova/kernel';
import { one, rows } from '@algonova/masterdata';
import type pg from 'pg';
import { z } from 'zod';
import { iso, uuid } from './posting';

// Financial statements and the month-end close (financial-statements.md). Every write is a command; the figures come
// from database functions over the ledger (`statements.*`), so a statement is always the books' own numbers.
// Not built here: the approval scenarios of the workflow engine (definition change, close sign-off, accepting a check:
// the rights stand in for them), change-set layering of definitions, notes and schedules in the pack, the screens.

export const AREAS = ['ledger', 'ar', 'ap', 'banks', 'assets', 'tax'] as const;
export type Area = (typeof AREAS)[number];

// ---------------------------------------------------------------------------------------------------------------
// The delivered (system-layer) definitions, as data. Rows refer to group accounts only; a prefix ends in %.
type RowSeed = {
  key: string;
  kind: 'heading' | 'accounts' | 'formula' | 'total' | 'spacer';
  en: string;
  ar: string;
  accounts?: string[];
  formula?: string;
  sign?: 1 | -1;
  level?: number;
};
const sp = (key: string): RowSeed => ({ key, kind: 'spacer', en: '', ar: '' });
const prefixes = (from: number, to: number, lead: string) =>
  Array.from({ length: to - from + 1 }, (_, i) => `${lead}${from + i}%`);

const INCOME_ROWS: RowSeed[] = [
  { key: 'h_revenue', kind: 'heading', en: 'Revenue', ar: 'الإيرادات' },
  {
    key: 'revenue',
    kind: 'accounts',
    en: 'Revenue from services and technology',
    ar: 'إيرادات الخدمات والتقنية',
    accounts: prefixes(0, 8, '4'),
    sign: -1,
    level: 1,
  },
  {
    key: 'cost_of_services',
    kind: 'accounts',
    en: 'Cost of services',
    ar: 'تكلفة الخدمات',
    accounts: ['5%'],
    level: 1,
  },
  {
    key: 'gross_profit',
    kind: 'total',
    en: 'Gross profit',
    ar: 'مجمل الربح',
    formula: '+revenue -cost_of_services',
  },
  sp('sp1'),
  { key: 'h_opex', kind: 'heading', en: 'Operating expenses', ar: 'المصروفات التشغيلية' },
  {
    key: 'staff_costs',
    kind: 'accounts',
    en: 'Salaries and staff costs',
    ar: 'الرواتب وتكاليف الموظفين',
    accounts: ['61%'],
    level: 1,
  },
  {
    key: 'premises',
    kind: 'accounts',
    en: 'Rent and premises',
    ar: 'الإيجار والمرافق',
    accounts: ['62%'],
    level: 1,
  },
  {
    key: 'other_costs',
    kind: 'accounts',
    en: 'Other operating costs',
    ar: 'مصروفات تشغيلية أخرى',
    accounts: ['60%', ...prefixes(3, 9, '6')],
    level: 1,
  },
  {
    key: 'operating_profit',
    kind: 'total',
    en: 'Operating profit',
    ar: 'الربح التشغيلي',
    formula: '+gross_profit -staff_costs -premises -other_costs',
  },
  {
    key: 'other_income',
    kind: 'accounts',
    en: 'Other income',
    ar: 'إيرادات أخرى',
    accounts: ['49%'],
    sign: -1,
    level: 1,
  },
  {
    key: 'net_profit',
    kind: 'total',
    en: 'Net profit',
    ar: 'صافي الربح',
    formula: '+operating_profit +other_income',
  },
];

const BALANCE_ROWS: RowSeed[] = [
  { key: 'h_assets', kind: 'heading', en: 'Assets', ar: 'الأصول' },
  {
    key: 'cash_bank',
    kind: 'accounts',
    en: 'Cash and banks',
    ar: 'النقدية والبنوك',
    accounts: ['10%', '11%'],
    level: 1,
  },
  {
    key: 'receivables',
    kind: 'accounts',
    en: 'Receivables',
    ar: 'الذمم المدينة',
    accounts: ['12%'],
    level: 1,
  },
  {
    key: 'other_current_assets',
    kind: 'accounts',
    en: 'Tax and prepaid and other current assets',
    ar: 'ضرائب ومدفوعات مقدمة وأصول متداولة أخرى',
    accounts: ['13%', '14%', ...prefixes(6, 9, '1')],
    level: 1,
  },
  {
    key: 'fixed_assets',
    kind: 'accounts',
    en: 'Fixed assets, net',
    ar: 'الأصول الثابتة بالصافي',
    accounts: ['15%'],
    level: 1,
  },
  {
    key: 'total_assets',
    kind: 'total',
    en: 'Total assets',
    ar: 'إجمالي الأصول',
    formula: '+cash_bank +receivables +other_current_assets +fixed_assets',
  },
  sp('sp1'),
  { key: 'h_liabilities', kind: 'heading', en: 'Liabilities', ar: 'الالتزامات' },
  {
    key: 'payables',
    kind: 'accounts',
    en: 'Payables',
    ar: 'الذمم الدائنة',
    accounts: ['21%'],
    sign: -1,
    level: 1,
  },
  {
    key: 'tax_liabilities',
    kind: 'accounts',
    en: 'Tax payable',
    ar: 'الضرائب المستحقة',
    accounts: ['22%'],
    sign: -1,
    level: 1,
  },
  {
    key: 'deferred_revenue',
    kind: 'accounts',
    en: 'Deferred revenue',
    ar: 'إيرادات مؤجلة',
    accounts: ['23%'],
    sign: -1,
    level: 1,
  },
  {
    key: 'other_liabilities',
    kind: 'accounts',
    en: 'Other liabilities',
    ar: 'التزامات أخرى',
    accounts: ['20%', ...prefixes(4, 9, '2')],
    sign: -1,
    level: 1,
  },
  {
    key: 'total_liabilities',
    kind: 'total',
    en: 'Total liabilities',
    ar: 'إجمالي الالتزامات',
    formula: '+payables +tax_liabilities +deferred_revenue +other_liabilities',
  },
  sp('sp2'),
  { key: 'h_equity', kind: 'heading', en: 'Equity', ar: 'حقوق الملكية' },
  { key: 'capital', kind: 'accounts', en: 'Capital', ar: 'رأس المال', accounts: ['31%'], sign: -1, level: 1 },
  {
    key: 'retained',
    kind: 'accounts',
    en: 'Retained earnings',
    ar: 'الأرباح المبقاة',
    accounts: ['32%'],
    sign: -1,
    level: 1,
  },
  {
    key: 'other_equity',
    kind: 'accounts',
    en: 'Other equity and translation reserve',
    ar: 'حقوق ملكية أخرى واحتياطي الترجمة',
    accounts: ['30%', ...prefixes(3, 9, '3')],
    sign: -1,
    level: 1,
  },
  {
    key: 'result_to_date',
    kind: 'accounts',
    en: 'Profit and loss to date',
    ar: 'الأرباح والخسائر حتى تاريخه',
    accounts: prefixes(4, 9, ''),
    sign: -1,
    level: 1,
  },
  {
    key: 'total_equity',
    kind: 'total',
    en: 'Total equity',
    ar: 'إجمالي حقوق الملكية',
    formula: '+capital +retained +other_equity +result_to_date',
  },
  {
    key: 'total_liabilities_equity',
    kind: 'total',
    en: 'Total liabilities and equity',
    ar: 'إجمالي الالتزامات وحقوق الملكية',
    formula: '+total_liabilities +total_equity',
  },
];

type ColSeed = { key: string; kind: string; en: string; ar: string; a?: string; b?: string };
const INCOME_COLS: ColSeed[] = [
  { key: 'period', kind: 'period', en: 'Period', ar: 'الفترة' },
  { key: 'ytd', kind: 'ytd', en: 'Year to date', ar: 'منذ بداية السنة' },
  { key: 'prior_year', kind: 'prior_year', en: 'Prior year', ar: 'السنة السابقة' },
  { key: 'budget', kind: 'budget', en: 'Budget', ar: 'الموازنة' },
  {
    key: 'variance',
    kind: 'variance',
    en: 'Period less budget',
    ar: 'الفترة ناقص الموازنة',
    a: 'period',
    b: 'budget',
  },
];
const BALANCE_COLS: ColSeed[] = [
  { key: 'period', kind: 'period', en: 'At period end', ar: 'في نهاية الفترة' },
  { key: 'prior_year', kind: 'prior_year', en: 'Same date prior year', ar: 'نفس التاريخ من السنة السابقة' },
];

const CHECKS: Array<[string, Area, 'check' | 'manual', string | null, string, string]> = [
  [
    'bank_reconciled',
    'banks',
    'check',
    'bank_reconciled',
    'Bank accounts reconciled and signed off',
    'تسوية الحسابات البنكية واعتمادها',
  ],
  [
    'receipts_allocated',
    'ar',
    'check',
    'receipts_allocated',
    'Receipts allocated to invoices',
    'تخصيص المقبوضات على الفواتير',
  ],
  [
    'payments_allocated',
    'ap',
    'check',
    'payments_allocated',
    'Payments allocated to bills',
    'تخصيص المدفوعات على الفواتير',
  ],
  ['depreciation_posted', 'assets', 'check', 'depreciation_posted', 'Depreciation posted', 'ترحيل الإهلاك'],
  [
    'deferrals_released',
    'ledger',
    'check',
    'deferrals_released',
    'Deferral releases posted',
    'ترحيل إطلاقات الإيرادات والمصروفات المؤجلة',
  ],
  [
    'revaluation_posted',
    'ledger',
    'manual',
    null,
    'Foreign currency revaluation posted',
    'ترحيل إعادة تقييم العملات',
  ],
  ['accruals_posted', 'ledger', 'manual', null, 'Accruals posted', 'ترحيل المستحقات'],
  [
    'tax_register_posted',
    'tax',
    'check',
    'tax_register_posted',
    'Tax register reconciled to the ledger',
    'مطابقة سجل الضريبة مع دفتر الأستاذ',
  ],
  [
    'intercompany_resolved',
    'ledger',
    'check',
    'intercompany_resolved',
    'Intercompany pairs resolved',
    'تسوية الأزواج بين الشركات',
  ],
  [
    'budget_variance_reviewed',
    'ledger',
    'manual',
    null,
    'Budget variance reviewed',
    'مراجعة انحراف الموازنة',
  ],
  [
    'trial_balance_balanced',
    'ledger',
    'check',
    'trial_balance_balanced',
    'Trial balance balanced and every account mapped',
    'ميزان المراجعة متوازن وكل حساب مربوط',
  ],
  [
    'no_drafts',
    'ledger',
    'check',
    'no_drafts',
    'No draft documents in the month',
    'لا مستندات مسودة في الشهر',
  ],
];

/** Gives a company the delivered statements, the close checklist and the standard pack. Safe to run again. */
export async function provisionStatements(admin: pg.Pool, companyId: string): Promise<void> {
  const q = <T extends pg.QueryResultRow = pg.QueryResultRow>(sql: string, p: unknown[] = []) =>
    admin.query<T>(sql, p);
  const defs: Array<[string, string, string, string, RowSeed[], ColSeed[]]> = [
    ['balance_sheet', 'balance_sheet', 'Balance sheet', 'قائمة المركز المالي', BALANCE_ROWS, BALANCE_COLS],
    ['income', 'income', 'Income statement', 'قائمة الدخل', INCOME_ROWS, INCOME_COLS],
    [
      'cash_flow',
      'cash_flow',
      'Cash flow statement (indirect)',
      'قائمة التدفقات النقدية (غير المباشرة)',
      [],
      [],
    ],
    ['trial_balance', 'trial_balance', 'Trial balance', 'ميزان المراجعة', [], []],
  ];
  for (const [key, kind, en, ar, rowSeeds, colSeeds] of defs) {
    const has = await q('select 1 from statements.definition where company_id=$1 and key=$2', [
      companyId,
      key,
    ]);
    if (has.rows[0]) continue;
    const d = await q<{ id: string }>(
      `insert into statements.definition (company_id, key, kind, name_en, name_ar, source) values ($1,$2,$3,$4,$5,'seed') returning id`,
      [companyId, key, kind, en, ar],
    );
    const id = d.rows[0]!.id;
    let seq = 0;
    for (const r of rowSeeds)
      await q(
        `insert into statements.def_row (company_id, definition_id, seq, row_key, kind, label_en, label_ar, group_accounts, formula, sign, level, source)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,'seed')`,
        [
          companyId,
          id,
          ++seq,
          r.key,
          r.kind,
          r.en,
          r.ar,
          r.accounts ?? [],
          r.formula ?? null,
          r.sign ?? 1,
          r.level ?? 0,
        ],
      );
    seq = 0;
    for (const c of colSeeds)
      await q(
        `insert into statements.def_column (company_id, definition_id, seq, col_key, kind, label_en, label_ar, ref_a, ref_b, source)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,'seed')`,
        [companyId, id, ++seq, c.key, c.kind, c.en, c.ar, c.a ?? null, c.b ?? null],
      );
  }
  let n = 0;
  for (const [key, area, kind, check, en, ar] of CHECKS)
    await q(
      `insert into statements.checklist_template (company_id, key, seq, area, kind, check_key, name_en, name_ar, source)
       select $1,$2,$3,$4,$5,$6,$7,$8,'seed' where not exists (select 1 from statements.checklist_template where company_id=$1 and key=$2)`,
      [companyId, key, ++n, area, kind, check, en, ar],
    );
  await q(
    `insert into statements.pack_template (company_id, key, name_en, name_ar, sections, languages, source)
     select $1,'standard','Statement pack','حزمة القوائم المالية',$2::jsonb,'{en,ar}','seed'
      where not exists (select 1 from statements.pack_template where company_id=$1 and key='standard')`,
    [
      companyId,
      JSON.stringify([
        { type: 'statement', key: 'balance_sheet' },
        { type: 'statement', key: 'income' },
        { type: 'cash_flow' },
        { type: 'trial_balance' },
      ]),
    ],
  );
  // The chart template gives every account the category 'operating'; fixed assets are investing and capital financing
  // (§3.4: a category on each account, set when the chart is created). Only seeded accounts are touched.
  await q(
    `update ledger.account set cash_flow_category = case when code like '15%' then 'investing' else 'financing' end
      where company_id=$1 and source='seed' and cash_flow_category='operating' and (code like '15%' or code like '3%')`,
    [companyId],
  );
}

// ---------------------------------------------------------------------------------------------------------------
// Commands
const rowSchema = z.object({
  key: z.string().regex(/^[a-z][a-z0-9_]*$/),
  kind: z.enum(['heading', 'accounts', 'formula', 'total', 'spacer']),
  labelEn: z.string().default(''),
  labelAr: z.string().default(''),
  groupAccounts: z.array(z.string().regex(/^[0-9A-Za-z_]+%?$/)).default([]),
  formula: z.string().optional(),
  sign: z.union([z.literal(1), z.literal(-1)]).default(1),
  basis: z.enum(['movement', 'balance']).optional(),
  level: z.number().int().min(0).max(5).default(0),
});
const columnSchema = z.object({
  key: z.string().regex(/^[a-z][a-z0-9_]*$/),
  kind: z.enum(['period', 'ytd', 'prior_period', 'prior_year', 'budget', 'variance']),
  labelEn: z.string().min(1),
  labelAr: z.string().min(1),
  refA: z.string().optional(),
  refB: z.string().optional(),
});

/**
 * Saves a statement definition as its next version (§3.1). The earlier version stays for the comparatives it produced.
 * Formulas may only name rows above them; account rows name group accounts, never one company's account.
 */
export const saveStatementDefinition = defineCommand({
  name: 'statements.definition.save',
  permission: 'statements.definition.create',
  schema: z.object({
    key: z.string().regex(/^[a-z][a-z0-9_]*$/),
    kind: z.enum(['balance_sheet', 'income', 'custom']),
    nameEn: z.string().min(1),
    nameAr: z.string().min(1),
    validFrom: iso,
    rows: z.array(rowSchema).min(1),
    columns: z.array(columnSchema).min(1),
  }),
  async handler(ctx, i) {
    const seen = new Set<string>();
    for (const r of i.rows) {
      if (seen.has(r.key)) throw new CommandError('validation', `Row key ${r.key} is used twice`);
      if (r.kind === 'accounts' && r.groupAccounts.length === 0)
        throw new CommandError('validation', `Row ${r.key} names no group account`);
      if (r.kind === 'formula' || r.kind === 'total') {
        if (!r.formula || !/^([+-][a-z][a-z0-9_]*)( [+-][a-z][a-z0-9_]*)*$/.test(r.formula))
          throw new CommandError('validation', `Row ${r.key} needs a formula like "+a -b"`);
        for (const m of r.formula.matchAll(/[+-]([a-z][a-z0-9_]*)/g))
          if (!seen.has(m[1]!))
            throw new CommandError('validation', `Row ${r.key} refers to ${m[1]}, which is not above it`);
      }
      seen.add(r.key);
    }
    const colSeen = new Set<string>();
    for (const c of i.columns) {
      if (colSeen.has(c.key)) throw new CommandError('validation', `Column key ${c.key} is used twice`);
      if (c.kind === 'variance') {
        if (!c.refA || !c.refB || !colSeen.has(c.refA) || !colSeen.has(c.refB))
          throw new CommandError('validation', `Variance column ${c.key} must compare two columns before it`);
      }
      colSeen.add(c.key);
    }
    const prev = await rows<{ id: string; version: number }>(
      ctx,
      'select id, number as version from statements.definition where company_id=$1 and key=$2 and active order by number desc limit 1',
      [ctx.companyId, i.key],
    );
    const next = (prev[0]?.version ?? 0) + 1;
    if (prev[0])
      await rows(
        ctx,
        `update statements.definition set valid_to = ($3::date - 1) where company_id=$1 and id=$2 and valid_to is null and valid_from < $3::date`,
        [ctx.companyId, prev[0].id, i.validFrom],
      );
    const d = await one<{ id: string }>(
      ctx,
      `insert into statements.definition (company_id, key, kind, name_en, name_ar, number, valid_from)
       values ($1,$2,$3,$4,$5,$6,$7) returning id`,
      [ctx.companyId, i.key, i.kind, i.nameEn, i.nameAr, next, i.validFrom],
    );
    let seq = 0;
    for (const r of i.rows)
      await rows(
        ctx,
        `insert into statements.def_row (company_id, definition_id, seq, row_key, kind, label_en, label_ar, group_accounts, formula, sign, basis, level)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
        [
          ctx.companyId,
          d.id,
          ++seq,
          r.key,
          r.kind,
          r.labelEn,
          r.labelAr,
          r.groupAccounts,
          r.formula ?? null,
          r.sign,
          r.basis ?? null,
          r.level,
        ],
      );
    seq = 0;
    for (const c of i.columns)
      await rows(
        ctx,
        `insert into statements.def_column (company_id, definition_id, seq, col_key, kind, label_en, label_ar, ref_a, ref_b)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9)`,
        [ctx.companyId, d.id, ++seq, c.key, c.kind, c.labelEn, c.labelAr, c.refA ?? null, c.refB ?? null],
      );
    await ctx.emit('statements.definition.saved', { definitionId: d.id, key: i.key, version: next });
    return { id: d.id, version: next };
  },
});

/** Assigns a business line to a business line administrator (§8): their statements then show those lines only. */
export const assignBusinessLineScope = defineCommand({
  name: 'statements.scope.assign',
  permission: 'statements.scope.create',
  schema: z.object({ userId: uuid, businessLineId: uuid }),
  async handler(ctx, i) {
    const has = await rows(
      ctx,
      'select 1 from statements.business_line_scope where company_id=$1 and user_id=$2 and business_line_id=$3 and active',
      [ctx.companyId, i.userId, i.businessLineId],
    );
    if (has.length) return { changed: false };
    await rows(
      ctx,
      'insert into statements.business_line_scope (company_id, user_id, business_line_id) values ($1,$2,$3)',
      [ctx.companyId, i.userId, i.businessLineId],
    );
    return { changed: true };
  },
});

const month = z.string().regex(/^\d{4}-\d{2}(-\d{2})?$/);
const firstOf = (m: string) => `${m.slice(0, 7)}-01`;

export const startClose = defineCommand({
  name: 'statements.close.start',
  permission: 'statements.checklist.create',
  schema: z.object({ month }),
  async handler(ctx, i) {
    const r = await one<{ id: string }>(ctx, 'select statements.close_start($1,$2::date) as id', [
      ctx.companyId,
      firstOf(i.month),
    ]);
    await ctx.emit('statements.close.started', { checklistId: r.id, month: firstOf(i.month) });
    return { checklistId: r.id };
  },
});

export const refreshClose = defineCommand({
  name: 'statements.close.refresh',
  permission: 'statements.checklist.edit',
  schema: z.object({ checklistId: uuid }),
  async handler(ctx, i) {
    await rows(ctx, 'select statements.close_check_refresh($1,$2)', [ctx.companyId, i.checklistId]);
    return { refreshed: true };
  },
});

/** Accepting a failing check records who and why (§10 check 5). */
export const acceptCheck = defineCommand({
  name: 'statements.check.accept',
  permission: 'statements.check.accept',
  schema: z.object({ checklistId: uuid, taskKey: z.string().min(1), reason: z.string().trim().min(3) }),
  async handler(ctx, i) {
    await rows(ctx, 'select statements.close_accept($1,$2,$3,$4)', [
      ctx.companyId,
      i.checklistId,
      i.taskKey,
      i.reason,
    ]);
    await ctx.emit('statements.blocker.accepted', {
      checklistId: i.checklistId,
      task: i.taskKey,
      reason: i.reason,
    });
    return { accepted: true };
  },
});

export const markCloseTaskDone = defineCommand({
  name: 'statements.close.task_done',
  permission: 'statements.checklist.edit',
  schema: z.object({ checklistId: uuid, taskKey: z.string().min(1) }),
  async handler(ctx, i) {
    await rows(ctx, 'select statements.close_mark_done($1,$2,$3)', [ctx.companyId, i.checklistId, i.taskKey]);
    return { done: true };
  },
});

export const signOffArea = defineCommand({
  name: 'statements.close.sign_off',
  permission: (i: { area: Area }) => `statements.signoff.sign_${i.area}`,
  schema: z.object({ checklistId: uuid, area: z.enum(AREAS) }),
  async handler(ctx, i) {
    await rows(ctx, 'select statements.close_sign_off($1,$2,$3)', [ctx.companyId, i.checklistId, i.area]);
    await ctx.emit('statements.close.signed_off', { checklistId: i.checklistId, area: i.area });
    return { signed: true };
  },
});

export const softCloseMonth = defineCommand({
  name: 'statements.close.soft_close',
  permission: 'statements.close.execute',
  schema: z.object({ checklistId: uuid, reason: z.string().trim().min(3).default('Month-end close') }),
  async handler(ctx, i) {
    await rows(ctx, `select statements.close_period($1,$2,'soft_closed',$3)`, [
      ctx.companyId,
      i.checklistId,
      i.reason,
    ]);
    await ctx.emit('ledger.period.softclosed', { checklistId: i.checklistId, via: 'statements' });
    return { state: 'soft_closed' };
  },
});

export const closeMonth = defineCommand({
  name: 'statements.close.close',
  permission: 'statements.close.execute',
  schema: z.object({ checklistId: uuid, reason: z.string().trim().min(3).default('Month-end close') }),
  async handler(ctx, i) {
    await rows(ctx, `select statements.close_period($1,$2,'closed',$3)`, [
      ctx.companyId,
      i.checklistId,
      i.reason,
    ]);
    await ctx.emit('ledger.period.closed', { checklistId: i.checklistId, via: 'statements' });
    return { state: 'closed' };
  },
});

// ---------------------------------------------------------------------------------------------------------------
// The pack (§3.7): the statements, notes and sign-off names, printed in Arabic, English or both.
export interface StatementDoc {
  definition: { key: string; kind: string; version: number; name_en: string; name_ar: string };
  context: 'company' | 'group';
  currency: string;
  from: string;
  to: string;
  computed_at: string;
  provisional: boolean;
  soft_closed: boolean;
  columns: Array<{ key: string; label_en: string; label_ar: string }>;
  rows: Array<{
    key: string;
    kind: string;
    level: number;
    label_en: string;
    label_ar: string;
    amounts: Record<string, string | null>;
  }>;
  blockers: Array<Record<string, unknown>>;
  rates?: Array<{ company_id: string; rate: string; rate_date: string }>;
}
export interface CashFlowDoc {
  currency: string;
  profit: string;
  sections: Record<
    'operating' | 'investing' | 'financing',
    Array<{ code: string; name_en: string; name_ar: string; amount: string }>
  >;
  totals: Record<string, string>;
  net_change: string;
  actual_change: string;
  unexplained: string;
  opening_cash: string;
  closing_cash: string;
}
export type TrialBalanceRow = {
  code: string;
  name_en: string;
  name_ar: string;
  opening: string;
  debit: string;
  credit: string;
  closing: string;
};
export interface Pack {
  template: string;
  context: 'company' | 'group';
  company: {
    code: string;
    name_en: string;
    name_ar: string;
    legal_name_en: string;
    legal_name_ar: string;
    currency: string;
  };
  from: string;
  to: string;
  provisional: boolean;
  statements: StatementDoc[];
  cashFlow?: CashFlowDoc;
  trialBalance?: TrialBalanceRow[];
  signoffs: Array<{ area: string; name_en: string | null; name_ar: string | null; signed_at: string }>;
  perimeter?: Array<{ code: string; name_en: string; name_ar: string }>;
}

async function definitionFor(ctx: CommandContext, key: string, on: string): Promise<string> {
  const r = await rows<{ id: string }>(
    ctx,
    `select id from statements.definition where company_id=$1 and key=$2 and active and valid_from <= $3::date
        and (valid_to is null or valid_to >= $3::date) order by number desc limit 1`,
    [ctx.companyId, key, on],
  );
  if (!r[0]) throw new CommandError('not_found', `There is no statement definition ${key} in force on ${on}`);
  return r[0].id;
}

/** Builds the pack from the database's own statements. Reads only; the figures are never recomputed in code. */
export async function buildPack(
  ctx: CommandContext,
  input: { template: string; from: string; to: string; context: 'company' | 'group' },
): Promise<Pack> {
  const t = await rows<{ sections: Array<{ type: string; key?: string }> }>(
    ctx,
    'select sections from statements.pack_template where company_id=$1 and key=$2 and active',
    [ctx.companyId, input.template],
  );
  if (!t[0]) throw new CommandError('not_found', 'The pack template does not exist');
  const c = await one<Pack['company']>(
    ctx,
    `select code, name_en, name_ar, legal_name_en, legal_name_ar, base_currency as currency from core.company where id=$1`,
    [ctx.companyId],
  );
  const pack: Pack = {
    template: input.template,
    context: input.context,
    company: c,
    from: input.from,
    to: input.to,
    provisional: false,
    statements: [],
    signoffs: [],
  };
  for (const s of t[0].sections) {
    if (s.type === 'statement' && s.key) {
      const id = await definitionFor(ctx, s.key, input.to);
      const r = await one<{ doc: StatementDoc }>(
        ctx,
        'select statements.run($1,$2,$3::date,$4::date,$5) as doc',
        [ctx.companyId, id, input.from, input.to, input.context],
      );
      pack.statements.push(r.doc);
      if (r.doc.provisional) pack.provisional = true;
    } else if (s.type === 'cash_flow' && input.context === 'company') {
      const r = await one<{ doc: CashFlowDoc }>(
        ctx,
        'select statements.cash_flow($1,$2::date,$3::date) as doc',
        [ctx.companyId, input.from, input.to],
      );
      pack.cashFlow = r.doc;
    } else if (s.type === 'trial_balance' && input.context === 'company') {
      pack.trialBalance = await rows<TrialBalanceRow>(
        ctx,
        `select code, name_en, name_ar, opening::text, debit::text, credit::text, closing::text from statements.trial_balance($1,$2::date,$3::date)`,
        [ctx.companyId, input.from, input.to],
      );
    }
  }
  const cl = await rows<{ id: string }>(
    ctx,
    'select id from statements.checklist where company_id=$1 and period_start=date_trunc($3, $2::date)::date and active',
    [ctx.companyId, input.from, 'month'],
  );
  if (cl[0]) {
    const st = await one<{ s: { signoffs: Pack['signoffs'] } }>(
      ctx,
      'select statements.close_status($1,$2) as s',
      [ctx.companyId, cl[0].id],
    );
    pack.signoffs = st.s.signoffs;
  }
  if (input.context === 'group') {
    pack.perimeter = await rows(
      ctx,
      `select c.code, c.name_en, c.name_ar from consol.group_companies($1) c order by c.code`,
      [ctx.companyId],
    );
  }
  return pack;
}

const esc = (s: unknown) =>
  String(s ?? '').replace(
    /[&<>"']/g,
    (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[ch]!,
  );

/** Exact decimal text with thousands separators; no float ever touches the amount. */
export function formatDecimal(value: string | null | undefined, decimals = 2): string {
  if (value === null || value === undefined || value === '') return '';
  const m = /^(-?)(\d+)(?:\.(\d+))?$/.exec(value);
  if (!m) return value;
  const [, neg, int, frac = ''] = m;
  const f = frac.padEnd(decimals, '0').slice(0, Math.max(decimals, 0));
  const grouped = int!.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  const isZero = /^0*$/.test(int! + f);
  return `${neg && !isZero ? '-' : ''}${grouped}${f ? `.${f}` : ''}`;
}

const T = {
  en: {
    dir: 'ltr',
    pack: 'Financial statements',
    period: 'Period',
    provisional: 'Provisional: the period is still open',
    soft: 'Includes a soft-closed period',
    group: 'Group',
    perimeter: 'Perimeter',
    rates: 'Rates used',
    cash: 'Cash flow statement (indirect method)',
    profit: 'Profit for the period',
    operating: 'Operating activities',
    investing: 'Investing activities',
    financing: 'Financing activities',
    net: 'Net change in cash',
    unexplained: 'Unexplained difference',
    opening: 'Opening cash',
    closing: 'Closing cash',
    tb: 'Trial balance',
    account: 'Account',
    debit: 'Debit',
    credit: 'Credit',
    open: 'Opening',
    close: 'Closing',
    signoff: 'Sign-off',
    computed: 'Computed',
  },
  ar: {
    dir: 'rtl',
    pack: 'القوائم المالية',
    period: 'الفترة',
    provisional: 'مبدئية: الفترة ما زالت مفتوحة',
    soft: 'تشمل فترة مقفلة مبدئيا',
    group: 'المجموعة',
    perimeter: 'نطاق التوحيد',
    rates: 'الأسعار المستخدمة',
    cash: 'قائمة التدفقات النقدية (الطريقة غير المباشرة)',
    profit: 'ربح الفترة',
    operating: 'الأنشطة التشغيلية',
    investing: 'الأنشطة الاستثمارية',
    financing: 'الأنشطة التمويلية',
    net: 'صافي التغير في النقدية',
    unexplained: 'فرق غير مفسر',
    opening: 'النقدية في بداية الفترة',
    closing: 'النقدية في نهاية الفترة',
    tb: 'ميزان المراجعة',
    account: 'الحساب',
    debit: 'مدين',
    credit: 'دائن',
    open: 'الافتتاحي',
    close: 'الختامي',
    signoff: 'الاعتماد',
    computed: 'وقت الاحتساب',
  },
} as const;

function renderLang(pack: Pack, lang: 'en' | 'ar', decimals: number): string {
  const t = T[lang];
  const label = <X extends { label_en: string; label_ar: string }>(x: X) =>
    lang === 'ar' ? x.label_ar : x.label_en;
  const name = <X extends { name_en: string; name_ar: string }>(x: X) =>
    lang === 'ar' ? x.name_ar : x.name_en;
  const cur = pack.company.currency;
  const out: string[] = [];
  out.push(`<section lang="${lang}" dir="${t.dir}" class="pack-lang">`);
  out.push(
    `<header><h1>${esc(lang === 'ar' ? pack.company.legal_name_ar : pack.company.legal_name_en)}</h1>`,
  );
  out.push(`<h2>${pack.context === 'group' ? esc(t.group) + ' · ' : ''}${esc(t.pack)}</h2>`);
  out.push(
    `<p>${esc(t.period)}: <bdi>${esc(pack.from)}</bdi> – <bdi>${esc(pack.to)}</bdi> · <bdi>${esc(pack.statements[0]?.currency ?? cur)}</bdi></p>`,
  );
  if (pack.provisional) out.push(`<p class="banner">${esc(t.provisional)}</p>`);
  if (pack.statements.some((s) => s.soft_closed)) out.push(`<p class="banner">${esc(t.soft)}</p>`);
  out.push('</header>');
  for (const s of pack.statements) {
    out.push(`<h3>${esc(lang === 'ar' ? s.definition.name_ar : s.definition.name_en)}</h3>`);
    out.push('<table><thead><tr><th></th>');
    for (const c of s.columns) out.push(`<th class="num">${esc(label(c))}</th>`);
    out.push('</tr></thead><tbody>');
    for (const r of s.rows) {
      if (r.kind === 'spacer') {
        out.push(`<tr class="spacer"><td colspan="${s.columns.length + 1}"></td></tr>`);
        continue;
      }
      out.push(
        `<tr class="${esc(r.kind)}"><td style="padding-inline-start:${r.level}em">${esc(label(r))}</td>`,
      );
      for (const c of s.columns)
        out.push(`<td class="num"><bdi>${esc(formatDecimal(r.amounts[c.key], decimals))}</bdi></td>`);
      out.push('</tr>');
    }
    out.push('</tbody></table>');
    for (const b of s.blockers) out.push(`<p class="banner">${esc(String(b['key']))}</p>`);
    out.push(`<p class="note">${esc(t.computed)}: <bdi>${esc(s.computed_at)}</bdi></p>`);
    if (s.rates?.length) {
      out.push(
        `<p class="note">${esc(t.rates)}: ${s.rates.map((x) => `<bdi>${esc(x.rate)} (${esc(x.rate_date)})</bdi>`).join(' · ')}</p>`,
      );
    }
  }
  if (pack.cashFlow) {
    const cf = pack.cashFlow;
    out.push(`<h3>${esc(t.cash)}</h3><table><tbody>`);
    out.push(
      `<tr class="total"><td>${esc(t.profit)}</td><td class="num"><bdi>${esc(formatDecimal(cf.profit, decimals))}</bdi></td></tr>`,
    );
    for (const cat of ['operating', 'investing', 'financing'] as const) {
      out.push(`<tr class="heading"><td colspan="2">${esc(t[cat])}</td></tr>`);
      for (const it of cf.sections[cat])
        out.push(
          `<tr><td style="padding-inline-start:1em">${esc(name(it))}</td><td class="num"><bdi>${esc(formatDecimal(it.amount, decimals))}</bdi></td></tr>`,
        );
    }
    out.push(
      `<tr class="total"><td>${esc(t.net)}</td><td class="num"><bdi>${esc(formatDecimal(cf.net_change, decimals))}</bdi></td></tr>`,
    );
    out.push(
      `<tr><td>${esc(t.unexplained)}</td><td class="num"><bdi>${esc(formatDecimal(cf.unexplained, decimals))}</bdi></td></tr>`,
    );
    out.push(
      `<tr><td>${esc(t.opening)}</td><td class="num"><bdi>${esc(formatDecimal(cf.opening_cash, decimals))}</bdi></td></tr>`,
    );
    out.push(
      `<tr class="total"><td>${esc(t.closing)}</td><td class="num"><bdi>${esc(formatDecimal(cf.closing_cash, decimals))}</bdi></td></tr>`,
    );
    out.push('</tbody></table>');
  }
  if (pack.trialBalance) {
    out.push(
      `<h3>${esc(t.tb)}</h3><table><thead><tr><th>${esc(t.account)}</th><th class="num">${esc(t.open)}</th><th class="num">${esc(t.debit)}</th><th class="num">${esc(t.credit)}</th><th class="num">${esc(t.close)}</th></tr></thead><tbody>`,
    );
    for (const r of pack.trialBalance)
      out.push(
        `<tr><td><bdi>${esc(r.code)}</bdi> ${esc(name(r))}</td>` +
          [r.opening, r.debit, r.credit, r.closing]
            .map((v) => `<td class="num"><bdi>${esc(formatDecimal(v, decimals))}</bdi></td>`)
            .join('') +
          '</tr>',
      );
    out.push('</tbody></table>');
  }
  if (pack.perimeter?.length)
    out.push(
      `<p class="note">${esc(t.perimeter)}: ${pack.perimeter.map((p) => esc(name(p))).join(' · ')}</p>`,
    );
  if (pack.signoffs.length) {
    out.push(`<h3>${esc(t.signoff)}</h3><ul>`);
    for (const s of pack.signoffs)
      out.push(
        `<li><bdi>${esc(s.area)}</bdi>: ${esc((lang === 'ar' ? s.name_ar : s.name_en) || '')} <bdi>${esc(s.signed_at)}</bdi></li>`,
      );
    out.push('</ul>');
  }
  out.push('</section>');
  return out.join('\n');
}

/**
 * The printable pack in Arabic, English or both (§3.7, §10 check 6). Each language block carries its own `dir` and `lang`;
 * the stylesheet uses logical properties only and no colour literals.
 */
export function renderPack(pack: Pack, languages: 'en' | 'ar' | 'both', decimals = 2): string {
  const langs: Array<'en' | 'ar'> = languages === 'both' ? ['en', 'ar'] : [languages];
  const css = `body{font-family:system-ui,sans-serif;margin:0;padding-inline:2em}
.pack-lang{margin-block:2em;page-break-after:always}
table{border-collapse:collapse;inline-size:100%}
th,td{padding-block:.25em;padding-inline:.5em;text-align:start;border-block-end:1px solid color-mix(in srgb,currentColor 20%,transparent)}
.num{text-align:end;font-variant-numeric:tabular-nums}
tr.total td,tr.heading td{font-weight:700}
.banner{border-inline-start:4px solid currentColor;padding-inline-start:.5em;font-weight:700}
.note{opacity:.7}`;
  return `<!DOCTYPE html><html lang="${langs[0]}" dir="${T[langs[0]!].dir}"><head><meta charset="utf-8"><title>${esc(pack.company.name_en)}</title><style>${css}</style></head><body>${langs.map((l) => renderLang(pack, l, decimals)).join('\n')}</body></html>`;
}

/** Issues a pack: builds it, renders it, and records who issued it with its content hash. */
export const issuePack = defineCommand({
  name: 'statements.pack.issue',
  permission: 'statements.pack.create',
  schema: z.object({
    template: z.string().default('standard'),
    from: iso,
    to: iso,
    context: z.enum(['company', 'group']).default('company'),
    languages: z.enum(['en', 'ar', 'both']).default('both'),
  }),
  async handler(ctx, i) {
    const pack = await buildPack(ctx, i);
    const dec = await one<{ decimals: number }>(ctx, 'select decimals from core.currency where code=$1', [
      pack.statements[0]?.currency ?? pack.company.currency,
    ]);
    const html = renderPack(pack, i.languages, dec.decimals);
    const hash = createHash('sha256').update(html).digest('hex');
    const r = await one<{ id: string }>(
      ctx,
      `insert into statements.pack (company_id, template_key, context, period_from, period_to, languages, provisional, content_hash, issued_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,auth.uid()) returning id`,
      [
        ctx.companyId,
        i.template,
        i.context,
        i.from,
        i.to,
        i.languages === 'both' ? ['en', 'ar'] : [i.languages],
        pack.provisional,
        hash,
      ],
    );
    await ctx.emit('statements.pack.issued', { packId: r.id, provisional: pack.provisional });
    return { id: r.id, hash, provisional: pack.provisional, html };
  },
});
