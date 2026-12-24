'use client';
import { otherLocale } from '@algonova/i18n/config';
import ar from '@algonova/i18n/messages/ar.json';
import en from '@algonova/i18n/messages/en.json';
import type { MyCompany } from '@algonova/identity';
import {
  AccountMenu,
  allowedScreens,
  AppShell,
  CommandPalette,
  CompanySwitcher,
  EmptyState,
  LanguageToggle,
  Logo,
  ModuleSwitcher,
  NotificationsBell,
  type NotificationItem,
  type NavGroup,
  type NavItem,
  type PaletteItem,
  screenAt,
  Sidebar,
  ThemeToggle,
  TopBar,
  useToast,
} from '@algonova/ui';
import { Building2, LayoutDashboard, LogOut } from 'lucide-react';
import { usePathname, useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import * as React from 'react';
import {
  COMMON_SECTIONS,
  HOME_MODULE,
  MODULES,
  type Module,
  type Screen,
  type Section,
} from '../../lib/navigation';
import { MODULE_COOKIE, SIDEBAR_COOKIE, writeCookie } from '../../lib/preferences';
import { signOutAction, switchCompanyAction } from '../actions';
import { usePreferences } from '../providers';
import { setFavoriteAction } from './favorite-actions';

/** Pages that can show the Group; every other page asks the person to pick a company (consolidation.md §3.1 rule 2). */
const GROUP_PAGES = ['/', '/finance', '/consolidation', '/statements'];
/** Inside a group page, these company-only pages still ask for one company. */
const COMPANY_ONLY = ['/statements/trial-balance'];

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
  permissions,
  favorites,
  rememberedModule,
  initialCollapsed,
  bell,
  children,
}: {
  companies: MyCompany[];
  currentId: string | null;
  hasGroup: boolean;
  inGroup: boolean;
  user: { email: string; nameEn: string; nameAr: string };
  /** The screen permissions the person holds in the current company. */
  permissions: string[];
  /** Pinned screen ids, in order. */
  favorites: string[];
  rememberedModule: string | null;
  initialCollapsed: boolean;
  bell: NotificationItem[];
  children: React.ReactNode;
}) {
  const t = useTranslations('shell');
  const tc = useTranslations('common');
  const router = useRouter();
  const pathname = usePathname();
  const { locale, dir, setLocale, theme, setTheme } = usePreferences();
  const { toast } = useToast();
  const [, startTransition] = React.useTransition();
  const other = otherLocale(locale);
  const current = companies.find((c) => c.id === currentId) ?? null;
  const nameOf = (c: MyCompany) => (locale === 'ar' ? c.nameAr : c.nameEn);

  // Only what the person's permissions allow; row-level security protects the data itself.
  const held = React.useMemo(() => new Set(permissions), [permissions]);
  const visible = (sections: Section[]) =>
    sections
      .map((section) => ({ ...section, screens: allowedScreens(section.screens, held) }))
      .filter((section) => section.screens.length > 0);
  const common = visible(COMMON_SECTIONS);
  const modules: Module[] = MODULES.map((m) => ({ ...m, sections: visible(m.sections) })).filter(
    (m) => m.sections.length > 0,
  );
  const screens = [...common, ...modules.flatMap((m) => m.sections)].flatMap((section) => section.screens);
  const activeScreen = screenAt(screens, pathname);

  // The sidebar shows the module of the open screen; a cross-module screen keeps the last one.
  const pathModule = modules.find((m) =>
    m.sections.some((section) => section.screens.some((screen) => screen.id === activeScreen?.id)),
  );
  const [remembered, setRemembered] = React.useState(rememberedModule ?? HOME_MODULE);
  const moduleId = pathModule?.id ?? remembered;
  const currentModule = modules.find((m) => m.id === moduleId);
  const rememberModule = React.useCallback((id: string) => {
    setRemembered(id);
    writeCookie(MODULE_COOKIE, id);
  }, []);
  React.useEffect(() => {
    if (pathModule) rememberModule(pathModule.id);
  }, [pathModule?.id, rememberModule]); // eslint-disable-line react-hooks/exhaustive-deps

  const [collapsed, setCollapsed] = React.useState(initialCollapsed);
  const toggleCollapsed = () => {
    setCollapsed(!collapsed);
    writeCookie(SIDEBAR_COOKIE, collapsed ? 'expanded' : 'collapsed');
  };

  // Shown at once, then confirmed by the command; a refusal puts the star back.
  const [pinned, setPinned] = React.useState(favorites);
  const serverFavorites = favorites.join(' ');
  React.useEffect(() => setPinned(favorites), [serverFavorites, currentId]); // eslint-disable-line react-hooks/exhaustive-deps
  const togglePin = (item: NavItem, pin: boolean) => {
    const before = pinned;
    setPinned(pin ? [...before, item.id] : before.filter((id) => id !== item.id));
    startTransition(async () => {
      if (await setFavoriteAction(item.id, pin).catch(() => false)) return;
      setPinned(before);
      toast({ title: t('favoriteFailed'), tone: 'error' });
    });
  };

  const toItem = (screen: Screen): NavItem => ({
    id: screen.id,
    label: t(`items.${screen.labelKey}`),
    href: screen.href,
    icon: screen.icon,
  });
  const toGroup = (section: Section): NavGroup => ({
    id: section.id,
    label: t(`groups.${section.labelKey}`),
    items: section.screens.map(toItem),
  });
  const favoriteItems = pinned.flatMap((id) => screens.filter((screen) => screen.id === id).map(toItem));
  const groups: NavGroup[] = [
    ...common.map(toGroup),
    ...(favoriteItems.length ? [{ id: 'favorites', label: t('favorites'), items: favoriteItems }] : []),
    ...(currentModule?.sections.map(toGroup) ?? []),
  ];

  // The palette searches every module, by the names in both languages.
  const bothNames = (group: 'items' | 'groups', key: string) =>
    [en, ar].map((messages) => (messages.shell[group] as Record<string, string>)[key] ?? '');
  const paletteItems: PaletteItem[] = [
    ...common.map((section) => ({ section, groupKey: section.labelKey })),
    ...modules.flatMap((m) => m.sections.map((section) => ({ section, groupKey: m.labelKey }))),
  ].flatMap(({ section, groupKey }) =>
    section.screens.map((screen) => ({
      id: screen.id,
      label: t(`items.${screen.labelKey}`),
      group: t(`groups.${groupKey}`),
      icon: screen.icon,
      keywords: [...bothNames('items', screen.labelKey), ...bothNames('groups', groupKey)],
      pinned: pinned.includes(screen.id) ? pinned.indexOf(screen.id) : undefined,
    })),
  );
  const openScreen = (id: string) => {
    const screen = screens.find((x) => x.id === id);
    if (screen) router.push(screen.href);
  };
  const switchModule = (id: string) => {
    rememberModule(id);
    const target = modules.find((m) => m.id === id)?.sections[0]?.screens[0];
    router.push(target?.href ?? '/');
  };

  const sidebar = (narrow: boolean, collapsible: boolean) => (
    <Sidebar
      logo={<Logo tone="white" height={28} product={tc('product')} priority />}
      mark={<Logo markOnly height={28} priority />}
      switcher={
        <ModuleSwitcher
          modules={[
            { id: HOME_MODULE, name: t('items.home'), icon: LayoutDashboard },
            ...modules.map((m) => ({ id: m.id, name: t(`groups.${m.labelKey}`), icon: m.icon })),
          ]}
          activeId={currentModule?.id ?? HOME_MODULE}
          onSelect={switchModule}
          label={t('switchModule')}
          dir={dir}
        />
      }
      groups={groups}
      activeId={activeScreen?.id}
      label={t('modules')}
      pins={{
        ids: new Set(pinned),
        onToggle: togglePin,
        label: (item, isPinned) => t(isPinned ? 'unpin' : 'pin', { name: item.label }),
      }}
      collapse={
        collapsible
          ? {
              collapsed: narrow,
              onToggle: toggleCollapsed,
              labels: { collapse: t('collapseSidebar'), expand: t('expandSidebar') },
            }
          : undefined
      }
    />
  );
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
        sidebar={sidebar(collapsed, true)}
        drawerSidebar={sidebar(false, false)}
        collapsed={collapsed}
        closeKey={pathname}
        topBar={
          <TopBar
            start={
              current ? (
                <>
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
                  <CommandPalette
                    items={paletteItems}
                    onSelect={openScreen}
                    labels={{
                      open: t('search'),
                      title: t('searchTitle'),
                      placeholder: t('searchPlaceholder'),
                      empty: t('searchEmpty'),
                      close: tc('close'),
                      favorites: t('favorites'),
                    }}
                  />
                </>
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
        (COMPANY_ONLY.some((p) => pathname.startsWith(p)) ||
          !GROUP_PAGES.some((p) => (p === '/' ? pathname === '/' : pathname.startsWith(p)))) ? (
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
