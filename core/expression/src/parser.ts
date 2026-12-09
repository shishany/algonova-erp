/** The expression language (screen-engine.md §5.4): parsed into a tree, never SQL, never eval. */
export type Node =
  | { t: 'num'; v: string }
  | { t: 'str'; v: string }
  | { t: 'bool'; v: boolean }
  | { t: 'ref'; path: string[] }
  | { t: 'call'; name: string; args: Node[] }
  | { t: 'un'; op: 'not' | '-'; a: Node }
  | { t: 'bin'; op: string; a: Node; b: Node }
  | { t: 'between'; a: Node; lo: Node; hi: Node }
  | { t: 'in'; a: Node; list: Node[] }
  | { t: 'empty'; a: Node; negate: boolean };

export class ExpressionError extends Error {}

interface Tok {
  k: 'num' | 'str' | 'id' | 'op' | 'end';
  v: string;
  at: number;
}

const OPS = ['<=', '>=', '!=', '=', '<', '>', '+', '-', '*', '/', '(', ')', ','];

function lex(src: string): Tok[] {
  const out: Tok[] = [];
  let i = 0;
  while (i < src.length) {
    const c = src[i]!;
    if (/\s/.test(c)) {
      i += 1;
    } else if (/\d/.test(c)) {
      const m = /^\d+(?:\.\d+)?/.exec(src.slice(i))!;
      out.push({ k: 'num', v: m[0], at: i });
      i += m[0].length;
    } else if (c === "'") {
      const end = src.indexOf("'", i + 1);
      if (end < 0) throw new ExpressionError(`Unterminated text at ${i}`);
      out.push({ k: 'str', v: src.slice(i + 1, end), at: i });
      i = end + 1;
    } else if (/[A-Za-z_]/.test(c)) {
      const m = /^[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*/.exec(src.slice(i))!;
      out.push({ k: 'id', v: m[0], at: i });
      i += m[0].length;
    } else {
      const op = OPS.find((o) => src.startsWith(o, i));
      if (!op) throw new ExpressionError(`Unexpected character "${c}" at ${i}`);
      out.push({ k: 'op', v: op, at: i });
      i += op.length;
    }
  }
  out.push({ k: 'end', v: '', at: src.length });
  return out;
}

export function parse(src: string): Node {
  const toks = lex(src);
  let p = 0;
  const peek = () => toks[p]!;
  const word = (w: string) => peek().k === 'id' && peek().v.toLowerCase() === w;
  const eatOp = (v: string) => {
    if (peek().k === 'op' && peek().v === v) {
      p += 1;
      return true;
    }
    return false;
  };
  const expectOp = (v: string) => {
    if (!eatOp(v)) throw new ExpressionError(`Expected "${v}" at ${peek().at}`);
  };

  function or(): Node {
    let a = and();
    while (word('or')) {
      p += 1;
      a = { t: 'bin', op: 'or', a, b: and() };
    }
    return a;
  }
  function and(): Node {
    let a = not();
    while (word('and')) {
      p += 1;
      a = { t: 'bin', op: 'and', a, b: not() };
    }
    return a;
  }
  function not(): Node {
    if (word('not')) {
      p += 1;
      return { t: 'un', op: 'not', a: not() };
    }
    return compare();
  }
  function compare(): Node {
    const a = sum();
    const t = peek();
    if (t.k === 'op' && ['=', '!=', '<', '<=', '>', '>='].includes(t.v)) {
      p += 1;
      return { t: 'bin', op: t.v, a, b: sum() };
    }
    if (word('in')) {
      p += 1;
      expectOp('(');
      const list: Node[] = [or()];
      while (eatOp(',')) list.push(or());
      expectOp(')');
      return { t: 'in', a, list };
    }
    if (word('between')) {
      p += 1;
      const lo = sum();
      if (!word('and')) throw new ExpressionError(`Expected "and" at ${peek().at}`);
      p += 1;
      return { t: 'between', a, lo, hi: sum() };
    }
    if (word('is')) {
      p += 1;
      let negate = false;
      if (word('not')) {
        negate = true;
        p += 1;
      }
      if (!word('empty')) throw new ExpressionError(`Expected "empty" at ${peek().at}`);
      p += 1;
      return { t: 'empty', a, negate };
    }
    return a;
  }
  function sum(): Node {
    let a = prod();
    while (peek().k === 'op' && (peek().v === '+' || peek().v === '-')) {
      const op = toks[p++]!.v;
      a = { t: 'bin', op, a, b: prod() };
    }
    return a;
  }
  function prod(): Node {
    let a = unary();
    while (peek().k === 'op' && (peek().v === '*' || peek().v === '/')) {
      const op = toks[p++]!.v;
      a = { t: 'bin', op, a, b: unary() };
    }
    return a;
  }
  function unary(): Node {
    if (eatOp('-')) return { t: 'un', op: '-', a: unary() };
    return atom();
  }
  function atom(): Node {
    const t = peek();
    if (t.k === 'num') {
      p += 1;
      return { t: 'num', v: t.v };
    }
    if (t.k === 'str') {
      p += 1;
      return { t: 'str', v: t.v };
    }
    if (eatOp('(')) {
      const e = or();
      expectOp(')');
      return e;
    }
    if (t.k === 'id') {
      p += 1;
      const lower = t.v.toLowerCase();
      if (lower === 'true' || lower === 'false') return { t: 'bool', v: lower === 'true' };
      if (peek().k === 'op' && peek().v === '(') {
        p += 1;
        const args: Node[] = [];
        if (!eatOp(')')) {
          args.push(or());
          while (eatOp(',')) args.push(or());
          expectOp(')');
        }
        return { t: 'call', name: t.v, args };
      }
      return { t: 'ref', path: t.v.split('.') };
    }
    throw new ExpressionError(`Unexpected ${t.k === 'end' ? 'end of expression' : `"${t.v}"`} at ${t.at}`);
  }

  const tree = or();
  if (peek().k !== 'end') throw new ExpressionError(`Unexpected "${peek().v}" at ${peek().at}`);
  return tree;
}

/** Every field reference in the tree (first path segment and full path), for the change-set validator. */
export function references(node: Node): string[][] {
  switch (node.t) {
    case 'ref':
      return [node.path];
    case 'call':
      return node.args.flatMap(references);
    case 'un':
      return references(node.a);
    case 'bin':
      return [...references(node.a), ...references(node.b)];
    case 'between':
      return [...references(node.a), ...references(node.lo), ...references(node.hi)];
    case 'in':
      return [...references(node.a), ...node.list.flatMap(references)];
    case 'empty':
      return references(node.a);
    default:
      return [];
  }
}
