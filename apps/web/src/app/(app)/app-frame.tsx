'use client';
import { otherLocale } from '@algonova/i18n/config';
import type { MyCompany } from '@algonova/identity';
import {
  AccountMenu,
  AppShell,
  CompanySwitcher,
  EmptyState,
  LanguageToggle,
  Logo,
  NotificationsBell,
  type NotificationItem,
  type NavGroup,
  Sidebar,
  ThemeToggle,
  TopBar,
} from '@algonova/ui';
import {
  Building2,
  CheckSquare,
  GitBranch,
  Handshake,
  LayoutDashboard,
  LogOut,
  ShoppingCart,
  Users,
  FileSignature,
  Inbox,
  ListChecks,
  Gauge,
} from 'lucide-react';
import { usePathname, useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import { signOutAction, switchCompanyAction } from '../actions';
import { usePreferences } from '../providers';

/** Pages that can show the Group; every other page asks the person to pick a company (consolidation.md §3.1 rule 2). */
const GROUP_PAGES = ['/', '/finance'];

export interface CompanyContext {
  current: MyCompany | null;
  /** True when the person chose the Group (consolidated view) in the switcher. */
  inGroup: boolean;
}
const Ctx = React.createContext<CompanyContext>({ current: null, inGroup: false });
export const useCompany = () => React.useContext(Ctx);

/** The signed-in shell: Algonova sidebar, company switcher (the user's memberships), language and theme, account. */
export function AppFrame({
  companies,
  currentId,
  hasGroup,
  inGroup,
  user,
  bell,
  children,
}: {
  companies: MyCompany[];
  currentId: string | null;
  hasGroup: boolean;
  inGroup: boolean;
  user: { email: string; nameEn: string; nameAr: string };
  bell: NotificationItem[];
  children: React.ReactNode;
}) {
  const t = useTranslations('shell');
  const tc = useTranslations('common');
  const router = useRouter();
  const pathname = usePathname();
  const { locale, setLocale, theme, setTheme } = usePreferences();
  const [, startTransition] = React.useTransition();
  const other = otherLocale(locale);
  const current = companies.find((c) => c.id === currentId) ?? null;
  const nameOf = (c: MyCompany) => (locale === 'ar' ? c.nameAr : c.nameEn);

  const groups: NavGroup[] = [
    {
      id: 'home',
      label: t('groups.home'),
      items: [{ id: 'home', label: t('items.home'), href: '/', icon: LayoutDashboard }],
    },
    {
      id: 'work',
      label: t('groups.work'),
      items: [
        { id: 'approvals', label: t('items.approvals'), href: '/approvals', icon: CheckSquare },
        { id: 'deals', label: t('items.deals'), href: '/deals', icon: Handshake },
        { id: 'agreements', label: t('items.agreements'), href: '/agreements', icon: FileSignature },
        { id: 'requests', label: t('items.requests'), href: '/requests', icon: Inbox },
        { id: 'jobs', label: t('items.jobs'), href: '/jobs', icon: ListChecks },
        { id: 'purchasing', label: t('items.purchasing'), href: '/purchase-requests', icon: ShoppingCart },
      ],
    },
    {
      id: 'finance',
      label: t('groups.finance'),
      items: [
        { id: 'workspace', label: t('items.workspace'), href: '/finance', icon: Gauge },
        { id: 'invoices', label: t('items.invoices'), href: '/invoices', icon: FileSignature },
        { id: 'journal', label: t('items.journal'), href: '/journal', icon: ListChecks },
      ],
    },
    {
      id: 'organisation',
      label: t('groups.organisation'),
      items: [
        { id: 'parties', label: t('items.parties'), href: '/parties', icon: Users },
        { id: 'branches', label: t('items.branches'), href: '/branches', icon: GitBranch },
      ],
    },
  ];
  const ACTIVE: [string, string][] = [
    ['/branches', 'branches'],
    ['/parties', 'parties'],
    ['/deals', 'deals'],
    ['/agreements', 'agreements'],
    ['/finance', 'workspace'],
    ['/invoices', 'invoices'],
    ['/journal', 'journal'],
    ['/requests', 'requests'],
    ['/jobs', 'jobs'],
    ['/approvals', 'approvals'],
    ['/purchase-requests', 'purchasing'],
  ];
  const activeId = ACTIVE.find(([prefix]) => pathname.startsWith(prefix))?.[1] ?? 'home';
  const displayName =
    (locale === 'ar' ? user.nameAr || user.nameEn : user.nameEn || user.nameAr) || user.email;

  return (
    <Ctx.Provider value={{ current, inGroup }}>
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
            activeId={activeId}
            label={t('modules')}
          />
        }
        topBar={
          <TopBar
            start={
              current ? (
                <CompanySwitcher
                  companies={companies.map((c) => ({ id: c.id, name: nameOf(c) }))}
                  activeId={inGroup ? 'group' : current.id}
                  group={hasGroup ? { id: 'group', name: t('group') } : undefined}
                  onSelect={(id) =>
                    startTransition(async () => {
                      await switchCompanyAction(id);
                      router.refresh();
                    })
                  }
                  labels={{ switchCompany: t('switchCompany'), companies: t('companies') }}
                />
              ) : null
            }
            end={
              <>
                <NotificationsBell
                  items={bell}
                  labels={{
                    button: t('notifications'),
                    title: t('notifications'),
                    empty: t('noNotifications'),
                    viewAll: t('viewAll'),
                  }}
                />
                <LanguageToggle
                  otherName={tc(`languages.${other}`)}
                  otherLang={other}
                  label={t('switchLanguage', { language: tc(`languages.${other}`) })}
                  onToggle={() => {
                    setLocale(other);
                    router.refresh(); // pages drawn on the server read the language cookie again
                  }}
                />
                <ThemeToggle
                  mode={theme}
                  onToggle={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
                  labels={{ toLight: t('lightMode'), toDark: t('darkMode') }}
                />
                <AccountMenu
                  name={displayName}
                  email={user.email}
                  label={t('account')}
                  items={[
                    {
                      id: 'signout',
                      label: t('signOut'),
                      icon: LogOut,
                      danger: true,
                      onSelect: () => void signOutAction(),
                    },
                  ]}
                />
              </>
            }
          />
        }
      >
        {current &&
        inGroup &&
        !GROUP_PAGES.some((p) => (p === '/' ? pathname === '/' : pathname.startsWith(p))) ? (
          <EmptyState icon={Building2} title={t('groupPickCompany')} text={t('groupPickCompanyText')} />
        ) : current ? (
          children
        ) : (
          <EmptyState icon={Building2} title={t('companies')} text={t('noNotifications')} />
        )}
      </AppShell>
    </Ctx.Provider>
  );
}
