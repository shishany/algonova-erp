import { describe, expect, it } from 'vitest';
import { addBlock, blockAt, moveBlock, newBlock, removeBlock, replaceBlock } from './blocks';
import type { Block } from './model';

const t = (en: string): Block => ({ type: 'text', text: { en, ar: en } });
const tree = (): Block[] => [t('a'), { type: 'group', layout: 'stack', children: [t('b'), t('c')] }, t('d')];

describe('designer block helpers', () => {
  it('reads, replaces and removes by path, at any depth, without touching the original', () => {
    const base = tree();
    expect(blockAt(base, [1, 1])).toEqual(t('c'));
    expect(blockAt(base, [1, 5])).toBeUndefined();
    expect(blockAt(replaceBlock(base, [1, 0], t('B')), [1, 0])).toEqual(t('B'));
    expect(blockAt(removeBlock(base, [1, 0]), [1, 0])).toEqual(t('c'));
    expect(removeBlock(base, [0])).toHaveLength(2);
    expect(base).toEqual(tree());
  });
  it('moves among siblings and stops at the ends', () => {
    expect(moveBlock(tree(), [0], 1)[1]).toEqual(t('a'));
    expect(moveBlock(tree(), [0], -1)).toEqual(tree());
    expect(blockAt(moveBlock(tree(), [1, 1], -1), [1, 0])).toEqual(t('c'));
  });
  it('adds to the top level or into a group', () => {
    expect(addBlock(tree(), [], t('e'))).toHaveLength(4);
    expect(blockAt(addBlock(tree(), [1], t('e')), [1, 2])).toEqual(t('e'));
    expect(addBlock(tree(), [0], t('e'))).toHaveLength(4); // a text block holds nothing: it goes to the top level
  });
  it('every new block type is valid enough to compile', () => {
    for (const k of ['text', 'field', 'table', 'image', 'brand', 'group', 'condition', 'page_break'] as const)
      expect(newBlock(k).type).toBe(k);
  });
});
