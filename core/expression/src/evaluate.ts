import { Decimal } from './decimal';
import { ExpressionError, type Node } from './parser';

export type Value = null | boolean | string | Decimal | Value[];

/** What an evaluation can see: the record, its lines, a linked record one step away, the user, the company, dated configuration. */
export interface Env {
  /** Resolves a path such as ['net_amount'], ['lines', 'qty'] or ['party', 'credit_limit']. Undefined and null are both "empty". */
  get: (path: string[]) => Value | undefined;
  /** Today in Riyadh time, `YYYY-MM-DD`. */
  today: string;
  /** Dated configuration (CLAUDE.md rule 6), by key and date. */
  config?: (key: string, on: string) => Value | undefined;
  /** Public holidays of the company calendar, `YYYY-MM-DD`. Friday and Saturday are the weekend. */
  holidays?: ReadonlySet<string>;
}

const isDec = (v: Value | undefined): v is Decimal => v instanceof Decimal;

function dec(v: Value | undefined, what: string): Decimal {
  if (isDec(v)) return v;
  if (typeof v === 'string' && /^-?\d+(\.\d+)?$/.test(v)) return Decimal.parse(v);
  throw new ExpressionError(`${what} is not a number`);
}

function dayNumber(iso: string): number {
  const [y, m, d] = iso.split('-').map(Number) as [number, number, number];
  return Math.floor(Date.UTC(y, m - 1, d) / 86_400_000);
}
function fromDayNumber(n: number): string {
  return new Date(n * 86_400_000).toISOString().slice(0, 10);
}

/** Working days after `from` up to and including `to`: the company calendar (Friday and Saturday off, holidays off). */
export function businessDaysBetween(
  from: string,
  to: string,
  holidays: ReadonlySet<string> = new Set(),
): number {
  let a = dayNumber(from);
  const b = dayNumber(to);
  const sign = b >= a ? 1 : -1;
  let n = 0;
  while (a !== b) {
    a += sign;
    const iso = fromDayNumber(a);
    const dow = new Date(a * 86_400_000).getUTCDay(); // 5 = Friday, 6 = Saturday
    if (dow !== 5 && dow !== 6 && !holidays.has(iso)) n += sign;
  }
  return n;
}

/** Adds working days (positive or negative) on the company calendar. */
export function addBusinessDays(
  from: string,
  days: number,
  holidays: ReadonlySet<string> = new Set(),
): string {
  let a = dayNumber(from);
  let left = Math.abs(days);
  const step = days >= 0 ? 1 : -1;
  while (left > 0) {
    a += step;
    const dow = new Date(a * 86_400_000).getUTCDay();
    if (dow !== 5 && dow !== 6 && !holidays.has(fromDayNumber(a))) left -= 1;
  }
  return fromDayNumber(a);
}

export const FUNCTIONS: Record<string, (args: Value[], env: Env) => Value> = {
  sum: ([list]) =>
    Array.isArray(list)
      ? list.reduce<Decimal>((s, v) => (v == null ? s : s.add(dec(v, 'sum'))), Decimal.ZERO)
      : null,
  count: ([list]) => (Array.isArray(list) ? Decimal.from(list.length) : null),
  min: ([list]) => {
    if (!Array.isArray(list) || list.length === 0) return null;
    return list.map((v) => dec(v, 'min')).reduce((a, b) => (b.cmp(a) < 0 ? b : a));
  },
  max: ([list]) => {
    if (!Array.isArray(list) || list.length === 0) return null;
    return list.map((v) => dec(v, 'max')).reduce((a, b) => (b.cmp(a) > 0 ? b : a));
  },
  round: ([x, n]) =>
    x == null ? null : dec(x, 'round').round(Number(dec(n ?? Decimal.ZERO, 'round').toString())),
  if: ([c, a, b]) => (c === true ? (a ?? null) : (b ?? null)),
  days_between: ([a, b]) =>
    typeof a === 'string' && typeof b === 'string' ? Decimal.from(dayNumber(b) - dayNumber(a)) : null,
  add_days: ([d, n]) =>
    typeof d === 'string' && n != null
      ? fromDayNumber(dayNumber(d) + Number(dec(n, 'add_days').toString()))
      : null,
  business_days_between: ([a, b], env) =>
    typeof a === 'string' && typeof b === 'string'
      ? Decimal.from(businessDaysBetween(a, b, env.holidays))
      : null,
  year: ([d]) => (typeof d === 'string' ? Decimal.from(Number(d.slice(0, 4))) : null),
  month: ([d]) => (typeof d === 'string' ? Decimal.from(Number(d.slice(5, 7))) : null),
  concat: (args) => (args.some((a) => a == null) ? null : args.map((a) => String(a)).join('')),
  today: (_a, env) => env.today,
  config: ([key, on], env) => {
    if (typeof key !== 'string') return null;
    return env.config?.(key, typeof on === 'string' ? on : env.today) ?? null;
  },
};

function equal(a: Value, b: Value): boolean {
  if (isDec(a) || isDec(b)) {
    try {
      return dec(a, 'compare').cmp(dec(b, 'compare')) === 0;
    } catch {
      return false;
    }
  }
  return a === b;
}

function order(a: Value, b: Value): number | undefined {
  if (isDec(a) || isDec(b)) {
    try {
      return dec(a, 'compare').cmp(dec(b, 'compare'));
    } catch {
      return undefined;
    }
  }
  if (typeof a === 'string' && typeof b === 'string') return a < b ? -1 : a > b ? 1 : 0;
  return undefined;
}

const isEmpty = (v: Value | undefined) =>
  v === null || v === undefined || v === '' || (Array.isArray(v) && v.length === 0);

/** Evaluates a tree. Any comparison with an empty value is false, except `is empty` (§5.4). */
export function evaluate(node: Node, env: Env): Value {
  switch (node.t) {
    case 'num':
      return Decimal.parse(node.v);
    case 'str':
      return node.v;
    case 'bool':
      return node.v;
    case 'ref': {
      const v = env.get(node.path);
      return v === undefined ? null : v;
    }
    case 'call': {
      const fn = FUNCTIONS[node.name.toLowerCase()];
      if (!fn) throw new ExpressionError(`Unknown function ${node.name}`);
      return fn(
        node.args.map((a) => evaluate(a, env)),
        env,
      );
    }
    case 'un': {
      const v = evaluate(node.a, env);
      if (node.op === 'not') return v === null ? false : !v;
      return v === null ? null : Decimal.ZERO.sub(dec(v, 'negation'));
    }
    case 'empty': {
      const e = isEmpty(evaluate(node.a, env));
      return node.negate ? !e : e;
    }
    case 'between': {
      const v = evaluate(node.a, env);
      const lo = evaluate(node.lo, env);
      const hi = evaluate(node.hi, env);
      if (isEmpty(v) || isEmpty(lo) || isEmpty(hi)) return false;
      const a = order(v, lo);
      const b = order(v, hi);
      return a !== undefined && b !== undefined && a >= 0 && b <= 0;
    }
    case 'in': {
      const v = evaluate(node.a, env);
      if (isEmpty(v)) return false;
      return node.list.some((n) => equal(v, evaluate(n, env)));
    }
    case 'bin': {
      if (node.op === 'and') return evaluate(node.a, env) === true && evaluate(node.b, env) === true;
      if (node.op === 'or') return evaluate(node.a, env) === true || evaluate(node.b, env) === true;
      const a = evaluate(node.a, env);
      const b = evaluate(node.b, env);
      if (['+', '-', '*', '/'].includes(node.op)) {
        if (isEmpty(a) || isEmpty(b)) return null;
        const x = dec(a, 'left side');
        const y = dec(b, 'right side');
        return node.op === '+'
          ? x.add(y)
          : node.op === '-'
            ? x.sub(y)
            : node.op === '*'
              ? x.mul(y)
              : x.div(y);
      }
      if (isEmpty(a) || isEmpty(b)) return false;
      if (node.op === '=') return equal(a, b);
      if (node.op === '!=') return !equal(a, b);
      const c = order(a, b);
      if (c === undefined) return false;
      return node.op === '<' ? c < 0 : node.op === '<=' ? c <= 0 : node.op === '>' ? c > 0 : c >= 0;
    }
  }
}

/** Converts a raw database or JSON value to an expression value by field type. */
export function toValue(type: string, raw: unknown): Value {
  if (raw === null || raw === undefined) return null;
  if (['decimal', 'quantity', 'money', 'percent', 'integer'].includes(type)) return Decimal.from(String(raw));
  if (type === 'boolean') return raw === true || raw === 'true';
  if (type === 'date' || type === 'datetime') return String(raw).slice(0, 10);
  if (Array.isArray(raw)) return raw.map((x) => toValue('text', x));
  return String(raw);
}
