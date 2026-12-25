import { type Money, amountInWords } from '@algonova/reporting';

// Fixed sample data for the golden pages (report-designer.md §4.12). Everything here is invented; no real party.

const sar = (amount: string): Money => ({ amount, currency: 'SAR', decimals: 2 });
const words = (amount: string) =>
  amountInWords(amount, 'SAR', {
    decimals: 2,
    unit: {
      en: ['Saudi riyal', 'Saudi riyals'],
      ar: {
        singular: 'ريال سعودي',
        dual: 'ريالان سعوديان',
        plural: 'ريالات سعودية',
        accusative: 'ريالاً سعودياً',
        feminine: false,
      },
    },
    sub: {
      en: ['halala', 'halalas'],
      ar: { singular: 'هللة', dual: 'هللتان', plural: 'هللات', accusative: 'هللة', feminine: true },
    },
  });

const seller = {
  name: { en: 'Algonova Saudi Arabia Co.', ar: 'شركة ألجونوفا العربية السعودية' },
  vat: '300000000000003',
  cr: '1010000000',
  address: '8228 Olaya Street, Al Olaya, Riyadh, 12611, SA',
};
const buyer = {
  name: { en: 'Najd Trading Est.', ar: 'مؤسسة نجد للتجارة' },
  vat: '310000000000003',
  cr: '1010111111',
  address: '1234 King Fahd Road, Al Malaz, Riyadh, 12831, SA',
};

const lines = [
  {
    no: '1',
    description: 'Compliance assessment, phase 1 — تقييم الامتثال، المرحلة الأولى',
    quantity: '1.0000',
    unitPrice: sar('10000.0000'),
    discount: sar('0.0000'),
    net: sar('10000.0000'),
    taxRate: '15.0000',
    tax: sar('1500.0000'),
    total: sar('11500.0000'),
  },
  {
    no: '2',
    description: 'Managed IT support, monthly — الدعم التقني المُدار، شهري',
    quantity: '3.0000',
    unitPrice: sar('1250.5000'),
    discount: sar('0.0000'),
    net: sar('3751.5000'),
    taxRate: '15.0000',
    tax: sar('562.7250'),
    total: sar('4314.2250'),
  },
  {
    no: '3',
    description: 'Training materials (exempt) — مواد تدريبية (معفاة)',
    quantity: '2.0000',
    unitPrice: sar('100.0000'),
    discount: sar('0.0000'),
    net: sar('200.0000'),
    taxRate: '0.0000',
    tax: sar('0.0000'),
    total: sar('200.0000'),
  },
];

export const sampleInvoice = {
  header: {
    number: 'INV-2027-0001',
    issueDate: '2027-03-05',
    supplyDate: '2027-03-05',
    dueDate: '2027-04-04',
    currency: 'SAR',
    memo: 'Payment by bank transfer within 30 days. — الدفع بالتحويل البنكي خلال ٣٠ يوما.',
    originalNumber: null,
  },
  seller,
  buyer,
  lines,
  byRate: [
    { rate: '15.0000', net: sar('13751.5000'), tax: sar('2062.7250') },
    { rate: '0.0000', net: sar('200.0000'), tax: sar('0.0000') },
  ],
  totals: {
    net: sar('13951.5000'),
    tax: sar('2062.7250'),
    total: sar('16014.2250'),
    totalWords: words('16014.23'),
  },
};

export const sampleCreditNote = {
  ...sampleInvoice,
  header: { ...sampleInvoice.header, number: 'CN-2027-0001', memo: null, originalNumber: 'INV-2027-0001' },
  lines: [lines[1]!],
  byRate: [{ rate: '15.0000', net: sar('3751.5000'), tax: sar('562.7250') }],
  totals: {
    net: sar('3751.5000'),
    tax: sar('562.7250'),
    total: sar('4314.2250'),
    totalWords: words('4314.23'),
  },
};

export const sampleReceipt = {
  header: {
    number: 'RCT-2027-0001',
    receiptDate: '2027-03-20',
    method: { en: 'Bank transfer', ar: 'تحويل بنكي' },
    reference: 'TRX-98127',
  },
  seller: { name: seller.name, vat: seller.vat },
  buyer: { name: buyer.name },
  amount: sar('10000.0000'),
  amountWords: words('10000.00'),
  allocations: [{ invoice: 'INV-2027-0001', date: '2027-03-20', amount: sar('10000.0000') }],
};

export const samplePaymentVoucher = {
  header: {
    number: 'PAY-2027-0001',
    paymentDate: '2027-03-22',
    method: { en: 'Bank transfer', ar: 'تحويل بنكي' },
    reference: 'TRX-55201',
  },
  seller: { name: seller.name, vat: seller.vat },
  buyer: { name: buyer.name, vat: buyer.vat },
  amount: sar('7500.0000'),
  amountWords: words('7500.00'),
  allocations: [{ bill: 'SUP-INV-4471', date: '2027-03-22', amount: sar('7500.0000') }],
};

export const sampleStatement = {
  header: {
    from: '2027-03-01',
    to: '2027-03-31',
    currency: 'SAR',
    opening: sar('2500.0000'),
    closing: sar('4200.0000'),
  },
  seller: { name: seller.name, vat: seller.vat, cr: seller.cr, address: seller.address },
  buyer: { name: buyer.name, vat: buyer.vat, cr: buyer.cr, address: buyer.address },
  rows: [
    {
      date: '2027-03-05',
      type: { en: 'Invoice', ar: 'فاتورة' },
      reference: 'INV-2027-0001',
      debit: sar('16014.2250'),
      credit: null,
      balance: sar('18514.2250'),
    },
    {
      date: '2027-03-12',
      type: { en: 'Credit note', ar: 'إشعار دائن' },
      reference: 'CN-2027-0001',
      debit: null,
      credit: sar('4314.2250'),
      balance: sar('14200.0000'),
    },
    {
      date: '2027-03-20',
      type: { en: 'Receipt', ar: 'سند قبض' },
      reference: 'RCT-2027-0001',
      debit: null,
      credit: sar('10000.0000'),
      balance: sar('4200.0000'),
    },
  ],
};
