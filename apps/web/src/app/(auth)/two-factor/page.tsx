import { redirect } from 'next/navigation';
import { devSkipsMfa } from '../../../lib/env';
import { TwoFactorForm } from './two-factor-form';

export default function TwoFactorPage() {
  if (devSkipsMfa()) redirect('/');
  return <TwoFactorForm />;
}
