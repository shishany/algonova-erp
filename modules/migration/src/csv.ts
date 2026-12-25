// Reading and writing CSV for the import engine (data-import.md §4.2, §4.3, §6 rule 7). No outside parser: the format is
// small, the rules are ours, and a file is data, never code.

const ARABIC_INDIC = '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';
const EXTENDED_ARABIC_INDIC = '\u06F0\u06F1\u06F2\u06F3\u06F4\u06F5\u06F6\u06F7\u06F8\u06F9';

/** Arabic-Indic and extended digits become Western digits; the Arabic decimal and thousands separators are understood. */
export function westernDigits(text: string): string {
  return text.replace(/[\u0660-\u0669\u06F0-\u06F9]/g, (ch) => {
    const a = ARABIC_INDIC.indexOf(ch);
    return String(a >= 0 ? a : EXTENDED_ARABIC_INDIC.indexOf(ch));
  });
}

/** A number cell: digits normalised, Arabic decimal (U+066B) and thousands (U+066C) separators understood, spaces dropped. */
export function normaliseNumberText(text: string): string {
  return westernDigits(text)
    .replace(/\u066B/g, '.')
    .replace(/[\u066C,\s\u00A0]/g, '');
}

/** Leading and trailing spaces, non-breaking spaces and invisible direction marks removed (§4.3 rule 4). */
export function cleanText(text: string): string {
  return text
    .replace(/[\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]/g, '')
    .replace(/\u00A0/g, ' ')
    .trim();
}

export class CsvError extends Error {}

/** RFC 4180 style: quotes, doubled quotes, line breaks inside quotes, an optional byte-order mark, `,` or `;` or tab. */
export function parseCsv(input: string): string[][] {
  let text = input.charCodeAt(0) === 0xfeff ? input.slice(1) : input;
  if (text.includes('\u0000')) throw new CsvError('The file is not text');
  const first = text.split(/\r?\n/, 1)[0] ?? '';
  const delimiter = [',', ';', '\t']
    .map((d) => [d, first.split(d).length] as const)
    .sort((a, b) => b[1] - a[1])[0]![0];
  const out: string[][] = [];
  let row: string[] = [];
  let cell = '';
  let quoted = false;
  text = text.replace(/\r\n?/g, '\n');
  for (let i = 0; i < text.length; i++) {
    const ch = text[i]!;
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') {
        cell += '"';
        i++;
      } else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"' && cell === '') quoted = true;
    else if (ch === delimiter) {
      row.push(cell);
      cell = '';
    } else if (ch === '\n') {
      row.push(cell);
      cell = '';
      out.push(row);
      row = [];
    } else cell += ch;
  }
  if (quoted) throw new CsvError('A quoted cell is not closed');
  if (cell !== '' || row.length > 0) {
    row.push(cell);
    out.push(row);
  }
  return out.filter((r) => r.some((c) => c.trim() !== ''));
}

/** A cell that begins with = + - or @ is prefixed with an apostrophe in every file this service writes (§6 rule 7). */
export function safeCell(value: string): string {
  return /^[=+\-@]/.test(value) ? `'${value}` : value;
}

export function writeCsv(rows: string[][]): string {
  return rows
    .map((r) =>
      r
        .map((c) => {
          const v = safeCell(c);
          return /[",\n\r]/.test(v) ? `"${v.replace(/"/g, '""')}"` : v;
        })
        .join(','),
    )
    .join('\r\n');
}
