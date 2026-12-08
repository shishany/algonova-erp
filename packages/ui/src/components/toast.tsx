'use client';
import * as ToastPrimitive from '@radix-ui/react-toast';
import { Check, Info, X } from 'lucide-react';
import * as React from 'react';
import { cn } from '../utils';

/**
 * Toast (harvested from executive-intelligence). Wrap the app in <Toaster> and call `useToast().toast(...)`.
 * Messages come from the i18n catalogues.
 */
export interface ToastMessage {
  id: number;
  title: string;
  description?: string;
  tone?: 'success' | 'error' | 'info';
}

interface ToastContextValue {
  toast: (message: Omit<ToastMessage, 'id'>) => void;
}

const ToastContext = React.createContext<ToastContextValue | null>(null);

export function useToast(): ToastContextValue {
  const ctx = React.useContext(ToastContext);
  if (!ctx) throw new Error('useToast must be used inside <Toaster>');
  return ctx;
}

const toneIcon = { success: Check, error: X, info: Info } as const;
const toneClass = {
  success: 'bg-success-bg text-success',
  error: 'bg-danger-bg text-danger',
  info: 'bg-info-bg text-info',
};

export function Toaster({ children, closeLabel }: { children: React.ReactNode; closeLabel: string }) {
  const [items, setItems] = React.useState<ToastMessage[]>([]);
  const toast = React.useCallback((message: Omit<ToastMessage, 'id'>) => {
    setItems((prev) => [...prev, { ...message, id: Date.now() + Math.random() }]);
  }, []);
  const value = React.useMemo(() => ({ toast }), [toast]);

  return (
    <ToastContext.Provider value={value}>
      <ToastPrimitive.Provider swipeDirection="down" duration={6000}>
        {children}
        {items.map((item) => {
          const tone = item.tone ?? 'success';
          const Icon = toneIcon[tone];
          return (
            <ToastPrimitive.Root
              key={item.id}
              onOpenChange={(open) => {
                if (!open) setItems((prev) => prev.filter((i) => i.id !== item.id));
              }}
              className="flex items-center gap-3 rounded-control bg-toast px-4 py-3 text-toast-fg shadow-overlay"
            >
              <span
                className={cn('grid size-7 flex-none place-items-center rounded-pill', toneClass[tone])}
                aria-hidden="true"
              >
                <Icon className="size-4" />
              </span>
              <div className="flex-1 text-base">
                <ToastPrimitive.Title className="font-semibold">{item.title}</ToastPrimitive.Title>
                {item.description ? (
                  <ToastPrimitive.Description className="text-sm">
                    {item.description}
                  </ToastPrimitive.Description>
                ) : null}
              </div>
              <ToastPrimitive.Close
                aria-label={closeLabel}
                className="rounded-pill p-1 text-toast-fg hover:opacity-80"
              >
                <X className="size-4" aria-hidden="true" />
              </ToastPrimitive.Close>
            </ToastPrimitive.Root>
          );
        })}
        <ToastPrimitive.Viewport className="fixed bottom-6 end-6 z-[100] flex w-[min(28rem,calc(100vw-2rem))] flex-col gap-2 outline-none" />
      </ToastPrimitive.Provider>
    </ToastContext.Provider>
  );
}
