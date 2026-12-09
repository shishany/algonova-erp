import { defineEntity, defineScreen, defineValueList, register } from '@algonova/metadata';

// Deal, agreement, request and job as the screen engine sees them: one definition drives each list and object page, in
// both languages. Fields use the database column names; links to other records are resolved to names by the page.
const b = (en: string, ar: string) => ({ en, ar });

export const DEAL_ENTITY = 'crm.deal';
export const AGREEMENT_ENTITY = 'agreements.agreement';
export const REQUEST_ENTITY = 'work.request';
export const JOB_ENTITY = 'work.job';

export const dealEntity = defineEntity({
  key: DEAL_ENTITY,
  module: 'crm',
  table: 'crm.deal',
  label: b('Deal', 'الصفقة'),
  plural: b('Deals', 'الصفقات'),
  searchFields: ['code', 'title'],
  commands: [],
  fields: {
    code: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    title: { type: 'text', label: b('Title', 'العنوان') },
    account_party_id: { type: 'link', to: 'masterdata.party', label: b('Account', 'العميل'), readOnly: true },
    business_line_id: {
      type: 'link',
      to: 'org.business_line',
      label: b('Business line', 'خط الأعمال'),
      readOnly: true,
    },
    owner_id: { type: 'link', to: 'core.app_user', label: b('Owner', 'المسؤول'), readOnly: true },
    stage_id: { type: 'link', to: 'crm.stage', label: b('Stage', 'المرحلة'), readOnly: true },
    probability: { type: 'percent', label: b('Probability', 'الاحتمال'), readOnly: true },
    value: { type: 'money', currencyField: 'currency', label: b('Value', 'القيمة') },
    currency: { type: 'currency', label: b('Currency', 'العملة') },
    expected_close: { type: 'date', label: b('Expected close', 'الإغلاق المتوقع') },
    next_step: { type: 'text', label: b('Next step', 'الخطوة التالية') },
    deal_source: { type: 'text', label: b('Where it came from', 'مصدر الصفقة'), readOnly: true },
    source: { type: 'text', label: b('Source', 'المصدر'), readOnly: true },
    external_id: { type: 'text', label: b('Reference in the source', 'المرجع في المصدر'), readOnly: true },
  },
});

export const agreementEntity = defineEntity({
  key: AGREEMENT_ENTITY,
  module: 'agreements',
  table: 'agreements.agreement',
  label: b('Agreement', 'الاتفاقية'),
  plural: b('Agreements', 'الاتفاقيات'),
  statusField: 'status',
  searchFields: ['number', 'reference'],
  commands: ['agreements.agreement.approve'],
  fields: {
    number: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    reference: { type: 'text', label: b('Reference', 'المرجع') },
    client_party_id: { type: 'link', to: 'masterdata.party', label: b('Client', 'العميل'), readOnly: true },
    business_line_id: {
      type: 'link',
      to: 'org.business_line',
      label: b('Business line', 'خط الأعمال'),
      readOnly: true,
    },
    owner_id: { type: 'link', to: 'core.app_user', label: b('Owner', 'المسؤول'), readOnly: true },
    currency: { type: 'currency', label: b('Currency', 'العملة'), readOnly: true },
    status: {
      type: 'choice',
      label: b('Status', 'الحالة'),
      valueList: 'agreements.agreement.status',
      readOnly: true,
    },
    end_reason: { type: 'text', label: b('End reason', 'سبب الإنهاء'), readOnly: true },
    source: { type: 'text', label: b('Source', 'المصدر'), readOnly: true },
    external_id: { type: 'text', label: b('Reference in the source', 'المرجع في المصدر'), readOnly: true },
  },
  buttons: [
    {
      key: 'approve',
      label: b('Approve', 'اعتماد'),
      command: 'agreements.agreement.approve',
      when: "status = 'draft'",
      variant: 'primary',
      confirm: b('Approve this agreement?', 'اعتماد هذه الاتفاقية؟'),
    },
  ],
});

export const requestEntity = defineEntity({
  key: REQUEST_ENTITY,
  module: 'work',
  table: 'work.request',
  label: b('Request', 'الطلب'),
  plural: b('Requests', 'الطلبات'),
  statusField: 'status',
  searchFields: ['number', 'subject'],
  commands: ['work.request.submit'],
  fields: {
    number: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    subject: { type: 'text', label: b('Subject', 'الموضوع') },
    client_party_id: { type: 'link', to: 'masterdata.party', label: b('Client', 'العميل'), readOnly: true },
    end_client_party_id: {
      type: 'link',
      to: 'masterdata.party',
      label: b('End client', 'العميل النهائي'),
      readOnly: true,
    },
    business_line_id: {
      type: 'link',
      to: 'org.business_line',
      label: b('Business line', 'خط الأعمال'),
      readOnly: true,
    },
    currency: { type: 'currency', label: b('Currency', 'العملة'), readOnly: true },
    channel: {
      type: 'choice',
      label: b('Channel', 'القناة'),
      valueList: 'work.request.channel',
      readOnly: true,
    },
    status: {
      type: 'choice',
      label: b('Status', 'الحالة'),
      valueList: 'work.request.status',
      readOnly: true,
    },
    cancelled_reason: { type: 'text', label: b('Cancel reason', 'سبب الإلغاء'), readOnly: true },
    source: { type: 'text', label: b('Source', 'المصدر'), readOnly: true },
    external_id: { type: 'text', label: b('Reference in the source', 'المرجع في المصدر'), readOnly: true },
  },
  buttons: [
    {
      key: 'submit',
      label: b('Submit', 'إرسال'),
      command: 'work.request.submit',
      when: "status = 'draft'",
      variant: 'primary',
    },
  ],
});

export const jobEntity = defineEntity({
  key: JOB_ENTITY,
  module: 'work',
  table: 'work.job',
  label: b('Job', 'المهمة'),
  plural: b('Jobs', 'المهام'),
  statusField: 'status',
  searchFields: ['number', 'subject'],
  commands: ['work.job.update_status'],
  fields: {
    number: { type: 'text', label: b('Number', 'الرقم'), readOnly: true },
    subject: { type: 'text', label: b('Subject', 'الموضوع'), readOnly: true },
    client_party_id: { type: 'link', to: 'masterdata.party', label: b('Client', 'العميل'), readOnly: true },
    product_id: { type: 'link', to: 'masterdata.product', label: b('Service', 'الخدمة'), readOnly: true },
    business_line_id: {
      type: 'link',
      to: 'org.business_line',
      label: b('Business line', 'خط الأعمال'),
      readOnly: true,
    },
    owner_id: { type: 'link', to: 'core.app_user', label: b('Owner', 'المسؤول'), readOnly: true },
    status: {
      type: 'choice',
      label: b('Status', 'الحالة'),
      valueList: 'work.job.status',
      readOnly: true,
    },
    waiting_on: {
      type: 'choice',
      label: b('Waiting on', 'بانتظار'),
      valueList: 'work.job.waiting_on',
      readOnly: true,
    },
    due_on: { type: 'date', label: b('Due on', 'تاريخ الاستحقاق'), readOnly: true },
    completed_on: { type: 'date', label: b('Completed on', 'تاريخ الإنجاز'), readOnly: true },
    cancelled_reason: { type: 'text', label: b('Cancel reason', 'سبب الإلغاء'), readOnly: true },
    fee: { type: 'money', currencyField: 'currency', label: b('Fee', 'الأتعاب'), readOnly: true },
    currency: { type: 'currency', label: b('Currency', 'العملة'), readOnly: true },
    source: { type: 'text', label: b('Source', 'المصدر'), readOnly: true },
    external_id: { type: 'text', label: b('Reference in the source', 'المرجع في المصدر'), readOnly: true },
  },
  buttons: [
    {
      key: 'start',
      label: b('Start work', 'بدء العمل'),
      command: 'work.job.update_status',
      when: "status = 'not_started' or status = 'waiting'",
      variant: 'soft',
    },
    {
      key: 'complete',
      label: b('Mark completed', 'تسجيل الإنجاز'),
      command: 'work.job.update_status',
      when: "status = 'in_progress'",
      variant: 'primary',
      confirm: b('Mark this job as completed?', 'تسجيل هذه المهمة كمنجزة؟'),
    },
  ],
});

const list = (key: string, values: [string, string, string][]) =>
  defineValueList({
    key,
    values: values.map(([code, en, ar], k) => ({ code, label: b(en, ar), order: k + 1 })),
  });

const lists = [
  list('agreements.term.status', [
    ['draft', 'Draft', 'مسودة'],
    ['in_approval', 'In approval', 'قيد الاعتماد'],
    ['approved', 'Approved', 'معتمدة'],
    ['superseded', 'Superseded', 'مستبدلة'],
  ]),
  list('agreements.billing_pattern', [
    ['once', 'Once', 'مرة واحدة'],
    ['monthly', 'Monthly', 'شهرياً'],
    ['quarterly', 'Quarterly', 'ربع سنوي'],
    ['half_yearly', 'Half-yearly', 'نصف سنوي'],
    ['yearly', 'Yearly', 'سنوياً'],
    ['per_use', 'Per use', 'حسب الاستخدام'],
  ]),
  list('work.request_line.decision', [
    ['pending', 'Pending', 'قيد النظر'],
    ['accepted', 'Accepted', 'مقبول'],
    ['declined', 'Declined', 'مرفوض'],
  ]),
  list('agreements.agreement.status', [
    ['draft', 'Draft', 'مسودة'],
    ['in_approval', 'In approval', 'قيد الاعتماد'],
    ['approved', 'Approved', 'معتمدة'],
    ['expired', 'Expired', 'منتهية'],
    ['ended', 'Ended', 'مُنهاة'],
    ['cancelled', 'Cancelled', 'ملغاة'],
  ]),
  list('work.request.status', [
    ['draft', 'Draft', 'مسودة'],
    ['submitted', 'Submitted', 'مرسل'],
    ['in_progress', 'In progress', 'قيد التنفيذ'],
    ['completed', 'Completed', 'مكتمل'],
    ['cancelled', 'Cancelled', 'ملغى'],
  ]),
  list('work.request.channel', [
    ['portal', 'Portal', 'البوابة'],
    ['email', 'Email', 'البريد'],
    ['phone', 'Phone', 'الهاتف'],
    ['message', 'Message', 'رسالة'],
    ['meeting', 'Meeting', 'اجتماع'],
    ['other', 'Other', 'أخرى'],
  ]),
  list('work.job.status', [
    ['not_started', 'Not started', 'لم تبدأ'],
    ['in_progress', 'In progress', 'قيد التنفيذ'],
    ['waiting', 'Waiting', 'بالانتظار'],
    ['completed', 'Completed', 'منجزة'],
    ['cancelled', 'Cancelled', 'ملغاة'],
  ]),
  list('work.job.waiting_on', [
    ['client', 'The client', 'العميل'],
    ['third_party', 'A third party', 'جهة خارجية'],
    ['other_job', 'Another job', 'مهمة أخرى'],
    ['internal', 'Internal', 'داخلي'],
  ]),
];

const screens = [
  defineScreen({
    key: 'crm.deal.list',
    entity: DEAL_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'code' },
      { field: 'title' },
      { field: 'account_party_id' },
      { field: 'stage_id' },
      { field: 'value' },
      { field: 'expected_close' },
    ],
    sort: [{ field: 'expected_close', dir: 'asc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'crm.deal.object',
    entity: DEAL_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'deal',
        label: b('Deal', 'الصفقة'),
        fields: [
          'code',
          'title',
          'account_party_id',
          'business_line_id',
          'owner_id',
          'stage_id',
          'probability',
        ],
      },
      {
        key: 'money',
        label: b('Value and dates', 'القيمة والتواريخ'),
        fields: ['value', 'currency', 'expected_close', 'next_step'],
      },
      { key: 'origin', label: b('Origin', 'الأصل'), fields: ['deal_source', 'source', 'external_id'] },
    ],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'agreements.agreement.list',
    entity: AGREEMENT_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'number' },
      { field: 'reference' },
      { field: 'client_party_id' },
      { field: 'status', chip: true },
    ],
    filters: ['status'],
    sort: [{ field: 'number', dir: 'asc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'agreements.agreement.object',
    entity: AGREEMENT_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'agreement',
        label: b('Agreement', 'الاتفاقية'),
        fields: ['number', 'reference', 'client_party_id', 'business_line_id', 'owner_id', 'currency'],
      },
      { key: 'state', label: b('Status', 'الحالة'), fields: ['status', 'end_reason'] },
      { key: 'origin', label: b('Origin', 'الأصل'), fields: ['source', 'external_id'] },
    ],
    buttons: ['approve'],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'work.request.list',
    entity: REQUEST_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'number' },
      { field: 'subject' },
      { field: 'client_party_id' },
      { field: 'status', chip: true },
    ],
    filters: ['status'],
    sort: [{ field: 'number', dir: 'asc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'work.request.object',
    entity: REQUEST_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'request',
        label: b('Request', 'الطلب'),
        fields: [
          'number',
          'subject',
          'client_party_id',
          'end_client_party_id',
          'business_line_id',
          'channel',
        ],
      },
      { key: 'state', label: b('Status', 'الحالة'), fields: ['status', 'cancelled_reason', 'currency'] },
      { key: 'origin', label: b('Origin', 'الأصل'), fields: ['source', 'external_id'] },
    ],
    buttons: ['submit'],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'work.job.list',
    entity: JOB_ENTITY,
    pageType: 'list',
    viewTypes: ['table'],
    columns: [
      { field: 'number' },
      { field: 'subject' },
      { field: 'client_party_id' },
      { field: 'fee' },
      { field: 'due_on' },
      { field: 'status', chip: true },
    ],
    filters: ['status'],
    sort: [{ field: 'number', dir: 'asc' }],
    clickBudget: 2,
  }),
  defineScreen({
    key: 'work.job.object',
    entity: JOB_ENTITY,
    pageType: 'object',
    sections: [
      {
        key: 'job',
        label: b('Job', 'المهمة'),
        fields: ['number', 'subject', 'client_party_id', 'product_id', 'business_line_id', 'owner_id'],
      },
      {
        key: 'progress',
        label: b('Progress', 'التقدم'),
        fields: ['status', 'waiting_on', 'due_on', 'completed_on', 'cancelled_reason'],
      },
      { key: 'money', label: b('Fee', 'الأتعاب'), fields: ['fee', 'currency'] },
      { key: 'origin', label: b('Origin', 'الأصل'), fields: ['source', 'external_id'] },
    ],
    buttons: ['start', 'complete'],
    clickBudget: 2,
  }),
];

register({
  entities: [dealEntity, agreementEntity, requestEntity, jobEntity],
  screens,
  valueLists: lists,
});
