import { Slot } from '@radix-ui/react-slot';
import { cva, type VariantProps } from 'class-variance-authority';
import * as React from 'react';
import { cn } from '../utils';

export const buttonVariants = cva(
  'inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-control font-semibold transition-colors duration-fast ease-standard focus-visible:outline-none focus-visible:shadow-focus disabled:pointer-events-none disabled:opacity-50 [&_svg]:size-4 [&_svg]:shrink-0',
  {
    variants: {
      variant: {
        /** Pill in Ocean (ADR-0010): the one main action of an area; put an icon before the verb. */
        primary: 'rounded-pill bg-primary text-primary-fg hover:bg-primary-hover',
        /** Tinted Ocean: the common secondary action. */
        soft: 'rounded-pill bg-primary-tint text-primary-strong hover:bg-hover hover:shadow-card',
        /** Next best action: Gold with Navy text, at most one per page or sheet. */
        next: 'rounded-pill bg-brand-gold text-on-gold hover:opacity-90',
        /** Text with an icon, for tertiary actions in rows. */
        quiet: 'rounded-pill text-primary-strong hover:bg-primary-tint',
        secondary: 'border border-line-control bg-card text-ink hover:border-primary hover:bg-hover',
        ghost: 'text-ink-2 hover:bg-hover hover:text-ink',
        link: 'h-auto px-0 text-link underline-offset-4 hover:text-link-hover hover:underline',
        danger: 'bg-danger-solid text-danger-fg hover:opacity-90',
        /** Alias of `next`, kept for existing screens. */
        accent: 'rounded-pill bg-brand-gold text-on-gold hover:opacity-90',
      },
      size: {
        sm: 'h-8 px-3 text-sm',
        md: 'h-10 px-5 text-sm',
        lg: 'h-11 px-5 text-base',
        icon: 'size-10',
      },
    },
    defaultVariants: { variant: 'secondary', size: 'md' },
  },
);

export interface ButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    VariantProps<typeof buttonVariants> {
  asChild?: boolean;
}

/** Button (harvested from executive-intelligence). Icon-only buttons must have an `aria-label`. */
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant, size, asChild = false, type, ...props }, ref) => {
    const Comp = asChild ? Slot : 'button';
    return (
      <Comp
        ref={ref}
        className={cn(buttonVariants({ variant, size }), className)}
        type={asChild ? undefined : (type ?? 'button')}
        {...props}
      />
    );
  },
);
Button.displayName = 'Button';

export interface SplitCreateOption {
  key: string;
  label: string;
  onSelect: () => void;
}

/**
 * Split create (ADR-0010): one pill whose main part runs the most used choice and whose arrow opens the others.
 * The caller passes the options already translated, most used first.
 */
export function SplitCreateButton({
  options,
  menuLabel,
  className,
}: {
  options: SplitCreateOption[];
  /** Accessible name of the arrow, already translated. */
  menuLabel: string;
  className?: string;
}) {
  const [open, setOpen] = React.useState(false);
  const first = options[0];
  if (!first) return null;
  return (
    <div className={cn('relative inline-flex', className)}>
      <button
        type="button"
        className={cn(buttonVariants({ variant: 'primary' }), 'rounded-e-none')}
        onClick={first.onSelect}
      >
        {first.label}
      </button>
      <button
        type="button"
        aria-label={menuLabel}
        aria-haspopup="menu"
        aria-expanded={open}
        className={cn(
          buttonVariants({ variant: 'primary' }),
          'rounded-s-none border-s border-primary-fg/30 px-3',
        )}
        onClick={() => setOpen((o) => !o)}
      >
        <svg viewBox="0 0 16 16" aria-hidden="true" className="size-3 fill-current">
          <path d="M3 6l5 5 5-5z" />
        </svg>
      </button>
      {open ? (
        <ul
          role="menu"
          className="absolute end-0 top-full z-20 mt-1 min-w-48 rounded-card border border-line bg-card p-1 shadow-card"
        >
          {options.map((o) => (
            <li key={o.key} role="none">
              <button
                type="button"
                role="menuitem"
                className="w-full rounded-control px-3 py-2 text-start text-sm text-ink hover:bg-hover focus-visible:outline-none focus-visible:shadow-focus"
                onClick={() => {
                  setOpen(false);
                  o.onSelect();
                }}
              >
                {o.label}
              </button>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}
