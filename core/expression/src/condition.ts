import { Decimal } from './decimal';

/**
 * The JSON condition builder shared by workflow start conditions and step conditions, notification rules and numbering
 * selection: an OR of AND groups. No SQL anywhere (workflow-engine.md §6 rule 1).
 */
export type Op =
  | '='
  | '!='
  | '>'
  | '>='
  | '<'
  | '<='
  | 'in'
  | 'notIn'
  | 'isEmpty'
  | 'notEmpty'
  | 'between'
  | 'contains';

export interface Term {
  field: string;
  op: Op;
  /** Amounts and numbers are strings (exact decimals). */
  value?: string | string[];
  /** A money threshold names its own currency (workflow-engine.md §5). */
  currency?: string;
}
export interface Condition {
  any?: { all: Term[] }[];
}

export interface ConditionContext {
  /** Field values by name, strings for numbers and amounts. */
  fields: Record<string, unknown>;
  /** Currency of the document's amounts. */
  currency?: string;
  /** Dated rate to convert `from` to `to` on the document date, if one exists. */
  rateFor?: (from: string, to: string) => string | undefined;
}

const isNumeric = (s: unknown): s is string => typeof s === 'string' && /^-?\d+(\.\d+)?$/.test(s);

function compare(op: Op, actual: unknown, wanted: string | string[] | undefined): boolean {
  if (op === 'isEmpty') return actual === null || actual === undefined || actual === '';
  if (op === 'notEmpty') return !(actual === null || actual === undefined || actual === '');
  if (actual === null || actual === undefined || actual === '') return false;
  const a = Array.isArray(actual) ? actual.map(String) : [String(actual)];
  if (op === 'in') return (Array.isArray(wanted) ? wanted : [String(wanted)]).some((w) => a.includes(w));
  if (op === 'notIn') return !(Array.isArray(wanted) ? wanted : [String(wanted)]).some((w) => a.includes(w));
  if (op === 'contains') return a.some((x) => x.toLowerCase().includes(String(wanted).toLowerCase()));
  if (op === 'between' && Array.isArray(wanted) && wanted.length === 2) {
    return compare('>=', actual, wanted[0]) && compare('<=', actual, wanted[1]);
  }
  const w = Array.isArray(wanted) ? wanted[0] : wanted;
  if (w === undefined) return false;
  const x = a[0]!;
  if (isNumeric(x) && isNumeric(w)) {
    const c = Decimal.parse(x).cmp(Decimal.parse(w));
    return op === '='
      ? c === 0
      : op === '!='
        ? c !== 0
        : op === '>'
          ? c > 0
          : op === '>='
            ? c >= 0
            : op === '<'
              ? c < 0
              : c <= 0;
  }
  return op === '='
    ? x === w
    : op === '!='
      ? x !== w
      : op === '>'
        ? x > w
        : op === '>='
          ? x >= w
          : op === '<'
            ? x < w
            : x <= w;
}

/** An empty or missing condition always matches. */
export function evaluateCondition(cond: Condition | null | undefined, ctx: ConditionContext): boolean {
  if (!cond?.any || cond.any.length === 0) return true;

  // Money thresholds in a currency other than the document's: convert at the dated rate; with no rate the stricter path
  // applies, i.e. the condition is true (workflow-engine.md §5).
  const evalTerm = (t: Term): boolean => {
    if (t.currency && ctx.currency && t.currency !== ctx.currency) {
      const rate = ctx.rateFor?.(ctx.currency, t.currency);
      if (rate === undefined) return true;
      const raw = ctx.fields[t.field];
      if (!isNumeric(raw)) return false;
      const converted = Decimal.parse(raw).mul(Decimal.parse(rate)).toString();
      return compare(t.op, converted, t.value);
    }
    return compare(t.op, ctx.fields[t.field], t.value);
  };
  return cond.any.some((g) => g.all.every(evalTerm));
}

/** Field names used in a condition, for validation against a scenario's condition fields. */
export function conditionFields(cond: Condition | null | undefined): string[] {
  return [...new Set((cond?.any ?? []).flatMap((g) => g.all.map((t) => t.field)))];
}
