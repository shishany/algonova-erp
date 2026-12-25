import type { Block, Column, Template } from '@algonova/reporting';

// The delivered finance templates (report-designer.md §4.11 step 3): customer invoice, credit note, receipt and
// statement of account. Built in the same block model companies will use; styles are token names only. A delivered
// version never changes: a change is a new version, and a posted document reprints with the version it used.

const t = (en: string, ar: string) => ({ en, ar });
const col = (
  field: string,
  en: string,
  ar: string,
  format: Column['format'],
  align?: Column['align'],
  width?: number,
): Column => ({ field, label: t(en, ar), format, ...(align ? { align } : {}), ...(width ? { width } : {}) });

const partyBox = (
  prefix: 'seller' | 'buyer',
  heading: { en: string; ar: string },
  withIds = true,
): Block => ({
  type: 'group',
  layout: 'box',
  fill: 'soft',
  children: [
    { type: 'text', text: heading, style: 'heading' },
    { type: 'field', field: `${prefix}.name`, format: 'bilingual', style: 'strong' },
    { type: 'field', field: `${prefix}.address`, format: 'text', style: 'muted' },
    ...(withIds
      ? ([
          { type: 'field', field: `${prefix}.vat`, format: 'text', label: t('VAT number', 'الرقم الضريبي') },
          {
            type: 'condition',
            when: { field: `${prefix}.cr`, op: 'exists' },
            children: [
              {
                type: 'field',
                field: `${prefix}.cr`,
                format: 'text',
                label: t('Commercial reg.', 'السجل التجاري'),
              },
            ],
          },
        ] as Block[])
      : []),
  ],
});

const masthead = (title: { en: string; ar: string }, facts: Block[]): Block => ({
  type: 'group',
  layout: 'columns',
  columns: 2,
  children: [
    { type: 'image', asset: 'logo', widthMm: 46 },
    {
      type: 'group',
      layout: 'stack',
      children: [{ type: 'text', text: title, style: 'title', align: 'end' }, ...facts],
    },
  ],
});

function taxDocumentTemplate(o: {
  key: string;
  documentType: string;
  title: { en: string; ar: string };
  extraFacts?: Block[];
}): Template {
  return {
    key: o.key,
    version: 1,
    documentType: o.documentType,
    kind: 'document',
    contractVersion: 1,
    title: o.title,
    page: { size: 'A4', orientation: 'portrait', marginMm: 14 },
    footer: t('Algonova ERP', 'نظام ألجونوفا'),
    blocks: [
      masthead(o.title, [
        { type: 'field', field: 'header.number', format: 'text', label: t('Number', 'الرقم'), align: 'end' },
        {
          type: 'field',
          field: 'header.issueDate',
          format: 'date',
          label: t('Issue date', 'تاريخ الإصدار'),
          align: 'end',
        },
        {
          type: 'field',
          field: 'header.supplyDate',
          format: 'date',
          label: t('Supply date', 'تاريخ التوريد'),
          align: 'end',
        },
        {
          type: 'field',
          field: 'header.dueDate',
          format: 'date',
          label: t('Due date', 'تاريخ الاستحقاق'),
          align: 'end',
        },
        ...(o.extraFacts ?? []),
      ]),
      {
        type: 'group',
        layout: 'columns',
        columns: 2,
        children: [partyBox('seller', t('Seller', 'البائع')), partyBox('buyer', t('Buyer', 'المشتري'))],
      },
      {
        type: 'table',
        source: 'lines',
        columns: [
          col('no', '#', 'م', 'text', 'start', 0.5),
          col('description', 'Description', 'الوصف', 'text', 'start', 3),
          col('quantity', 'Qty', 'الكمية', 'quantity', 'end', 0.9),
          col('unitPrice', 'Unit price', 'سعر الوحدة', 'amount', 'end', 1.3),
          col('net', 'Taxable', 'الخاضع للضريبة', 'amount', 'end', 1.4),
          col('taxRate', 'VAT %', 'نسبة الضريبة', 'percent', 'end', 0.9),
          col('tax', 'VAT', 'الضريبة', 'amount', 'end', 1.2),
          col('total', 'Total', 'الإجمالي', 'amount', 'end', 1.4),
        ],
        footerRows: [
          { label: t('Total before VAT', 'الإجمالي قبل الضريبة'), field: 'totals.net', format: 'money' },
          { label: t('Total VAT', 'إجمالي الضريبة'), field: 'totals.tax', format: 'money' },
          { label: t('Total', 'الإجمالي'), field: 'totals.total', format: 'money' },
        ],
      },
      { type: 'text', text: t('VAT by rate', 'الضريبة حسب النسبة'), style: 'heading' },
      {
        type: 'table',
        source: 'byRate',
        columns: [
          col('rate', 'Rate', 'النسبة', 'percent', 'start', 1),
          col('net', 'Taxable amount', 'المبلغ الخاضع للضريبة', 'money', 'end', 2),
          col('tax', 'VAT', 'الضريبة', 'money', 'end', 2),
        ],
      },
      {
        type: 'condition',
        when: { field: 'totals.totalWords', op: 'exists' },
        children: [
          {
            type: 'group',
            layout: 'box',
            children: [
              { type: 'text', text: t('Amount in words', 'المبلغ كتابة'), style: 'heading' },
              { type: 'field', field: 'totals.totalWords', format: 'bilingual' },
            ],
          },
        ],
      },
      {
        type: 'condition',
        when: { field: 'header.memo', op: 'exists' },
        children: [
          { type: 'text', text: t('Notes', 'ملاحظات'), style: 'heading' },
          { type: 'field', field: 'header.memo', format: 'text', style: 'muted' },
        ],
      },
    ],
  };
}

export const invoiceTemplate: Template = taxDocumentTemplate({
  key: 'finance.invoice',
  documentType: 'invoice',
  title: t('Tax invoice', 'فاتورة ضريبية'),
});

export const creditNoteTemplate: Template = taxDocumentTemplate({
  key: 'finance.credit_note',
  documentType: 'credit_note',
  title: t('Credit note', 'إشعار دائن'),
  extraFacts: [
    {
      type: 'field',
      field: 'header.originalNumber',
      format: 'text',
      label: t('Original invoice', 'الفاتورة الأصلية'),
      align: 'end',
    },
  ],
});

export const receiptTemplate: Template = {
  key: 'finance.receipt',
  version: 1,
  documentType: 'receipt',
  kind: 'document',
  contractVersion: 1,
  title: t('Receipt', 'سند قبض'),
  page: { size: 'A4', orientation: 'portrait', marginMm: 14 },
  footer: t('Algonova ERP', 'نظام ألجونوفا'),
  blocks: [
    masthead(t('Receipt', 'سند قبض'), [
      { type: 'field', field: 'header.number', format: 'text', label: t('Number', 'الرقم'), align: 'end' },
      {
        type: 'field',
        field: 'header.receiptDate',
        format: 'date',
        label: t('Date', 'التاريخ'),
        align: 'end',
      },
    ]),
    {
      type: 'group',
      layout: 'columns',
      columns: 2,
      children: [
        {
          type: 'group',
          layout: 'box',
          fill: 'soft',
          children: [
            { type: 'text', text: t('Received from', 'استلمنا من'), style: 'heading' },
            { type: 'field', field: 'buyer.name', format: 'bilingual', style: 'strong' },
          ],
        },
        {
          type: 'group',
          layout: 'box',
          fill: 'soft',
          children: [
            { type: 'text', text: t('Received by', 'المستلم'), style: 'heading' },
            { type: 'field', field: 'seller.name', format: 'bilingual', style: 'strong' },
            { type: 'field', field: 'seller.vat', format: 'text', label: t('VAT number', 'الرقم الضريبي') },
          ],
        },
      ],
    },
    {
      type: 'group',
      layout: 'box',
      children: [
        {
          type: 'field',
          field: 'amount',
          format: 'money',
          style: 'title',
          label: t('Amount received', 'المبلغ المستلم'),
        },
        {
          type: 'field',
          field: 'header.method',
          format: 'bilingual',
          label: t('Payment method', 'طريقة الدفع'),
        },
        {
          type: 'condition',
          when: { field: 'header.reference', op: 'exists' },
          children: [
            { type: 'field', field: 'header.reference', format: 'text', label: t('Reference', 'المرجع') },
          ],
        },
        {
          type: 'condition',
          when: { field: 'amountWords', op: 'exists' },
          children: [
            { type: 'field', field: 'amountWords', format: 'bilingual', label: t('In words', 'كتابة') },
          ],
        },
      ],
    },
    { type: 'text', text: t('Applied to invoices', 'المسدد من الفواتير'), style: 'heading' },
    {
      type: 'table',
      source: 'allocations',
      columns: [
        col('invoice', 'Invoice', 'الفاتورة', 'text', 'start', 2),
        col('date', 'Date', 'التاريخ', 'date', 'start', 1.5),
        col('amount', 'Amount applied', 'المبلغ المسدد', 'money', 'end', 2),
      ],
    },
  ],
};

export const paymentVoucherTemplate: Template = {
  key: 'finance.payment_voucher',
  version: 1,
  documentType: 'payment_voucher',
  kind: 'document',
  contractVersion: 1,
  title: t('Payment voucher', 'سند صرف'),
  page: { size: 'A4', orientation: 'portrait', marginMm: 14 },
  footer: t('Algonova ERP', 'نظام ألجونوفا'),
  blocks: [
    masthead(t('Payment voucher', 'سند صرف'), [
      { type: 'field', field: 'header.number', format: 'text', label: t('Number', 'الرقم'), align: 'end' },
      {
        type: 'field',
        field: 'header.paymentDate',
        format: 'date',
        label: t('Date', 'التاريخ'),
        align: 'end',
      },
    ]),
    {
      type: 'group',
      layout: 'columns',
      columns: 2,
      children: [
        {
          type: 'group',
          layout: 'box',
          fill: 'soft',
          children: [
            { type: 'text', text: t('Paid to', 'المدفوع له'), style: 'heading' },
            { type: 'field', field: 'buyer.name', format: 'bilingual', style: 'strong' },
          ],
        },
        {
          type: 'group',
          layout: 'box',
          fill: 'soft',
          children: [
            { type: 'text', text: t('Paid by', 'الدافع'), style: 'heading' },
            { type: 'field', field: 'seller.name', format: 'bilingual', style: 'strong' },
            { type: 'field', field: 'seller.vat', format: 'text', label: t('VAT number', 'الرقم الضريبي') },
          ],
        },
      ],
    },
    {
      type: 'group',
      layout: 'box',
      children: [
        {
          type: 'field',
          field: 'amount',
          format: 'money',
          style: 'title',
          label: t('Amount paid', 'المبلغ المدفوع'),
        },
        {
          type: 'field',
          field: 'header.method',
          format: 'bilingual',
          label: t('Payment method', 'طريقة الدفع'),
        },
        {
          type: 'condition',
          when: { field: 'header.reference', op: 'exists' },
          children: [
            { type: 'field', field: 'header.reference', format: 'text', label: t('Reference', 'المرجع') },
          ],
        },
        {
          type: 'condition',
          when: { field: 'amountWords', op: 'exists' },
          children: [
            { type: 'field', field: 'amountWords', format: 'bilingual', label: t('In words', 'كتابة') },
          ],
        },
      ],
    },
    { type: 'text', text: t('Applied to bills', 'المسدد من الفواتير'), style: 'heading' },
    {
      type: 'table',
      source: 'allocations',
      columns: [
        col('bill', 'Bill', 'الفاتورة', 'text', 'start', 2),
        col('date', 'Date', 'التاريخ', 'date', 'start', 1.5),
        col('amount', 'Amount applied', 'المبلغ المسدد', 'money', 'end', 2),
      ],
    },
  ],
};

export const statementTemplate: Template = {
  key: 'finance.statement',
  version: 1,
  documentType: 'statement',
  kind: 'statement',
  contractVersion: 1,
  title: t('Statement of account', 'كشف حساب'),
  page: { size: 'A4', orientation: 'portrait', marginMm: 14 },
  footer: t('Algonova ERP', 'نظام ألجونوفا'),
  blocks: [
    masthead(t('Statement of account', 'كشف حساب'), [
      { type: 'field', field: 'header.from', format: 'date', label: t('From', 'من'), align: 'end' },
      { type: 'field', field: 'header.to', format: 'date', label: t('To', 'إلى'), align: 'end' },
      {
        type: 'field',
        field: 'header.currency',
        format: 'text',
        label: t('Currency', 'العملة'),
        align: 'end',
      },
    ]),
    {
      type: 'group',
      layout: 'columns',
      columns: 2,
      children: [
        partyBox('seller', t('From', 'من'), false),
        partyBox('buyer', t('Customer', 'العميل'), false),
      ],
    },
    {
      type: 'group',
      layout: 'box',
      children: [
        {
          type: 'field',
          field: 'header.opening',
          format: 'money',
          label: t('Opening balance', 'الرصيد الافتتاحي'),
          style: 'strong',
        },
      ],
    },
    {
      type: 'table',
      source: 'rows',
      columns: [
        col('date', 'Date', 'التاريخ', 'date', 'start', 1.3),
        col('type', 'Type', 'النوع', 'bilingual', 'start', 1.4),
        col('reference', 'Reference', 'المرجع', 'text', 'start', 1.6),
        col('debit', 'Debit', 'مدين', 'amount', 'end', 1.3),
        col('credit', 'Credit', 'دائن', 'amount', 'end', 1.3),
        col('balance', 'Balance', 'الرصيد', 'amount', 'end', 1.4),
      ],
      footerRows: [
        { label: t('Closing balance', 'الرصيد الختامي'), field: 'header.closing', format: 'money' },
      ],
    },
  ],
};
