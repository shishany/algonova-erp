import type { Block } from './model';

// Editing helpers for the designer (report-designer.md §4.3): a block is addressed by its path of indexes, `[2, 0]` being
// the first child of the third block. Pure and immutable: each helper returns a new tree.

export type BlockPath = number[];

const hasChildren = (b: Block): b is Extract<Block, { children: Block[] }> =>
  b.type === 'group' || b.type === 'condition';

export function blockAt(blocks: Block[], path: BlockPath): Block | undefined {
  let list = blocks;
  let found: Block | undefined;
  for (const i of path) {
    found = list[i];
    if (!found) return undefined;
    list = hasChildren(found) ? found.children : [];
  }
  return found;
}

/** Applies `fn` to the list that holds the block at `path` (its siblings), with the block's index in it. */
function inParent(
  blocks: Block[],
  path: BlockPath,
  fn: (siblings: Block[], index: number) => Block[],
): Block[] {
  const [head, ...rest] = path;
  if (head === undefined) return blocks;
  if (rest.length === 0) return fn(blocks, head);
  return blocks.map((b, i) =>
    i === head && hasChildren(b) ? { ...b, children: inParent(b.children, rest, fn) } : b,
  );
}

export const replaceBlock = (blocks: Block[], path: BlockPath, next: Block): Block[] =>
  inParent(blocks, path, (s, i) => s.map((b, j) => (j === i ? next : b)));

export const removeBlock = (blocks: Block[], path: BlockPath): Block[] =>
  inParent(blocks, path, (s, i) => s.filter((_b, j) => j !== i));

/** Moves the block one place up or down among its siblings. */
export const moveBlock = (blocks: Block[], path: BlockPath, by: -1 | 1): Block[] =>
  inParent(blocks, path, (s, i) => {
    const j = i + by;
    if (j < 0 || j >= s.length) return s;
    const out = [...s];
    const a = out[i] as Block;
    out[i] = out[j] as Block;
    out[j] = a;
    return out;
  });

/** Adds a block after the block at `path`, or at the end of the container at `parent` (the top level when empty). */
export function addBlock(blocks: Block[], parent: BlockPath, block: Block): Block[] {
  if (parent.length === 0) return [...blocks, block];
  const target = blockAt(blocks, parent);
  if (!target || !hasChildren(target)) return [...blocks, block];
  return replaceBlock(blocks, parent, { ...target, children: [...target.children, block] });
}

/** A new block of a type with usable defaults (the designer fills the rest). */
export function newBlock(type: Block['type']): Block {
  switch (type) {
    case 'text':
      return { type: 'text', text: { en: 'Text', ar: 'نص' }, style: 'body' };
    case 'field':
      return { type: 'field', field: '', format: 'text' };
    case 'table':
      return {
        type: 'table',
        source: '',
        columns: [{ field: '', label: { en: 'Column', ar: 'عمود' }, format: 'text' }],
      };
    case 'image':
      return { type: 'image', asset: 'logo', widthMm: 40 };
    case 'brand':
      return { type: 'brand', part: 'legal' };
    case 'group':
      return { type: 'group', layout: 'stack', children: [] };
    case 'condition':
      return { type: 'condition', when: { field: '', op: 'exists' }, children: [] };
    case 'page_break':
      return { type: 'page_break' };
  }
}
