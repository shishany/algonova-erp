import type { ScreenRef } from '@algonova/ui';
import {
  CheckSquare,
  FileSignature,
  Gauge,
  FileCheck2,
  GitBranch,
  Handshake,
  Inbox,
  Layers,
  Link2,
  Landmark,
  LayoutDashboard,
  ListChecks,
  ReceiptText,
  Scissors,
  ShoppingCart,
  Users,
  type LucideIcon,
} from 'lucide-react';

/**
 * The module registry (core/navigation-shell.md §4). A new module adds one entry to MODULES; it never adds to
 * another module's section. Screen ids are stored as favorites: never rename or reuse one.
 */
export interface Screen extends ScreenRef {
  /** Key under `shell.items` in the message catalogues. */
  labelKey: string;
  icon: LucideIcon;
}

export interface Section {
  id: string;
  /** Key under `shell.groups`. */
  labelKey: string;
  screens: Screen[];
}

export interface Module {
  id: string;
  /** Key under `shell.groups`. */
  labelKey: string;
  icon: LucideIcon;
  sections: Section[];
}

/** The switcher entry that shows the cross-module sections only. */
export const HOME_MODULE = 'home';

/** On top of every module's sidebar (ADR-0011). */
export const COMMON_SECTIONS: Section[] = [
  {
    id: 'home',
    labelKey: 'home',
    screens: [{ id: 'home', labelKey: 'home', href: '/', icon: LayoutDashboard }],
  },
  {
    id: 'work',
    labelKey: 'work',
    screens: [
      {
        id: 'approvals',
        labelKey: 'approvals',
        href: '/approvals',
        icon: CheckSquare,
        permissions: ['workflow.task.view'],
      },
      { id: 'deals', labelKey: 'deals', href: '/deals', icon: Handshake, permissions: ['crm.deal.view'] },
      {
        id: 'agreements',
        labelKey: 'agreements',
        href: '/agreements',
        icon: FileSignature,
        permissions: ['agreements.agreement.view'],
      },
      {
        id: 'requests',
        labelKey: 'requests',
        href: '/requests',
        icon: Inbox,
        permissions: ['work.request.view'],
      },
      { id: 'jobs', labelKey: 'jobs', href: '/jobs', icon: ListChecks, permissions: ['work.job.view'] },
      {
        id: 'purchasing',
        labelKey: 'purchasing',
        href: '/purchase-requests',
        icon: ShoppingCart,
        permissions: ['sample.purchase_request.view'],
      },
    ],
  },
  {
    id: 'organisation',
    labelKey: 'organisation',
    screens: [
      {
        id: 'parties',
        labelKey: 'parties',
        href: '/parties',
        icon: Users,
        permissions: ['masterdata.party.view'],
      },
      {
        id: 'branches',
        labelKey: 'branches',
        href: '/branches',
        icon: GitBranch,
        permissions: ['core.branch.view'],
      },
    ],
  },
];

export const MODULES: Module[] = [
  {
    id: 'finance',
    labelKey: 'finance',
    icon: Landmark,
    sections: [
      {
        id: 'finance',
        labelKey: 'finance',
        screens: [
          {
            id: 'finance-overview',
            labelKey: 'workspace',
            href: '/finance',
            icon: Gauge,
            permissions: ['ledger.entry.view', 'ar.invoice.view', 'consol.group.view'],
          },
          {
            id: 'invoices',
            labelKey: 'invoices',
            href: '/invoices',
            icon: ReceiptText,
            permissions: ['ar.invoice.view'],
          },
          {
            id: 'journal',
            labelKey: 'journal',
            href: '/journal',
            icon: ListChecks,
            permissions: ['ledger.entry.view'],
          },
          {
            id: 'intercompany',
            labelKey: 'intercompany',
            href: '/consolidation/intercompany',
            icon: Link2,
            permissions: ['consol.intercompany.view'],
          },
          {
            id: 'consol-versions',
            labelKey: 'consolVersions',
            href: '/consolidation/versions',
            icon: Layers,
            permissions: ['consol.run.execute'],
          },
          {
            id: 'consol-eliminations',
            labelKey: 'eliminations',
            href: '/consolidation/eliminations',
            icon: Scissors,
            permissions: ['consol.run.execute'],
          },
          {
            id: 'consol-partners',
            labelKey: 'partners',
            href: '/consolidation/partners',
            icon: FileCheck2,
            permissions: ['consol.partner_account.view'],
          },
        ],
      },
    ],
  },
];

const ALL_SCREENS = [...COMMON_SECTIONS, ...MODULES.flatMap((m) => m.sections)].flatMap((s) => s.screens);

/** Every permission the registry asks about: the layout resolves which of them the person holds. */
export const SCREEN_PERMISSIONS = [...new Set(ALL_SCREENS.flatMap((s) => s.permissions ?? []))];
