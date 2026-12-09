import { describe, expect, it } from 'vitest';
import {
  mapClient,
  mapContact,
  mapJobStatus,
  mapStatus,
  normalizePhone,
  parseCsv,
  pickPhones,
  splitPhones,
  tally,
  toMoney,
} from './tracker';

// Made-up fixtures only: the real export never enters the repository.
describe('tracker export mapping', () => {
  it('parses quotes, line breaks inside quotes and null words', () => {
    const rows = parseCsv('﻿a,b,c\r\n1,"x, ""y""",null\r\n2,"line\nbreak",\r\n');
    expect(rows).toEqual([
      { a: '1', b: 'x, "y"', c: null },
      { a: '2', b: 'line\nbreak', c: null },
    ]);
  });

  it('maps client status as parties.md §9 says', () => {
    expect(mapStatus('Prospect')).toMatchObject({ status: 'draft', known: true });
    expect(mapStatus('Active')).toMatchObject({ status: 'active', known: true });
    expect(mapStatus('Inactive')).toMatchObject({
      status: 'blocked',
      blockReason: 'imported inactive',
      known: true,
    });
    expect(mapStatus('Weird').known).toBe(false);
  });

  it('puts each name in its script, keeps valid identifiers, drops invalid ones and flags them', () => {
    const c = mapClient(
      {
        client_code: 'T-1',
        directory_id: 'd1',
        name: 'شركة تجريبية',
        name_ar: null,
        cr: '1234567890',
        vat: '12345',
        parent_client_id: 'T-0',
        status: 'Active',
        type: 'Other',
      },
      {
        id: 'd1',
        name: 'شركة تجريبية',
        email: 'x@example.test',
        phone: '0500000000 / 0511111111',
        client_type: 'Direct',
      },
    );
    expect(c.nameAr).toBe('شركة تجريبية');
    expect(c.nameEn).toBeUndefined();
    expect(c.cr).toBe('1234567890');
    expect(c.vat).toBeUndefined();
    expect(c.mobile).toBe('+966500000000');
    expect(c.importInfo.otherPhones).toEqual(['+966511111111']);
    expect(c.parentExternalId).toBe('T-0');
    expect(c.status).toBe('active');
    expect(c.issues).toEqual(
      expect.arrayContaining(['vat_invalid', 'several_phones', 'name_one_script_only']),
    );
  });

  it('flags a client without a directory record', () => {
    const c = mapClient({ client_code: 'T-2', name: 'Test Trading', status: 'Prospect' }, undefined);
    expect(c.nameEn).toBe('Test Trading');
    expect(c.issues).toContain('no_directory_record');
  });

  it('turns a repeated label into a unique name and drops channels the client already has', () => {
    const client = mapClient(
      { client_code: 'T-3', name: 'Test Trading', status: 'Active' },
      { id: 'd', name: 'Test Trading', email: 'a@example.test', phone: '0500000000' },
    );
    const c = mapContact(
      { id: 'c1', name: 'General Contact', email: 'A@example.test', phone: '0500000000', is_primary: 'true' },
      'T-3',
      client,
      91,
    );
    expect(c.generic).toBe(true);
    expect(c.nameEn).toBe('General Contact (T-3)');
    expect(c.email).toBeUndefined();
    expect(c.mobile).toBeUndefined();
    expect(c.isPrimary).toBe(true);
    expect(c.issues).toEqual(
      expect.arrayContaining(['generic_contact_name', 'contact_channel_same_as_client']),
    );
    const named = mapContact({ id: 'c2', name: 'Test Person' }, 'T-3', client, 1);
    expect(named.generic).toBe(false);
    expect(named.nameEn).toBe('Test Person');
  });

  it('maps job status and money', () => {
    expect(mapJobStatus('With CB')).toMatchObject({ status: 'waiting', waitingOn: 'third_party' });
    expect(mapJobStatus('Waiting')).toMatchObject({ status: 'waiting', waitingOn: 'client' });
    expect(mapJobStatus('Completed').status).toBe('completed');
    expect(mapJobStatus('???').known).toBe(false);
    expect(toMoney('350.00')).toBe('350.00');
    expect(toMoney(75)).toBe('75');
    expect(toMoney('abc')).toBeNull();
    expect(toMoney('1.123456')).toBe('1.1234');
    expect(splitPhones('1 / 2;3')).toEqual(['1', '2', '3']);
  });

  it('normalises Saudi phone formats and drops what cannot be a number', () => {
    expect(normalizePhone('050 000 0000')).toBe('+966500000000');
    expect(normalizePhone('500000000')).toBe('+966500000000');
    expect(normalizePhone('0112345678')).toBe('+966112345678');
    expect(normalizePhone('00966500000000')).toBe('+966500000000');
    expect(normalizePhone('+962 7 9000 0000')).toBe('+962790000000');
    expect(normalizePhone('12345')).toBeNull();
    expect(pickPhones('abc / 0500000000')).toEqual({
      main: '+966500000000',
      others: ['abc'],
      unusable: true,
    });
  });

  it('copies the English name into the Arabic field when the old system had no Arabic one', () => {
    const c = mapClient(
      { client_code: 'T-4', name: 'Test Trading', name_ar: 'Test Trading', status: 'Prospect' },
      undefined,
    );
    expect(c.nameEn).toBe('Test Trading');
    expect(c.nameAr).toBe('Test Trading');
    expect(c.issues).toContain('arabic_name_is_latin_copy');
  });

  it('counts each issue once per row', () => {
    expect(tally([['cr_invalid', 'cr_invalid'], ['cr_invalid'], []])).toEqual({ cr_invalid: 2 });
  });
});
