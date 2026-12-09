'use client';
import {
  Button,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  Field,
  Input,
} from '@algonova/ui';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { createSupabaseBrowser } from '../../../lib/supabase/browser';
import { signOutAction } from '../../actions';

interface Enrolment {
  factorId: string;
  qr: string;
  secret: string;
}

/** Two-factor for staff: enrol an authenticator app the first time, then enter a code at every sign-in. */
export function TwoFactorForm() {
  const t = useTranslations('auth');
  const router = useRouter();
  const [factorId, setFactorId] = React.useState<string | null>(null);
  const [enrolment, setEnrolment] = React.useState<Enrolment | null>(null);
  const [error, setError] = React.useState<string | null>(null);
  const [busy, setBusy] = React.useState(false);
  const [ready, setReady] = React.useState(false);

  React.useEffect(() => {
    let cancelled = false;
    (async () => {
      const mfa = createSupabaseBrowser().auth.mfa;
      const factors = await mfa.listFactors();
      const verified = factors.data?.totp[0];
      if (verified) {
        if (!cancelled) setFactorId(verified.id);
      } else {
        // An unfinished enrolment from an earlier visit is dropped before a new one starts.
        for (const f of factors.data?.all ?? [])
          if (f.status === 'unverified') await mfa.unenroll({ factorId: f.id });
        const started = await mfa.enroll({ factorType: 'totp', friendlyName: 'Authenticator' });
        if (started.error) {
          if (!cancelled) setError(t('enrolFailed'));
        } else if (!cancelled) {
          setEnrolment({
            factorId: started.data.id,
            qr: started.data.totp.qr_code,
            secret: started.data.totp.secret,
          });
          setFactorId(started.data.id);
        }
      }
      if (!cancelled) setReady(true);
    })();
    return () => {
      cancelled = true;
    };
  }, [t]);

  async function onSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!factorId) return;
    const code = String(new FormData(event.currentTarget).get('code') ?? '').replace(/\s/g, '');
    setBusy(true);
    setError(null);
    const { error: failure } = await createSupabaseBrowser().auth.mfa.challengeAndVerify({ factorId, code });
    if (failure) {
      setError(t('wrongCode'));
      setBusy(false);
      return;
    }
    router.replace('/');
    router.refresh();
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle className="text-xl">{enrolment ? t('enrolTitle') : t('twoFactorTitle')}</CardTitle>
        <CardDescription>{enrolment ? t('enrolText') : t('twoFactorText')}</CardDescription>
      </CardHeader>
      <CardContent className="flex flex-col gap-4">
        {enrolment ? (
          <div className="flex flex-col items-center gap-2">
            {/* The QR code is an inline SVG data URI from the auth server. */}
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src={enrolment.qr}
              alt=""
              width={176}
              height={176}
              className="rounded-control border border-line bg-white p-2"
            />
            <p className="text-sm text-ink-muted">{t('secretLabel')}</p>
            <code
              dir="ltr"
              className="select-all break-all rounded-control bg-hover px-2 py-1 font-latin text-sm"
            >
              {enrolment.secret}
            </code>
          </div>
        ) : null}
        <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
          <Field id="code" label={t('code')} required error={error ?? undefined}>
            <Input
              name="code"
              inputMode="numeric"
              autoComplete="one-time-code"
              pattern="[0-9]{6}"
              maxLength={7}
              required
              dir="ltr"
              className="text-start tracking-widest"
            />
          </Field>
          <Button type="submit" disabled={busy || !ready || !factorId}>
            {busy ? t('verifying') : t('verify')}
          </Button>
        </form>
        <Button variant="ghost" onClick={() => void signOutAction()}>
          {t('backToSignIn')}
        </Button>
      </CardContent>
    </Card>
  );
}
