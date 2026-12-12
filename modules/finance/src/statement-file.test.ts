import { describe, expect, it } from 'vitest';
import { csvStatementLines, type FormatMapping } from './statement-file';

const base: FormatMapping = {
  delimiter: ',',
  date_column: 'Date',
  date_format: 'dmy',
  amount_column: null,
  debit_column: 'Debit',
  credit_column: 'Credit',
  text_column: 'Details',
  reference_column: 'Ref',
};

describe('bank statement CSV', () => {
  it('reads quoted text, thousands separators and debit and credit columns as signed amounts', () => {
    const file =
      '\uFEFFDate,Details,Ref,Debit,Credit\r\n05/03/2028,"Payment, INV-000001",TR1,,"1,150.00"\r\n06/03/2028,Charge,,12.50,\r\n';
    expect(csvStatementLines(file, base)).toEqual([
      { date: '2028-03-05', amount: '1150.00', description: 'Payment, INV-000001', reference: 'TR1' },
      { date: '2028-03-06', amount: '-12.50', description: 'Charge', reference: undefined },
    ]);
  });

  it('refuses an impossible date, a missing column and a text amount, naming the row', () => {
    const file = (row: string) => `Date,Details,Ref,Debit,Credit\n${row}\n`;
    expect(() => csvStatementLines(file('31/02/2028,x,,,5'), base)).toThrow('Row 2');
    expect(() => csvStatementLines(file('01/02/2028,x,,,five'), base)).toThrow('Row 2');
    expect(() => csvStatementLines('Date,Details\n', base)).toThrow('Ref');
  });
});
