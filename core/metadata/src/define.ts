import { FIELD_TYPES, type EntityDef, type PageType, type ScreenDef, type ValueListDef } from './types';

const hasBoth = (b?: { en: string; ar: string }) => !!b && b.en.trim() !== '' && b.ar.trim() !== '';

/** Declares an entity. Throws at module load when a definition is unsound, so a bad definition never reaches the database. */
export function defineEntity(def: EntityDef): EntityDef {
  if (!/^[a-z_]+\.[a-z_]+$/.test(def.key)) throw new Error(`Entity key ${def.key} must be module.object`);
  if (!hasBoth(def.label) || !hasBoth(def.plural))
    throw new Error(`${def.key}: labels need Arabic and English`);
  for (const [code, f] of Object.entries(def.fields)) {
    if (!FIELD_TYPES.includes(f.type)) throw new Error(`${def.key}.${code}: unknown type ${f.type}`);
    if (!hasBoth(f.label)) throw new Error(`${def.key}.${code}: label needs Arabic and English`);
    if (/^x_/.test(code)) throw new Error(`${def.key}.${code}: x_ is reserved for company custom fields`);
    if (f.type === 'money' && !f.currencyField)
      throw new Error(`${def.key}.${code}: money names its currency field`);
    if (f.type === 'link' && !f.to) throw new Error(`${def.key}.${code}: link names its entity`);
  }
  if (def.statusField && !def.fields[def.statusField]) throw new Error(`${def.key}: status field missing`);
  return def;
}

export function defineScreen(def: ScreenDef): ScreenDef {
  const types: PageType[] = ['overview', 'list', 'object', 'worklist', 'monitor', 'job', 'upload'];
  if (!types.includes(def.pageType)) throw new Error(`${def.key}: unknown page type`);
  return { groupCapable: false, ...def };
}

export function defineValueList(def: ValueListDef): ValueListDef {
  for (const v of def.values)
    if (!hasBoth(v.label)) throw new Error(`${def.key}.${v.code}: label needs both languages`);
  return def;
}

/** The system registry: modules register their definitions at load, the sync script writes them to `meta`. */
export interface SystemRegistry {
  entities: Map<string, EntityDef>;
  screens: Map<string, ScreenDef>;
  valueLists: Map<string, ValueListDef>;
}
export const registry: SystemRegistry = { entities: new Map(), screens: new Map(), valueLists: new Map() };

export function register(items: {
  entities?: EntityDef[];
  screens?: ScreenDef[];
  valueLists?: ValueListDef[];
}): void {
  for (const e of items.entities ?? []) registry.entities.set(e.key, e);
  for (const s of items.screens ?? []) registry.screens.set(s.key, s);
  for (const v of items.valueLists ?? []) registry.valueLists.set(v.key, v);
}
