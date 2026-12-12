import { describe, expect, it } from 'vitest';
import { allowedScreens, matchesSearch, screenAt } from './nav-model';

const screens = [
  { id: 'home', href: '/' },
  { id: 'invoices', href: '/invoices', permissions: ['ar.invoice.view'] },
  { id: 'overview', href: '/finance', permissions: ['ledger.entry.view', 'ar.invoice.view'] },
  { id: 'journal', href: '/journal', permissions: ['ledger.entry.view'] },
];

describe('navigation rules', () => {
  it('shows only the screens a held permission allows', () => {
    expect(allowedScreens(screens, new Set()).map((s) => s.id)).toEqual(['home']);
    expect(allowedScreens(screens, new Set(['ar.invoice.view'])).map((s) => s.id)).toEqual([
      'home',
      'invoices',
      'overview',
    ]);
  });

  it('finds the open screen from the address', () => {
    expect(screenAt(screens, '/')?.id).toBe('home');
    expect(screenAt(screens, '/invoices/12')?.id).toBe('invoices');
    expect(screenAt(screens, '/invoices-archive')).toBeUndefined();
    expect(screenAt(screens, '/unknown')).toBeUndefined();
  });

  it('matches English and Arabic names, whatever the letter variants', () => {
    const names = ['Journal entries', 'قيود اليومية', 'Finance'];
    expect(matchesSearch(names, '')).toBe(true);
    expect(matchesSearch(names, 'fin JOUR')).toBe(true);
    expect(matchesSearch(names, 'اليوميه')).toBe(true);
    expect(matchesSearch(['الإعدادات'], 'اعدادات')).toBe(true);
    expect(matchesSearch(['المهام'], 'المَهَامّ')).toBe(true);
    expect(matchesSearch(names, 'payroll')).toBe(false);
  });
});
