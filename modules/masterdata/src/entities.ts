import { defineEntity, defineScreen, defineValueList, register } from '@algonova/metadata';

// The party as the screen engine sees it (screen-engine.md): one definition drives the list and the object page, in both
// languages. The fields use the database column names. Nothing here is a screen written by hand.
export const PARTY_ENTITY = 'masterdata.party';

export const partyEntity = defineEntity({
  key: PARTY_ENTITY,
  module: 'masterdata',
  table: 'masterdata.party',
  label: { en: 'Party', ar: 'الطرف' },
  plural: { en: 'Parties', ar: 'الأطراف' },
  statusField: 'status',
  searchFields: ['code', 'name_en', 'name_ar'],
  commands: [],
  fields: {
    code: { type: 'text', label: { en: 'Code', ar: 'الرمز' }, readOnly: true },
    kind: {
      type: 'choice',
      label: { en: 'Kind', ar: 'النوع' },
      valueList: 'masterdata.party.kind',
      readOnly: true,
    },
    name_en: { type: 'text', label: { en: 'Name (English)', ar: 'الاسم (إنجليزي)' } },
    name_ar: { type: 'text', label: { en: 'Name (Arabic)', ar: 'الاسم (عربي)' } },
    country: { type: 'country', label: { en: 'Country', ar: 'الدولة' } },
    language: {
      type: 'choice',
      label: { en: 'Language', ar: 'اللغة' },
      valueList: 'masterdata.party.language',
    },
    status: {
      type: 'choice',
      label: { en: 'Status', ar: 'الحالة' },
      valueList: 'masterdata.party.status',
      readOnly: true,
    },
    block_reason: { type: 'text', label: { en: 'Block reason', ar: 'سبب الإيقاف' }, readOnly: true },
    data_quality: {
      type: 'choice',
      label: { en: 'Data quality', ar: 'جودة البيانات' },
      valueList: 'masterdata.party.data_quality',
      readOnly: true,
    },
    completeness: { type: 'percent', label: { en: 'Completeness', ar: 'الاكتمال' }, readOnly: true },
    source: { type: 'text', label: { en: 'Source', ar: 'المصدر' }, readOnly: true },
    external_id: {
      type: 'text',
      label: { en: 'Reference in the source', ar: 'المرجع في المصدر' },
      readOnly: true,
    },
  },
});

const lists = [
  defineValueList({
    key: 'masterdata.party.kind',
    values: [
      { code: 'organisation', label: { en: 'Organisation', ar: 'منشأة' }, order: 1 },
      { code: 'person', label: { en: 'Person', ar: 'شخص' }, order: 2 },
    ],
  }),
  defineValueList({
    key: 'masterdata.party.language',
    values: [
      { code: 'ar', label: { en: 'Arabic', ar: 'العربية' }, order: 1 },
      { code: 'en', label: { en: 'English', ar: 'الإنجليزية' }, order: 2 },
    ],
  }),
  defineValueList({
    key: 'masterdata.party.status',
    values: [
      { code: 'draft', label: { en: 'Draft', ar: 'مسودة' }, order: 1 },
      { code: 'active', label: { en: 'Active', ar: 'نشط' }, order: 2 },
      { code: 'blocked', label: { en: 'Blocked', ar: 'موقوف' }, order: 3 },
    ],
  }),
  defineValueList({
    key: 'masterdata.party.data_quality',
    values: [
      { code: 'valid', label: { en: 'Valid', ar: 'سليمة' }, order: 1 },
      { code: 'incomplete', label: { en: 'Incomplete', ar: 'غير مكتملة' }, order: 2 },
      { code: 'needs_review', label: { en: 'Needs review', ar: 'تحتاج مراجعة' }, order: 3 },
    ],
  }),
];

export const partyListScreen = defineScreen({
  key: 'masterdata.party.list',
  entity: PARTY_ENTITY,
  pageType: 'list',
  viewTypes: ['table'],
  columns: [
    { field: 'code' },
    { field: 'name_en' },
    { field: 'name_ar' },
    { field: 'kind' },
    { field: 'country' },
    { field: 'status', chip: true },
    { field: 'data_quality' },
  ],
  filters: ['status', 'kind', 'data_quality'],
  sort: [{ field: 'code', dir: 'asc' }],
  clickBudget: 2,
});

export const partyObjectScreen = defineScreen({
  key: 'masterdata.party.object',
  entity: PARTY_ENTITY,
  pageType: 'object',
  sections: [
    {
      key: 'identity',
      label: { en: 'Identity', ar: 'الهوية' },
      fields: ['code', 'kind', 'name_en', 'name_ar', 'country', 'language'],
    },
    {
      key: 'state',
      label: { en: 'Status and quality', ar: 'الحالة والجودة' },
      fields: ['status', 'block_reason', 'data_quality', 'completeness'],
    },
    {
      key: 'origin',
      label: { en: 'Origin', ar: 'الأصل' },
      fields: ['source', 'external_id'],
    },
  ],
  clickBudget: 2,
});

register({
  entities: [partyEntity],
  screens: [partyListScreen, partyObjectScreen],
  valueLists: lists,
});
