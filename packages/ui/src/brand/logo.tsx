import Image from 'next/image';
import logoWhite from '../../brand/algonova-logo-white.png';
import logoColour from '../../brand/algonova-logo.png';
import mark from '../../brand/algonova-mark.png';
import { cn } from '../utils';

/** The company name is a proper noun, written the same in both languages. */
export const BRAND_NAME = 'Algonova';

/**
 * Algonova logo. Assets are bundled from `packages/ui/brand` (harvested from NextComply).
 * - `tone="auto"` (default): colour logo in light mode, white logo in dark mode.
 * - `tone="white"`: for dark surfaces in either mode (the navy sidebar).
 * - `markOnly`: the "A" mark without the wordmark.
 * - `product`: product name shown next to the logo, e.g. "ERP".
 */
export function Logo({
  tone = 'auto',
  markOnly = false,
  product,
  height = 32,
  priority = false,
  className,
}: {
  tone?: 'auto' | 'colour' | 'white';
  markOnly?: boolean;
  product?: string;
  height?: number;
  priority?: boolean;
  className?: string;
}) {
  if (markOnly) {
    return (
      <Image
        src={mark}
        alt={BRAND_NAME}
        height={height}
        width={height}
        priority={priority}
        className={cn('block', className)}
      />
    );
  }
  const width = Math.round((height * logoColour.width) / logoColour.height);
  const img = (src: typeof logoColour, extra?: string) => (
    <Image
      src={src}
      alt={BRAND_NAME}
      width={width}
      height={height}
      priority={priority}
      className={cn('block h-auto', extra)}
    />
  );
  return (
    <span className={cn('inline-flex items-center gap-3', className)}>
      {tone === 'auto' ? (
        <>
          {img(logoColour, 'dark:hidden')}
          {img(logoWhite, 'hidden dark:block')}
        </>
      ) : (
        img(tone === 'white' ? logoWhite : logoColour)
      )}
      {product ? (
        <span
          className={cn(
            'product-label border-s ps-3',
            tone === 'white' ? 'border-sidebar-muted text-sidebar-fg' : 'border-line',
          )}
        >
          {product}
        </span>
      ) : null}
    </span>
  );
}
