import { compile } from './compile';
import {
  type Block,
  type ContractField,
  type DataContract,
  type Template,
  templateSchema,
  usedFields,
} from './model';

// The publish-time checks of report-designer.md §4.3 step 3 that apply to a template of the delivered library: every
// required-by-law field is placed, no field is used that the contract lacks, both languages exist, and no raw colour,
// script or outside address is in the model. A failing check names the field or the block.

export interface CheckIssue {
  code:
    | 'invalid_model'
    | 'unknown_field'
    | 'missing_required'
    | 'contract_version'
    | 'forbidden_content'
    | 'test_render';
  message: string;
  /** The block that fails, as a path into the model (`blocks[2].children[0]`); a failing check names the block (§4.3 step 3). */
  block?: string;
  /** The contract field the issue is about, so a screen can name it in the reader's language. */
  field?: string;
}

/** Every field a block tree uses, with the path of the block that uses it. */
export function fieldUses(blocks: Block[], prefix = 'blocks'): Array<{ field: string; block: string }> {
  const out: Array<{ field: string; block: string }> = [];
  blocks.forEach((b, i) => {
    const at = `${prefix}[${i}]`;
    if (b.type === 'field') out.push({ field: b.field, block: at });
    else if (b.type === 'table') {
      out.push({ field: b.source, block: at });
      for (const c of b.columns) out.push({ field: `${b.source}.${c.field}`, block: at });
      for (const f of b.footerRows ?? []) out.push({ field: f.field, block: at });
    } else if (b.type === 'group') out.push(...fieldUses(b.children, `${at}.children`));
    else if (b.type === 'condition') {
      out.push({ field: b.when.field, block: at });
      out.push(...fieldUses(b.children, `${at}.children`));
    }
  });
  return out;
}

export interface CheckOptions {
  /** Sample data for the test render in each language (§4.3 step 3). */
  sample?: unknown;
  /** The document type is legal: the copy marking is added by the engine, so nothing to place. Reserved. */
  legal?: boolean;
}

function contractPaths(fields: ContractField[], prefix = ''): Map<string, ContractField> {
  const out = new Map<string, ContractField>();
  for (const f of fields) {
    out.set(`${prefix}${f.key}`, f);
    if (f.item) for (const [k, v] of contractPaths(f.item, `${prefix}${f.key}.`)) out.set(k, v);
  }
  return out;
}

export function checkTemplate(
  template: unknown,
  contract: DataContract,
  options: CheckOptions = {},
): CheckIssue[] {
  const parsed = templateSchema.safeParse(template);
  if (!parsed.success)
    return parsed.error.issues.map((i) => ({
      code: 'invalid_model',
      message: `${i.path.join('.')}: ${i.message}`,
    }));
  const t: Template = parsed.data;
  const issues: CheckIssue[] = [];
  if (t.documentType !== contract.documentType || t.contractVersion > contract.version)
    issues.push({
      code: 'contract_version',
      message: `Template ${t.key} v${t.version} was built for ${t.documentType} contract v${t.contractVersion}; the contract is ${contract.documentType} v${contract.version}`,
    });
  const known = contractPaths(contract.fields);
  const used = usedFields(t.blocks);
  for (const u of fieldUses(t.blocks))
    if (!known.has(u.field))
      issues.push({
        code: 'unknown_field',
        message: `The contract has no field "${u.field}" (${u.block})`,
        block: u.block,
        field: u.field,
      });
  for (const [path, f] of known)
    if (f.requiredByLaw && !used.includes(path))
      issues.push({
        code: 'missing_required',
        message: `Required by law and not placed: "${path}"`,
        field: path,
      });
  const raw = JSON.stringify(t);
  if (/#[0-9a-fA-F]{3,8}\b|rgba?\(|https?:|javascript:|<script|<iframe|url\(/i.test(raw))
    issues.push({
      code: 'forbidden_content',
      message: 'A colour value, outside address or script is in the model',
    });
  if (issues.length === 0 && options.sample !== undefined) {
    // A test render must succeed in each language (§4.3 step 3).
    for (const language of ['en', 'ar', 'both'] as const)
      try {
        compile(t, options.sample, { language, digits: 'western' });
      } catch (e) {
        issues.push({
          code: 'test_render',
          message: `The ${language} test render failed: ${(e as Error).message}`,
        });
      }
  }
  return issues;
}
