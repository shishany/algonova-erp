'use client';
import { type Locale } from '@algonova/i18n/config';
import { formatHijri } from '@algonova/i18n/format';
import * as React from 'react';
import { cn } from '../utils';
import { controlClass } from './input';

export interface DatePickerProps
  extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'type' | 'value' | 'onChange'> {
  /** Calendar date as `YYYY-MM-DD` (Gregorian). Empty string when no date is chosen. */
  value: string;
  onValueChange: (value: string) => void;
  locale: Locale;
  /** Show the Hijri (Umm al-Qura) form of the chosen date under the field. */
  showHijri?: boolean;
  /** Prefix for the Hijri line, e.g. "Hijri" / "هجري". */
  hijriLabel?: string;
}

/**
 * Date picker: Gregorian entry through the browser's native, accessible calendar (it follows the page language),
 * with an optional Hijri display. Dates are stored as Gregorian `YYYY-MM-DD` business dates (Riyadh).
 */
export const DatePicker = React.forwardRef<HTMLInputElement, DatePickerProps>(
  (
    {
      value,
      onValueChange,
      locale,
      showHijri,
      hijriLabel,
      className,
      id,
      'aria-describedby': describedBy,
      ...props
    },
    ref,
  ) => {
    const hijriId = id ? `${id}-hijri` : undefined;
    return (
      <div className="flex flex-col gap-1">
        <input
          ref={ref}
          id={id}
          type="date"
          lang={locale}
          value={value}
          onChange={(e) => onValueChange(e.target.value)}
          aria-describedby={
            [describedBy, showHijri && value ? hijriId : undefined].filter(Boolean).join(' ') || undefined
          }
          className={cn(controlClass, 'h-10 font-latin tabular-nums', className)}
          {...props}
        />
        {showHijri && value ? (
          <p id={hijriId} className="text-xs text-ink-muted">
            {hijriLabel ? `${hijriLabel}: ` : null}
            {formatHijri(value, { locale })}
          </p>
        ) : null}
      </div>
    );
  },
);
DatePicker.displayName = 'DatePicker';
