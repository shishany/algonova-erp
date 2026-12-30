import type { ScreenRef } from '@algonova/ui';
import {
  Boxes,
  ArrowLeftRight,
  Gavel,
  Scale,
  Briefcase,
  IdCard,
  UserCog,
  FileClock,
  CalendarCheck,
  CheckSquare,
  ClipboardList,
  FileBarChart,
  PiggyBank,
  ShieldCheck,
  Wallet,
  Banknote,
  FileSignature,
  Gauge,
  FileCheck2,
  GitBranch,
  Handshake,
  Inbox,
  Layers,
  Link2,
  Landmark,
  Palette,
  Printer,
  LayoutDashboard,
  ListChecks,
  ListTodo,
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
            id: 'bills',
            labelKey: 'bills',
            href: '/bills',
            icon: ReceiptText,
            permissions: ['ap.bill.view'],
          },
          {
            id: 'payments',
            labelKey: 'payments',
            href: '/payments',
            icon: Banknote,
            permissions: ['ap.payment.view'],
          },
          {
            id: 'cheques',
            labelKey: 'cheques',
            href: '/cheques',
            icon: FileCheck2,
            permissions: ['bank.issued_cheque.view'],
          },
          {
            id: 'guarantees',
            labelKey: 'guarantees',
            href: '/guarantees',
            icon: ShieldCheck,
            permissions: ['bank.guarantee.view'],
          },
          {
            id: 'custody',
            labelKey: 'custody',
            href: '/custody',
            icon: Wallet,
            permissions: ['ap.custody_account.view'],
          },
          {
            id: 'claims',
            labelKey: 'claims',
            href: '/claims',
            icon: ClipboardList,
            permissions: ['ap.claim.view'],
          },
          {
            id: 'credit',
            labelKey: 'credit',
            href: '/credit',
            icon: Scale,
            permissions: ['credit.check.view'],
          },
          {
            id: 'collections',
            labelKey: 'collections',
            href: '/collections',
            icon: Gavel,
            permissions: ['collections.account.view'],
          },
          {
            id: 'revaluation',
            labelKey: 'revaluation',
            href: '/revaluation',
            icon: ArrowLeftRight,
            permissions: ['ledger.revaluation.view'],
          },
          {
            id: 'budgets',
            labelKey: 'budgets',
            href: '/budgets',
            icon: PiggyBank,
            permissions: ['budget.version.view'],
          },
          {
            id: 'assets',
            labelKey: 'assets',
            href: '/assets',
            icon: Boxes,
            permissions: ['assets.asset.view'],
          },
          {
            id: 'statements',
            labelKey: 'statements',
            href: '/statements',
            icon: FileBarChart,
            permissions: ['statements.run.execute'],
          },
          {
            id: 'close',
            labelKey: 'close',
            href: '/close',
            icon: CalendarCheck,
            permissions: ['statements.checklist.view'],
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
  {
    id: 'reporting',
    labelKey: 'reporting',
    icon: Printer,
    sections: [
      {
        id: 'reporting',
        labelKey: 'reporting',
        screens: [
          {
            id: 'print-templates',
            labelKey: 'printTemplates',
            href: '/reporting/templates',
            icon: Printer,
            permissions: ['reporting.template.view'],
          },
          {
            id: 'brand-profiles',
            labelKey: 'brandProfiles',
            href: '/reporting/brand',
            icon: Palette,
            permissions: ['reporting.brand_profile.view'],
          },
        ],
      },
    ],
  },
  {
    id: 'people',
    labelKey: 'people',
    icon: Users,
    sections: [
      {
        id: 'people',
        labelKey: 'people',
        screens: [
          {
            id: 'people-overview',
            labelKey: 'peopleOverview',
            href: '/people',
            icon: Gauge,
            permissions: ['hr.employee.view', 'hr.employee.view_team'],
          },
          {
            id: 'employees',
            labelKey: 'employees',
            href: '/employees',
            icon: UserCog,
            permissions: ['hr.employee.view', 'hr.employee.view_team'],
          },
          {
            id: 'contract-changes',
            labelKey: 'contractChanges',
            href: '/contract-changes',
            icon: FileClock,
            permissions: ['hr.contract.view'],
          },
          {
            id: 'employee-documents',
            labelKey: 'employeeDocuments',
            href: '/employee-documents',
            icon: IdCard,
            permissions: ['hr.document.view'],
          },
          {
            id: 'positions',
            labelKey: 'positions',
            href: '/positions',
            icon: Briefcase,
            permissions: ['hr.position.view'],
          },
          {
            id: 'cases',
            labelKey: 'joiningLeaving',
            href: '/cases',
            icon: ClipboardList,
            permissions: ['hr.case.view'],
          },
          {
            id: 'my-items',
            labelKey: 'myItems',
            href: '/my-items',
            icon: ListChecks,
            permissions: ['hr.case_item.complete', 'hr.case.view'],
          },
          {
            id: 'checklists',
            labelKey: 'checklists',
            href: '/checklists',
            icon: ListTodo,
            permissions: ['hr.checklist.view'],
          },
        ],
      },
    ],
  },
];

const ALL_SCREENS = [...COMMON_SECTIONS, ...MODULES.flatMap((m) => m.sections)].flatMap((s) => s.screens);

/** Every permission the registry asks about: the layout resolves which of them the person holds. */
export const SCREEN_PERMISSIONS = [...new Set(ALL_SCREENS.flatMap((s) => s.permissions ?? []))];
