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

export function SignInForm() {
  const t = useTranslations('auth');
  const router = useRouter();
  const [error, setError] = React.useState<string | null>(null);
  const [busy, setBusy] = React.useState(false);

  async function onSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setBusy(true);
    setError(null);
    const { error: failure } = await createSupabaseBrowser().auth.signInWithPassword({
      email: String(form.get('email') ?? '').trim(),
      password: String(form.get('password') ?? ''),
    });
    if (failure) {
      setError(t('invalidCredentials'));
      setBusy(false);
      return;
    }
    router.replace('/two-factor');
    router.refresh();
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle className="text-xl">{t('signInTitle')}</CardTitle>
        <CardDescription>{t('signInText')}</CardDescription>
      </CardHeader>
      <CardContent>
        <form onSubmit={onSubmit} className="flex flex-col gap-4" noValidate>
          <Field id="email" label={t('email')} required>
            <Input
              name="email"
              type="email"
              autoComplete="username"
              required
              dir="ltr"
              className="text-start"
            />
          </Field>
          <Field id="password" label={t('password')} required error={error ?? undefined}>
            <Input
              name="password"
              type="password"
              autoComplete="current-password"
              required
              dir="ltr"
              className="text-start"
            />
          </Field>
          <Button type="submit" disabled={busy}>
            {busy ? t('signingIn') : t('signInButton')}
          </Button>
        </form>
      </CardContent>
    </Card>
  );
}
