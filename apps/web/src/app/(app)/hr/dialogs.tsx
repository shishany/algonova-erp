'use client';
import { Field, Input } from '@algonova/ui';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { SelectField } from '../fin/form-ui';
import { todayRiyadh, useLocalName } from '../fin/ui';
import { FormDialog, useHrAct } from './ui';

/** Records a new term of a document: a renewal keeps the old term as superseded (§3.5 rule 5). */
export function RenewDialog({
  documentId,
  title,
  currency,
  onClose,
}: {
  documentId: string | null;
  title: string;
  currency: string;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const { act, pending } = useHrAct();
  const [issuedOn, setIssuedOn] = React.useState('');
  const [expiresOn, setExpiresOn] = React.useState('');
  const [cost, setCost] = React.useState('');
  const [paidBy, setPaidBy] = React.useState('company');
  React.useEffect(() => {
    if (!documentId) {
      setIssuedOn('');
      setExpiresOn('');
      setCost('');
    }
  }, [documentId]);
  return (
    <FormDialog
      open={documentId !== null}
      title={title}
      confirm={t('renewSave')}
      pending={pending}
      disabled={expiresOn === ''}
      onClose={onClose}
      onConfirm={() =>
        act(
          'renewDocument',
          {
            documentId,
            issuedOn: issuedOn || undefined,
            expiresOn,
            cost: cost || undefined,
            costCurrency: cost ? currency : undefined,
            paidBy: cost ? paidBy : undefined,
          },
          t('renewDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <Field id="r-issued" label={t('issuedOn')}>
        <Input type="date" value={issuedOn} onChange={(e) => setIssuedOn(e.target.value)} />
      </Field>
      <Field id="r-expires" label={t('expiresOn')} required>
        <Input type="date" value={expiresOn} onChange={(e) => setExpiresOn(e.target.value)} />
      </Field>
      <Field id="r-cost" label={`${t('cost')} (${currency})`}>
        <Input inputMode="decimal" value={cost} onChange={(e) => setCost(e.target.value)} />
      </Field>
      <SelectField
        id="r-paid"
        label={t('paidBy')}
        value={paidBy}
        onChange={setPaidBy}
        blank={false}
        choices={[
          { value: 'company', label: t('paidCompany') },
          { value: 'employee', label: t('paidEmployee') },
        ]}
      />
    </FormDialog>
  );
}

/** Adds a document: its number is stored apart behind the identity right (§3.5, ADR-0013 decision 1). */
export function AddDocumentDialog({
  open,
  employeeId,
  types,
  currency,
  onClose,
}: {
  open: boolean;
  employeeId: string;
  types: { code: string; nameEn: string; nameAr: string; expires: boolean }[];
  currency: string;
  onClose: () => void;
}) {
  const t = useTranslations('people');
  const name = useLocalName();
  const { act, pending } = useHrAct();
  const [type, setType] = React.useState('');
  const [number, setNumber] = React.useState('');
  const [issuedOn, setIssuedOn] = React.useState('');
  const [expiresOn, setExpiresOn] = React.useState('');
  const [cost, setCost] = React.useState('');
  const expires = types.find((x) => x.code === type)?.expires ?? true;
  React.useEffect(() => {
    if (!open) {
      setType('');
      setNumber('');
      setIssuedOn('');
      setExpiresOn('');
      setCost('');
    }
  }, [open]);
  return (
    <FormDialog
      open={open}
      title={t('docAdd')}
      confirm={t('docAddSave')}
      pending={pending}
      disabled={!type || number.trim() === '' || (expires && expiresOn === '')}
      onClose={onClose}
      onConfirm={() =>
        act(
          'addDocument',
          {
            employeeId,
            typeCode: type,
            number: number.trim(),
            issuedOn: issuedOn || undefined,
            expiresOn: expiresOn || undefined,
            cost: cost || undefined,
            costCurrency: cost ? currency : undefined,
            paidBy: cost ? 'company' : undefined,
          },
          t('docAddDone'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <SelectField
        id="d-type"
        label={t('docType')}
        value={type}
        onChange={setType}
        required
        choices={types.map((x) => ({ value: x.code, label: name(x.nameEn, x.nameAr) }))}
      />
      <Field id="d-number" label={t('docNumber')} hint={t('docNumberHint')} required>
        <Input value={number} onChange={(e) => setNumber(e.target.value)} autoComplete="off" />
      </Field>
      <Field id="d-issued" label={t('issuedOn')}>
        <Input
          type="date"
          max={todayRiyadh()}
          value={issuedOn}
          onChange={(e) => setIssuedOn(e.target.value)}
        />
      </Field>
      {expires ? (
        <Field id="d-expires" label={t('expiresOn')} required>
          <Input type="date" value={expiresOn} onChange={(e) => setExpiresOn(e.target.value)} />
        </Field>
      ) : null}
      <Field id="d-cost" label={`${t('cost')} (${currency})`}>
        <Input inputMode="decimal" value={cost} onChange={(e) => setCost(e.target.value)} />
      </Field>
    </FormDialog>
  );
}
