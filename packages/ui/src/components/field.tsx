import * as React from 'react';
import { cn } from '../utils';
import { Label } from './label';

/**
 * A labelled form field: label, control, optional hint and error. Pass the control as the only child; the
 * `id` links the label and the hint/error (aria-describedby) to it.
 */
export function Field({
  id,
  label,
  hint,
  error,
  required,
  requiredLabel,
  className,
  children,
}: {
  id: string;
  label: string;
  hint?: string;
  error?: string;
  required?: boolean;
  /** Screen-reader text for the required marker, e.g. "required". */
  requiredLabel?: string;
  className?: string;
  children: React.ReactElement<{ id?: string; 'aria-describedby'?: string; 'aria-invalid'?: boolean }>;
}) {
  const describedBy = error ? `${id}-error` : hint ? `${id}-hint` : undefined;
  return (
    <div className={cn('flex flex-col gap-1.5', className)}>
      <Label htmlFor={id}>
        {label}
        {required ? (
          <span className="ms-0.5 text-danger" aria-hidden={requiredLabel ? undefined : true}>
            {'*'}
            {requiredLabel ? <span className="sr-only">{requiredLabel}</span> : null}
          </span>
        ) : null}
      </Label>
      {React.cloneElement(children, {
        id,
        'aria-describedby': describedBy,
        'aria-invalid': error ? true : undefined,
      })}
      {error ? (
        <p id={`${id}-error`} className="text-xs font-medium text-danger">
          {error}
        </p>
      ) : hint ? (
        <p id={`${id}-hint`} className="text-xs text-ink-muted">
          {hint}
        </p>
      ) : null}
    </div>
  );
}
