// Reads a bank's CSV statement with its format mapping (cash-and-banks.md §3.3). Pure: no database. Amounts stay
// decimal strings; thousands separators are removed, never parsed through floating point.

export interface FormatMapping {
  delimiter: string;
  date_column: string;
  date_format: 'ymd' | 'dmy' | 'mdy';
  amount_column: string | null;
  debit_column: string | null;
  credit_column: string | null;
  text_column: string;
  reference_column: string | null;
}

export interface StatementFileLine {
  date: string;
  amount: string;
  description: string;
  reference?: string;
}

function records(content: string, delimiter: string): string[][] {
  const out: string[][] = [];
  let row: string[] = [];
  let cell = '';
  let quoted = false;
  const text = content.replace(/^\uFEFF/, '');
  for (let k = 0; k < text.length; k++) {
    const ch = text[k]!;
    if (quoted) {
      if (ch === '"' && text[k + 1] === '"') {
        cell += '"';
        k++;
      } else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === delimiter) {
      row.push(cell);
      cell = '';
    } else if (ch === '\n' || ch === '\r') {
      if (ch === '\r' && text[k + 1] === '\n') k++;
      row.push(cell);
      out.push(row);
      row = [];
      cell = '';
    } else cell += ch;
  }
  if (cell !== '' || row.length) out.push([...row, cell]);
  return out.filter((r) => r.some((c) => c.trim() !== ''));
}

function isoDate(value: string, format: FormatMapping['date_format'], row: number): string {
  const parts = value.trim().split(/[-/.]/);
  const at = { ymd: [0, 1, 2], dmy: [2, 1, 0], mdy: [2, 0, 1] }[format];
  const [y, m, d] = at.map((i) => parts[i] ?? '');
  const iso = `${y}-${m!.padStart(2, '0')}-${d!.padStart(2, '0')}`;
  const parsed = new Date(`${iso}T00:00:00Z`);
  if (
    parts.length !== 3 ||
    y!.length !== 4 ||
    Number.isNaN(parsed.getTime()) ||
    !parsed.toISOString().startsWith(iso)
  )
    throw new Error(`Row ${row}: "${value}" is not a date`);
  return iso;
}

function decimal(value: string, row: number): string {
  const v = value.trim().replaceAll(',', '');
  if (v === '') return '';
  if (!/^-?\d+(\.\d{1,4})?$/.test(v)) throw new Error(`Row ${row}: "${value}" is not an amount`);
  return v;
}

export function csvStatementLines(content: string, m: FormatMapping): StatementFileLine[] {
  const [header, ...body] = records(content, m.delimiter);
  if (!header) return [];
  const column = (name: string) => {
    const at = header.findIndex((h) => h.trim().toLowerCase() === name.trim().toLowerCase());
    if (at < 0) throw new Error(`The file has no column "${name}"`);
    return at;
  };
  const date = column(m.date_column);
  const text = column(m.text_column);
  const reference = m.reference_column ? column(m.reference_column) : null;
  const amount = m.amount_column ? column(m.amount_column) : null;
  const debit = amount === null ? column(m.debit_column!) : null;
  const credit = amount === null ? column(m.credit_column!) : null;
  return body.map((r, k) => {
    const row = k + 2;
    let value: string;
    if (amount !== null) value = decimal(r[amount] ?? '', row);
    else {
      // The bank's debit is money out of the account, its credit money in.
      const out = decimal(r[debit!] ?? '', row).replace(/^-/, '');
      const into = decimal(r[credit!] ?? '', row);
      value = Number(into) ? into : Number(out) ? `-${out}` : '';
    }
    if (!value || Number(value) === 0) throw new Error(`Row ${row}: no amount`);
    return {
      date: isoDate(r[date] ?? '', m.date_format, row),
      amount: value,
      description: (r[text] ?? '').trim(),
      reference: reference === null ? undefined : (r[reference] ?? '').trim() || undefined,
    };
  });
}
