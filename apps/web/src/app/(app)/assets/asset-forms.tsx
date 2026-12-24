'use client';
import {
  Button,
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  Field,
  Input,
  Textarea,
} from '@algonova/ui';
import { Plus } from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import type { AssetFormsData } from '../../../lib/finance-forms';
import { SelectField, toUnits, useLocalText } from '../fin/form-ui';
import { todayRiyadh, useAct } from '../fin/ui';

type Forms = AssetFormsData;
const opt = <T,>(v: T | '' | undefined) => (v === '' || v === undefined ? undefined : v);

function Shell({
  open,
  onClose,
  title,
  text,
  confirm,
  canSave,
  pending,
  onSave,
  children,
}: {
  open: boolean;
  onClose: () => void;
  title: string;
  text?: string;
  confirm: string;
  canSave: boolean;
  pending: boolean;
  onSave: () => void;
  children: React.ReactNode;
}) {
  const t = useTranslations('financeScreens');
  return (
    <Dialog open={open} onOpenChange={(o) => !o && onClose()}>
      <DialogContent closeLabel={t('cancel')}>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {text ? <DialogDescription>{text}</DialogDescription> : null}
        </DialogHeader>
        <div className="flex max-h-[60vh] flex-col gap-3 overflow-y-auto px-1">{children}</div>
        <DialogFooter>
          <Button variant="ghost" onClick={onClose}>
            {t('cancel')}
          </Button>
          <Button variant="primary" disabled={pending || !canSave} onClick={onSave}>
            {confirm}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

/** Add an asset by hand (fixed-assets.md §3.1): a draft in its category until it is activated from its card. */
export function AddAssetButton({ forms }: { forms: Forms | null }) {
  const t = useTranslations('financeScreens');
  const text = useLocalText();
  const { act, pending } = useAct();
  const [open, setOpen] = React.useState(false);
  const empty = {
    categoryId: '',
    nameEn: '',
    nameAr: '',
    serial: '',
    cost: '',
    residual: '',
    inServiceOn: todayRiyadh(),
    location: '',
    custodianPartyId: '',
    costCentreId: '',
  };
  const [f, setF] = React.useState(empty);
  const set = (p: Partial<typeof empty>) => setF((x) => ({ ...x, ...p }));
  if (!forms) return null;
  const ok =
    f.categoryId !== '' &&
    f.nameEn.trim() !== '' &&
    f.nameAr.trim() !== '' &&
    (toUnits(f.cost) ?? -1n) > 0n &&
    (f.residual === '' || toUnits(f.residual) !== null) &&
    f.inServiceOn !== '';
  return (
    <>
      <Button variant="primary" onClick={() => setOpen(true)}>
        <Plus aria-hidden="true" />
        {t('assetAdd')}
      </Button>
      <Shell
        open={open}
        onClose={() => setOpen(false)}
        title={t('assetAdd')}
        text={t('assetAddText')}
        confirm={t('assetAddSave')}
        canSave={ok}
        pending={pending}
        onSave={() =>
          act(
            'createAsset',
            {
              categoryId: f.categoryId,
              nameEn: f.nameEn.trim(),
              nameAr: f.nameAr.trim(),
              serial: opt(f.serial.trim()),
              cost: f.cost,
              residual: opt(f.residual),
              inServiceOn: f.inServiceOn,
              location: opt(f.location.trim()),
              custodianPartyId: opt(f.custodianPartyId),
              costCentreId: opt(f.costCentreId),
            },
            t('assetAdded'),
            (r) => {
              if (r.ok) {
                setOpen(false);
                setF(empty);
              }
            },
          )
        }
      >
        <SelectField
          id="a-cat"
          label={t('assetCategory')}
          required
          value={f.categoryId}
          onChange={(v) => set({ categoryId: v })}
          choices={forms.categories.map((c) => ({ value: c.id, label: text(c) }))}
        />
        <Field id="a-en" label={t('assetNameEn')} required>
          <Input value={f.nameEn} onChange={(e) => set({ nameEn: e.target.value })} />
        </Field>
        <Field id="a-ar" label={t('assetNameAr')} required>
          <Input dir="rtl" value={f.nameAr} onChange={(e) => set({ nameAr: e.target.value })} />
        </Field>
        <div className="grid grid-cols-2 gap-3">
          <Field id="a-cost" label={t('assetCost')} required>
            <Input
              inputMode="decimal"
              className="num"
              value={f.cost}
              onChange={(e) => set({ cost: e.target.value })}
            />
          </Field>
          <Field id="a-res" label={t('assetResidual')} hint={t('assetResidualHint')}>
            <Input
              inputMode="decimal"
              className="num"
              value={f.residual}
              onChange={(e) => set({ residual: e.target.value })}
            />
          </Field>
          <Field id="a-date" label={t('assetInService')} required>
            <Input type="date" value={f.inServiceOn} onChange={(e) => set({ inServiceOn: e.target.value })} />
          </Field>
          <Field id="a-serial" label={t('assetSerial')}>
            <Input value={f.serial} onChange={(e) => set({ serial: e.target.value })} />
          </Field>
        </div>
        <Field id="a-loc" label={t('assetLocation')}>
          <Input value={f.location} onChange={(e) => set({ location: e.target.value })} />
        </Field>
        <SelectField
          id="a-cust"
          label={t('assetCustodian')}
          value={f.custodianPartyId}
          onChange={(v) => set({ custodianPartyId: v })}
          choices={forms.custodians.map((c) => ({ value: c.id, label: text(c) }))}
        />
        <SelectField
          id="a-cc"
          label={t('fCostCentre')}
          value={f.costCentreId}
          onChange={(v) => set({ costCentreId: v })}
          choices={forms.costCentres.map((c) => ({ value: c.id, label: text(c) }))}
        />
      </Shell>
    </>
  );
}

/** Transfer an asset (fixed-assets.md §3.4): location, cost centre or custodian from a date. */
export function TransferAssetDialog({
  forms,
  asset,
  onClose,
}: {
  forms: Forms | null;
  asset: { id: string; name: string } | null;
  onClose: () => void;
}) {
  const t = useTranslations('financeScreens');
  const text = useLocalText();
  const { act, pending } = useAct();
  const [f, setF] = React.useState({
    effectiveDate: todayRiyadh(),
    toCostCentreId: '',
    toLocation: '',
    toCustodianPartyId: '',
    note: '',
  });
  React.useEffect(() => {
    if (asset)
      setF({
        effectiveDate: todayRiyadh(),
        toCostCentreId: '',
        toLocation: '',
        toCustodianPartyId: '',
        note: '',
      });
  }, [asset]);
  const set = (p: Partial<typeof f>) => setF((x) => ({ ...x, ...p }));
  if (!forms) return null;
  const ok = f.effectiveDate !== '' && (f.toCostCentreId || f.toLocation.trim() || f.toCustodianPartyId);
  return (
    <Shell
      open={asset !== null}
      onClose={onClose}
      title={t('assetTransferTitle', { name: asset?.name ?? '' })}
      text={t('assetTransferText')}
      confirm={t('assetTransferSave')}
      canSave={Boolean(ok)}
      pending={pending}
      onSave={() =>
        asset &&
        act(
          'transferAsset',
          {
            assetId: asset.id,
            effectiveDate: f.effectiveDate,
            toCostCentreId: opt(f.toCostCentreId),
            toLocation: opt(f.toLocation.trim()),
            toCustodianPartyId: opt(f.toCustodianPartyId),
            note: opt(f.note.trim()),
          },
          t('assetTransferred'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <Field id="t-date" label={t('assetEffective')} required>
        <Input type="date" value={f.effectiveDate} onChange={(e) => set({ effectiveDate: e.target.value })} />
      </Field>
      <Field id="t-loc" label={t('assetNewLocation')}>
        <Input value={f.toLocation} onChange={(e) => set({ toLocation: e.target.value })} />
      </Field>
      <SelectField
        id="t-cust"
        label={t('assetNewCustodian')}
        value={f.toCustodianPartyId}
        onChange={(v) => set({ toCustodianPartyId: v })}
        choices={forms.custodians.map((c) => ({ value: c.id, label: text(c) }))}
      />
      <SelectField
        id="t-cc"
        label={t('assetNewCostCentre')}
        value={f.toCostCentreId}
        onChange={(v) => set({ toCostCentreId: v })}
        choices={forms.costCentres.map((c) => ({ value: c.id, label: text(c) }))}
        hint={t('assetNewCostCentreHint')}
      />
      <Field id="t-note" label={t('assetNote')}>
        <Textarea rows={2} value={f.note} onChange={(e) => set({ note: e.target.value })} />
      </Field>
    </Shell>
  );
}

/** Dispose of an asset (fixed-assets.md §3.6): a sale (with proceeds and customer) or a scrap. */
export function DisposeAssetDialog({
  forms,
  asset,
  onClose,
}: {
  forms: Forms | null;
  asset: { id: string; name: string } | null;
  onClose: () => void;
}) {
  const t = useTranslations('financeScreens');
  const text = useLocalText();
  const { act, pending } = useAct();
  const [f, setF] = React.useState({
    disposedOn: todayRiyadh(),
    kind: 'scrap' as 'sale' | 'scrap',
    proceeds: '',
    customerId: '',
    taxCode: '',
    memo: '',
  });
  React.useEffect(() => {
    if (asset)
      setF({ disposedOn: todayRiyadh(), kind: 'scrap', proceeds: '', customerId: '', taxCode: '', memo: '' });
  }, [asset]);
  const set = (p: Partial<typeof f>) => setF((x) => ({ ...x, ...p }));
  if (!forms) return null;
  const sale = f.kind === 'sale';
  const ok =
    f.disposedOn !== '' &&
    (!sale || ((toUnits(f.proceeds) ?? -1n) >= 0n && f.customerId !== '' && f.taxCode !== ''));
  return (
    <Shell
      open={asset !== null}
      onClose={onClose}
      title={t('assetDisposeTitle', { name: asset?.name ?? '' })}
      text={t('assetDisposeText')}
      confirm={t('assetDisposeSave')}
      canSave={ok}
      pending={pending}
      onSave={() =>
        asset &&
        act(
          'disposeAsset',
          {
            assetId: asset.id,
            disposedOn: f.disposedOn,
            kind: f.kind,
            proceeds: sale ? f.proceeds : undefined,
            customerId: sale ? f.customerId : undefined,
            taxCode: sale ? f.taxCode : undefined,
            memo: opt(f.memo.trim()),
          },
          t('assetDisposed'),
          (r) => r.ok && onClose(),
        )
      }
    >
      <SelectField
        id="d-kind"
        label={t('assetDisposeKind')}
        blank={false}
        required
        value={f.kind}
        onChange={(v) => set({ kind: v as 'sale' | 'scrap' })}
        choices={[
          { value: 'scrap', label: t('assetScrap') },
          { value: 'sale', label: t('assetSale') },
        ]}
      />
      <Field id="d-date" label={t('assetDisposeDate')} required hint={t('assetDisposeDateHint')}>
        <Input type="date" value={f.disposedOn} onChange={(e) => set({ disposedOn: e.target.value })} />
      </Field>
      {sale ? (
        <>
          <Field id="d-proceeds" label={t('assetProceeds')} required>
            <Input
              inputMode="decimal"
              className="num"
              value={f.proceeds}
              onChange={(e) => set({ proceeds: e.target.value })}
            />
          </Field>
          <SelectField
            id="d-customer"
            label={t('assetBuyer')}
            required
            value={f.customerId}
            onChange={(v) => set({ customerId: v })}
            choices={forms.customers.map((c) => ({ value: c.id, label: text(c) }))}
          />
          <SelectField
            id="d-tax"
            label={t('fTaxCode')}
            required
            value={f.taxCode}
            onChange={(v) => set({ taxCode: v })}
            choices={forms.taxCodes.map((x) => ({ value: x.key, label: text({ en: x.en, ar: x.ar }) }))}
          />
        </>
      ) : null}
      <Field id="d-memo" label={t('assetNote')}>
        <Textarea rows={2} value={f.memo} onChange={(e) => set({ memo: e.target.value })} />
      </Field>
    </Shell>
  );
}
