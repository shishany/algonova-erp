import { defineEntity, defineScreen, defineValueList, register } from '@algonova/metadata';

// Finance as the screen engine sees it: the invoice and the journal entry, one definition each for the list and the object
// page, in both languages. Fields use the database column names. Posting and issuing are commands, not screen buttons yet.
const b = (en: string, ar: string) => ({ en, ar });

export const INVOICE_ENTITY = 'ar.invoice';
export const ENTRY_ENTITY = 'ledger.entry';

export const invoiceEntity = defineEntity({
  key: INVOICE_ENTITY,
  module: 'ar',
  table: 'ar.invoice',
  label: b('Invoice', 'الفاتورة'),
  plural: b('Invoices', 'الفواتير'),
  statusField: 'status',
  searchFields: ['number', 'memo'],
  commands: [],
  fields: {
    number: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    customer_id: { type: 'link', to: 'masterdata.party', label: b('Customer', 'العميل'), readOnly: true },
    kind: { type: 'choice', label: b('Kind', 'النوع'), valueList: 'ar.invoice.kind', readOnly: true },
    issue_date: { type: 'date', label: b('Issue date', 'تاريخ الإصدار'), readOnly: true },
    supply_date: { type: 'date', label: b('Supply date', 'تاريخ التوريد'), readOnly: true },
    due_date: { type: 'date', label: b('Due date', 'تاريخ الاستحقاق'), readOnly: true },
    currency: { type: 'currency', label: b('Currency', 'العملة'), readOnly: true },
    net: { type: 'money', currencyField: 'currency', label: b('Net', 'الصافي'), readOnly: true },
    tax: {
      type: 'money',
      currencyField: 'currency',
      label: b('VAT', 'ضريبة القيمة المضافة'),
      readOnly: true,
    },
    total: { type: 'money', currencyField: 'currency', label: b('Total', 'الإجمالي'), readOnly: true },
    status: { type: 'choice', label: b('Status', 'الحالة'), valueList: 'ar.invoice.status', readOnly: true },
    memo: { type: 'text', label: b('Note', 'ملاحظة'), readOnly: true },
  },
});

export const entryEntity = defineEntity({
  key: ENTRY_ENTITY,
  module: 'ledger',
  table: 'ledger.entry',
  label: b('Journal entry', 'قيد يومية'),
  plural: b('Journal entries', 'قيود اليومية'),
  statusField: 'status',
  searchFields: ['number', 'memo'],
  commands: [],
  fields: {
    number: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    entry_date: { type: 'date', label: b('Date', 'التاريخ'), readOnly: true },
    module_group: {
      type: 'choice',
      label: b('Area', 'المجال'),
      valueList: 'ledger.entry.group',
      readOnly: true,
    },
    source_type: { type: 'text', label: b('Source', 'المصدر'), readOnly: true },
    memo: { type: 'text', label: b('Description', 'الوصف'), readOnly: true },
    status: {
      type: 'choice',
      label: b('Status', 'الحالة'),
      valueList: 'ledger.entry.status',
      readOnly: true,
    },
  },
});

const lists = [
  defineValueList({
    key: 'ar.invoice.kind',
    values: [
      { code: 'invoice', label: b('Invoice', 'فاتورة'), order: 1 },
      { code: 'credit_note', label: b('Credit note', 'إشعار دائن'), order: 2 },
      { code: 'debit_note', label: b('Debit note', 'إشعار مدين'), order: 3 },
    ],
  }),
  defineValueList({
    key: 'ar.invoice.status',
    values: [
      { code: 'issued', label: b('Issued', 'صادرة'), order: 1 },
      { code: 'partly_paid', label: b('Partly paid', 'مدفوعة جزئيا'), order: 2 },
      { code: 'paid', label: b('Paid', 'مدفوعة'), order: 3 },
      { code: 'written_off', label: b('Written off', 'مشطوبة'), order: 4 },
      { code: 'cancelled', label: b('Cancelled', 'ملغاة'), order: 5 },
    ],
  }),
  defineValueList({
    key: 'ledger.entry.status',
    values: [
      { code: 'posted', label: b('Posted', 'مرحّل'), order: 1 },
      { code: 'reversed', label: b('Reversed', 'معكوس'), order: 2 },
    ],
  }),
  defineValueList({
    key: 'ledger.entry.group',
    values: [
      { code: 'ledger', label: b('Ledger', 'الأستاذ'), order: 1 },
      { code: 'ar', label: b('Receivables', 'الذمم المدينة'), order: 2 },
      { code: 'ap', label: b('Payables', 'الذمم الدائنة'), order: 3 },
      { code: 'assets', label: b('Assets', 'الأصول'), order: 4 },
      { code: 'banks', label: b('Banks', 'البنوك'), order: 5 },
    ],
  }),
];

const screens = [
  defineScreen({
    key: 'ar.invoice.list',
    entity: INVOICE_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'number' },
      { field: 'customer_id' },
      { field: 'issue_date' },
      { field: 'due_date' },
      { field: 'total' },
      { field: 'status', chip: true },
    ],
    filters: ['status', 'kind'],
    sort: [{ field: 'issue_date', dir: 'desc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'ar.invoice.object',
    entity: INVOICE_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'document',
        label: b('Document', 'المستند'),
        fields: ['number', 'kind', 'customer_id', 'issue_date', 'supply_date', 'due_date', 'memo'],
      },
      {
        key: 'amounts',
        label: b('Amounts', 'المبالغ'),
        fields: ['currency', 'net', 'tax', 'total', 'status'],
      },
    ],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'ledger.entry.list',
    entity: ENTRY_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'number' },
      { field: 'entry_date' },
      { field: 'module_group' },
      { field: 'memo' },
      { field: 'status', chip: true },
    ],
    filters: ['status', 'module_group'],
    sort: [{ field: 'entry_date', dir: 'desc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'ledger.entry.object',
    entity: ENTRY_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'entry',
        label: b('Entry', 'القيد'),
        fields: ['number', 'entry_date', 'module_group', 'memo', 'status'],
      },
      { key: 'origin', label: b('Origin', 'الأصل'), fields: ['source_type'] },
    ],
    clickBudget: 2,
  }),
];

register({ entities: [invoiceEntity, entryEntity], screens, valueLists: lists });
