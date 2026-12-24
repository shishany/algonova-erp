import { type ContractField, type DataContract, type Template, templateSchema, usedFields } from './model';

// The publish-time checks of report-designer.md §4.3 step 3 that apply to a template of the delivered library: every
// required-by-law field is placed, no field is used that the contract lacks, both languages exist, and no raw colour,
// script or outside address is in the model. A failing check names the field or the block.

export interface CheckIssue {
  code: 'invalid_model' | 'unknown_field' | 'missing_required' | 'contract_version' | 'forbidden_content';
  message: string;
}

function contractPaths(fields: ContractField[], prefix = ''): Map<string, ContractField> {
  const out = new Map<string, ContractField>();
  for (const f of fields) {
    out.set(`${prefix}${f.key}`, f);
    if (f.item) for (const [k, v] of contractPaths(f.item, `${prefix}${f.key}.`)) out.set(k, v);
  }
  return out;
}

export function checkTemplate(template: unknown, contract: DataContract): CheckIssue[] {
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
  for (const path of used)
    if (!known.has(path))
      issues.push({ code: 'unknown_field', message: `The contract has no field "${path}"` });
  for (const [path, f] of known)
    if (f.requiredByLaw && !used.includes(path))
      issues.push({ code: 'missing_required', message: `Required by law and not placed: "${path}"` });
  const raw = JSON.stringify(t);
  if (/#[0-9a-fA-F]{3,8}\b|rgba?\(|https?:|javascript:|<script|<iframe|url\(/i.test(raw))
    issues.push({
      code: 'forbidden_content',
      message: 'A colour value, outside address or script is in the model',
    });
  return issues;
}
