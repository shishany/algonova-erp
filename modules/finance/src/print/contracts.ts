import type { ContractField, DataContract } from '@algonova/reporting';

// The data contracts of the finance legal documents (report-designer.md §4.1). The module that owns a document type
// publishes what a template may use. Adding a field is compatible; removing or renaming one is breaking.

const t = (en: string, ar: string) => ({ en, ar });
const f = (
  key: string,
  type: ContractField['type'],
  en: string,
  ar: string,
  requiredByLaw = false,
  item?: ContractField[],
): ContractField => ({
  key,
  type,
  label: t(en, ar),
  ...(requiredByLaw ? { requiredByLaw } : {}),
  ...(item ? { item } : {}),
});

const party = (prefix: 'seller' | 'buyer', required: boolean): ContractField[] => [
  f(
    `${prefix}.name`,
    'bilingual',
    prefix === 'seller' ? 'Seller name' : 'Buyer name',
    prefix === 'seller' ? 'اسم البائع' : 'اسم المشتري',
    required,
  ),
  f(`${prefix}.vat`, 'text', 'VAT number', 'الرقم الضريبي', required),
  f(`${prefix}.cr`, 'text', 'Commercial registration', 'السجل التجاري'),
  f(`${prefix}.address`, 'text', 'Address', 'العنوان'),
];

const lineFields: ContractField[] = [
  f('no', 'text', 'No.', 'م'),
  f('description', 'text', 'Description', 'الوصف', true),
  f('quantity', 'quantity', 'Quantity', 'الكمية', true),
  f('unitPrice', 'money', 'Unit price', 'سعر الوحدة', true),
  f('discount', 'money', 'Discount', 'الخصم'),
  f('net', 'money', 'Taxable amount', 'المبلغ الخاضع للضريبة', true),
  f('taxRate', 'percent', 'VAT rate', 'نسبة الضريبة', true),
  f('tax', 'money', 'VAT', 'الضريبة', true),
  f('total', 'money', 'Total', 'الإجمالي'),
];

const taxDocument = (documentType: string, creditNote: boolean): DataContract => ({
  documentType,
  version: 1,
  fields: [
    f('header.number', 'text', 'Document number', 'رقم المستند', true),
    f('header.issueDate', 'date', 'Issue date', 'تاريخ الإصدار', true),
    f('header.supplyDate', 'date', 'Supply date', 'تاريخ التوريد'),
    f('header.dueDate', 'date', 'Due date', 'تاريخ الاستحقاق'),
    f('header.currency', 'text', 'Currency', 'العملة'),
    f('header.memo', 'text', 'Notes', 'ملاحظات'),
    f('header.originalNumber', 'text', 'Original invoice', 'الفاتورة الأصلية', creditNote),
    ...party('seller', true),
    ...party('buyer', true),
    f('lines', 'list', 'Lines', 'البنود', true, lineFields),
    f('byRate', 'list', 'Totals by VAT rate', 'الإجماليات حسب نسبة الضريبة', true, [
      f('rate', 'percent', 'VAT rate', 'نسبة الضريبة', true),
      f('net', 'money', 'Taxable amount', 'المبلغ الخاضع للضريبة', true),
      f('tax', 'money', 'VAT', 'الضريبة', true),
    ]),
    f('totals.net', 'money', 'Total before VAT', 'الإجمالي قبل الضريبة', true),
    f('totals.tax', 'money', 'Total VAT', 'إجمالي الضريبة', true),
    f('totals.total', 'money', 'Total', 'الإجمالي', true),
    f('totals.totalWords', 'bilingual', 'Amount in words', 'المبلغ كتابة'),
  ],
});

export const invoiceContract = taxDocument('invoice', false);
export const creditNoteContract = taxDocument('credit_note', true);

export const receiptContract: DataContract = {
  documentType: 'receipt',
  version: 1,
  fields: [
    f('header.number', 'text', 'Receipt number', 'رقم السند', true),
    f('header.receiptDate', 'date', 'Receipt date', 'تاريخ السند', true),
    f('header.method', 'bilingual', 'Payment method', 'طريقة الدفع'),
    f('header.reference', 'text', 'Reference', 'المرجع'),
    f('seller.name', 'bilingual', 'Received by', 'المستلم', true),
    f('seller.vat', 'text', 'VAT number', 'الرقم الضريبي'),
    f('buyer.name', 'bilingual', 'Received from', 'استلمنا من', true),
    f('amount', 'money', 'Amount received', 'المبلغ المستلم', true),
    f('amountWords', 'bilingual', 'Amount in words', 'المبلغ كتابة'),
    f('allocations', 'list', 'Applied to invoices', 'المسدد من الفواتير', false, [
      f('invoice', 'text', 'Invoice', 'الفاتورة'),
      f('date', 'date', 'Date', 'التاريخ'),
      f('amount', 'money', 'Amount applied', 'المبلغ المسدد'),
    ]),
  ],
};

export const paymentVoucherContract: DataContract = {
  documentType: 'payment_voucher',
  version: 1,
  fields: [
    f('header.number', 'text', 'Voucher number', 'رقم السند', true),
    f('header.paymentDate', 'date', 'Payment date', 'تاريخ الدفع', true),
    f('header.method', 'bilingual', 'Payment method', 'طريقة الدفع'),
    f('header.reference', 'text', 'Reference', 'المرجع'),
    f('seller.name', 'bilingual', 'Paid by', 'الدافع', true),
    f('seller.vat', 'text', 'VAT number', 'الرقم الضريبي'),
    f('buyer.name', 'bilingual', 'Paid to', 'المدفوع له', true),
    f('buyer.vat', 'text', 'Supplier VAT number', 'الرقم الضريبي للمورد'),
    f('amount', 'money', 'Amount paid', 'المبلغ المدفوع', true),
    f('amountWords', 'bilingual', 'Amount in words', 'المبلغ كتابة'),
    f('allocations', 'list', 'Applied to bills', 'المسدد من الفواتير', false, [
      f('bill', 'text', 'Bill', 'الفاتورة'),
      f('date', 'date', 'Date', 'التاريخ'),
      f('amount', 'money', 'Amount applied', 'المبلغ المسدد'),
    ]),
  ],
};

export const statementContract: DataContract = {
  documentType: 'statement',
  version: 1,
  fields: [
    f('header.from', 'date', 'From', 'من'),
    f('header.to', 'date', 'To', 'إلى'),
    f('header.currency', 'text', 'Currency', 'العملة'),
    f('header.opening', 'money', 'Opening balance', 'الرصيد الافتتاحي'),
    f('header.closing', 'money', 'Closing balance', 'الرصيد الختامي'),
    ...party('seller', false),
    ...party('buyer', false),
    f('rows', 'list', 'Movements', 'الحركات', false, [
      f('date', 'date', 'Date', 'التاريخ'),
      f('type', 'bilingual', 'Type', 'النوع'),
      f('reference', 'text', 'Reference', 'المرجع'),
      f('debit', 'money', 'Debit', 'مدين'),
      f('credit', 'money', 'Credit', 'دائن'),
      f('balance', 'money', 'Balance', 'الرصيد'),
    ]),
  ],
};
