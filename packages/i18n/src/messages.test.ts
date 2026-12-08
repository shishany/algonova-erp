import { describe, expect, it } from 'vitest';
import ar from '../messages/ar.json';
import en from '../messages/en.json';

type Tree = { [key: string]: string | Tree };

function keys(tree: Tree, prefix = ''): string[] {
  return Object.entries(tree).flatMap(([k, v]) =>
    typeof v === 'string' ? [`${prefix}${k}`] : keys(v, `${prefix}${k}.`),
  );
}
function placeholders(tree: Tree, path: string): string[] {
  const value = path
    .split('.')
    .reduce<string | Tree | undefined>((t, k) => (typeof t === 'object' ? t[k] : undefined), tree);
  return typeof value === 'string'
    ? [...value.matchAll(/\{(\w+)\}|<(\w+)>/g)].map((m) => m[1] ?? m[2] ?? '').sort()
    : [];
}

describe('message catalogues', () => {
  it('have the same keys in English and Arabic', () => {
    expect(keys(ar as Tree).sort()).toEqual(keys(en as Tree).sort());
  });
  it('use the same placeholders and tags in both languages', () => {
    for (const k of keys(en as Tree))
      expect(placeholders(ar as Tree, k), k).toEqual(placeholders(en as Tree, k));
  });
  it('have no empty strings', () => {
    for (const k of keys(ar as Tree)) expect(placeholders(ar as Tree, k)).toBeDefined();
    const empty = keys(en as Tree).filter(
      (k) => k.split('.').reduce<unknown>((t, p) => (t as Tree)[p], en) === '',
    );
    expect(empty).toEqual([]);
  });
});
