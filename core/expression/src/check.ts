import { FUNCTIONS } from './evaluate';
import { ExpressionError, parse, type Node } from './parser';

export interface FieldInfo {
  type: string;
  currencyField?: string;
}
/** What an expression may mention: the entity's fields, its lines, linked entities one step away, and the context. */
export interface SchemaInfo {
  fields: Record<string, FieldInfo>;
  lines?: Record<string, FieldInfo>;
  links?: Record<string, Record<string, FieldInfo>>;
  context?: string[];
}

const NUMERIC = new Set(['decimal', 'quantity', 'money', 'percent', 'integer']);

/** Type-checks an expression against an entity (§4.3 validate). Returns every problem; empty means it is sound. */
export function checkExpression(src: string, schema: SchemaInfo): string[] {
  let tree: Node;
  try {
    tree = parse(src);
  } catch (e) {
    return [e instanceof ExpressionError ? e.message : String(e)];
  }
  const errors: string[] = [];
  const typeOf = (n: Node): { type: string; currency?: string } | undefined => {
    switch (n.t) {
      case 'num':
        return { type: 'decimal' };
      case 'str':
        return { type: 'text' };
      case 'bool':
        return { type: 'boolean' };
      case 'ref': {
        const [head, field] = n.path;
        if (n.path.length === 1) {
          const f = schema.fields[head!];
          if (!f) {
            errors.push(`Unknown field ${n.path.join('.')}`);
            return undefined;
          }
          return { type: f.type, currency: f.currencyField };
        }
        if (n.path.length === 2) {
          if (head === 'lines') {
            const f = schema.lines?.[field!];
            if (!f) errors.push(`Unknown line field ${n.path.join('.')}`);
            return f ? { type: f.type, currency: f.currencyField } : undefined;
          }
          if (schema.links?.[head!]) {
            const f = schema.links[head!]![field!];
            if (!f) errors.push(`Unknown field ${n.path.join('.')} on the linked record`);
            return f ? { type: f.type } : undefined;
          }
          if (schema.context?.includes(n.path.join('.'))) return { type: 'text' };
        }
        errors.push(`Unknown field ${n.path.join('.')}`);
        return undefined;
      }
      case 'call': {
        if (!FUNCTIONS[n.name.toLowerCase()]) errors.push(`Unknown function ${n.name}`);
        n.args.forEach(typeOf);
        return { type: ['concat'].includes(n.name) ? 'text' : 'decimal' };
      }
      case 'un':
        typeOf(n.a);
        return n.op === 'not' ? { type: 'boolean' } : { type: 'decimal' };
      case 'between':
        typeOf(n.a);
        typeOf(n.lo);
        typeOf(n.hi);
        return { type: 'boolean' };
      case 'in':
        typeOf(n.a);
        n.list.forEach(typeOf);
        return { type: 'boolean' };
      case 'empty':
        typeOf(n.a);
        return { type: 'boolean' };
      case 'bin': {
        const a = typeOf(n.a);
        const b = typeOf(n.b);
        if (
          ['+', '-'].includes(n.op) &&
          a?.type === 'money' &&
          b?.type === 'money' &&
          a.currency !== b.currency
        )
          errors.push('Amounts in different currencies cannot be added or subtracted');
        if (['+', '-', '*', '/'].includes(n.op)) {
          for (const x of [a, b]) if (x && !NUMERIC.has(x.type)) errors.push(`${n.op} needs numbers`);
          return a?.type === 'money' || b?.type === 'money'
            ? { type: 'money', currency: a?.currency ?? b?.currency }
            : { type: 'decimal' };
        }
        return { type: 'boolean' };
      }
    }
  };
  typeOf(tree);
  return errors;
}
