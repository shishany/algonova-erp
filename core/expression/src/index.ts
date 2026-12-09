export * from './check';
export * from './condition';
export * from './decimal';
export * from './evaluate';
export * from './parser';

import { evaluate, type Env, type Value } from './evaluate';
import { parse } from './parser';

/** Parses and evaluates in one step. */
export function run(src: string, env: Env): Value {
  return evaluate(parse(src), env);
}
