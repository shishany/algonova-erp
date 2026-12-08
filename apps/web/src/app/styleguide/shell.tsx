'use client';
import { otherLocale } from '@algonova/i18n/config';
import {
  AccountMenu,
  AppShell,
  CompanySwitcher,
  LanguageToggle,
  Logo,
  type NavGroup,
  NotificationsBell,
  Sidebar,
  ThemeToggle,
  TopBar,
} from '@algonova/ui';
import {
  Banknote,
  BookOpen,
  Boxes,
  CheckSquare,
  FileText,
  FolderKanban,
  Headset,
  LayoutDashboard,
  LogOut,
  Palette,
  Settings,
  ShoppingCart,
  UserRound,
  Users,
  Wallet,
} from 'lucide-react';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { usePreferences } from '../providers';

/** The placeholder back-office shell around the style guide. Module names are placeholders until phase 02. */
export function StyleguideShell({ children }: { children: React.ReactNode }) {
  const t = useTranslations('shell');
  const tc = useTranslations('common');
  const { locale, setLocale, theme, setTheme } = usePreferences();
  const [company, setCompany] = React.useState('sa');
  const other = otherLocale(locale);

  const groups: NavGroup[] = [
    {
      id: 'home',
      label: t('groups.home'),
      items: [
        { id: 'dashboard', label: t('items.dashboard'), href: '#', icon: LayoutDashboard },
        { id: 'approvals', label: t('items.approvals'), href: '#', icon: CheckSquare, badge: '4' },
      ],
    },
    {
      id: 'finance',
      label: t('groups.finance'),
      items: [
        { id: 'ledger', label: t('items.ledger'), href: '#', icon: BookOpen },
        { id: 'invoices', label: t('items.invoices'), href: '#', icon: FileText },
        { id: 'banks', label: t('items.banks'), href: '#', icon: Banknote },
      ],
    },
    {
      id: 'supplyChain',
      label: t('groups.supplyChain'),
      items: [
        { id: 'purchasing', label: t('items.purchasing'), href: '#', icon: ShoppingCart },
        { id: 'inventory', label: t('items.inventory'), href: '#', icon: Boxes },
      ],
    },
    {
      id: 'people',
      label: t('groups.people'),
      items: [
        { id: 'employees', label: t('items.employees'), href: '#', icon: Users },
        { id: 'payroll', label: t('items.payroll'), href: '#', icon: Wallet },
      ],
    },
    {
      id: 'service',
      label: t('groups.service'),
      items: [
        { id: 'helpdesk', label: t('items.helpdesk'), href: '#', icon: Headset },
        { id: 'projects', label: t('items.projects'), href: '#', icon: FolderKanban },
      ],
    },
    {
      id: 'platform',
      label: t('groups.platform'),
      items: [{ id: 'styleguide', label: t('items.styleguide'), href: '/styleguide', icon: Palette }],
    },
  ];

  const notifications = [
    { id: 'n1', title: t('sampleNotifications.n1'), time: t('minutesAgo', { count: 5 }), unread: true },
    { id: 'n2', title: t('sampleNotifications.n2'), time: t('minutesAgo', { count: 42 }), unread: true },
    { id: 'n3', title: t('sampleNotifications.n3'), time: t('hoursAgo', { count: 3 }) },
  ];
  const unread = notifications.filter((n) => n.unread).length;

  return (
    <AppShell
      labels={{
        skipToContent: t('skipToContent'),
        openMenu: t('openMenu'),
        closeMenu: t('closeMenu'),
        menu: t('menu'),
      }}
      sidebar={
        <Sidebar
          logo={<Logo tone="white" height={28} product={tc('product')} priority />}
          groups={groups}
          activeId="styleguide"
          label={t('modules')}
        />
      }
      topBar={
        <TopBar
          start={
            <CompanySwitcher
              companies={(['sa', 'jo', 'om'] as const).map((id) => ({ id, name: t(`companyNames.${id}`) }))}
              activeId={company}
              onSelect={setCompany}
              labels={{ switchCompany: t('switchCompany'), companies: t('companies') }}
            />
          }
          end={
            <>
              <LanguageToggle
                otherName={tc(`languages.${other}`)}
                otherLang={other}
                label={t('switchLanguage', { language: tc(`languages.${other}`) })}
                onToggle={() => setLocale(other)}
              />
              <ThemeToggle
                mode={theme}
                onToggle={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
                labels={{ toLight: t('lightMode'), toDark: t('darkMode') }}
              />
              <NotificationsBell
                items={notifications}
                labels={{
                  button: t('notificationsUnread', { count: unread }),
                  title: t('notifications'),
                  empty: t('noNotifications'),
                  viewAll: t('viewAll'),
                }}
              />
              <AccountMenu
                name={t('sampleUser')}
                email="m.shishani@algo-nova.com"
                label={t('account')}
                items={[
                  { id: 'profile', label: t('profile'), icon: UserRound },
                  { id: 'settings', label: t('settings'), icon: Settings },
                  { id: 'signout', label: t('signOut'), icon: LogOut, danger: true },
                ]}
              />
            </>
          }
        />
      }
    >
      {children}
    </AppShell>
  );
}
