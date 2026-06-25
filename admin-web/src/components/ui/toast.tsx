"use client";

import {
  createContext,
  useCallback,
  useContext,
  useState,
  useEffect,
  type ReactNode,
} from "react";

type ToastType = "success" | "error" | "info";

type ToastItem = {
  id: string;
  message: string;
  type: ToastType;
  leaving: boolean;
};

type ToastContextValue = {
  toast: (message: string, type?: ToastType) => void;
};

const ToastContext = createContext<ToastContextValue | null>(null);

export function useToast() {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error("useToast must be used within ToastProvider");
  return ctx;
}

const config: Record<ToastType, { icon: ReactNode; border: string; bg: string }> = {
  success: {
    border: "border-[var(--color-success)]",
    bg: "bg-[rgba(51,107,79,0.06)]",
    icon: (
      <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-success)]">
        <circle cx="8" cy="8" r="6" stroke="currentColor" strokeWidth="1.3" />
        <path d="M5 8l2 2 4-4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      </svg>
    ),
  },
  error: {
    border: "border-[var(--color-danger)]",
    bg: "bg-[rgba(143,45,36,0.06)]",
    icon: (
      <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-danger)]">
        <circle cx="8" cy="8" r="6" stroke="currentColor" strokeWidth="1.3" />
        <path d="M5.5 5.5l5 5M10.5 5.5l-5 5" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
      </svg>
    ),
  },
  info: {
    border: "border-[var(--color-brand)]",
    bg: "bg-[rgba(162,76,44,0.06)]",
    icon: (
      <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-brand)]">
        <circle cx="8" cy="8" r="6" stroke="currentColor" strokeWidth="1.3" />
        <path d="M8 8v3M8 5.5v.01" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
      </svg>
    ),
  },
};

function ToastCard({ item, onDismiss }: { item: ToastItem; onDismiss: () => void }) {
  const { border, bg, icon } = config[item.type];
  const [show, setShow] = useState(false);

  useEffect(() => {
    requestAnimationFrame(() => setShow(true));
  }, []);

  return (
    <div
      role="alert"
      className={`flex items-start gap-3 rounded-2xl border ${border} ${bg} p-4 shadow-lg backdrop-blur transition-all duration-300 ${
        show && !item.leaving
          ? "translate-x-0 opacity-100"
          : "translate-x-4 opacity-0"
      }`}
    >
      <div className="mt-0.5 shrink-0">{icon}</div>
      <p className="flex-1 text-sm font-medium leading-5 text-[var(--color-ink)]">
        {item.message}
      </p>
      <button
        type="button"
        onClick={onDismiss}
        className="shrink-0 rounded-full p-0.5 text-[var(--color-copy)] transition hover:text-[var(--color-ink)]"
      >
        <svg width="14" height="14" viewBox="0 0 16 16" fill="none">
          <path d="M4 4l8 8M12 4l-8 8" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
        </svg>
      </button>
    </div>
  );
}

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    const timer = window.setTimeout(() => setMounted(true), 0);
    return () => window.clearTimeout(timer);
  }, []);

  const addToast = useCallback((message: string, type: ToastType = "info") => {
    const id = Math.random().toString(36).slice(2);
    setToasts((prev) => [...prev.slice(-4), { id, message, type, leaving: false }]);
    setTimeout(() => {
      setToasts((prev) =>
        prev.map((t) => (t.id === id ? { ...t, leaving: true } : t)),
      );
      setTimeout(() => {
        setToasts((prev) => prev.filter((t) => t.id !== id));
      }, 300);
    }, 4000);
  }, []);

  const dismiss = useCallback((id: string) => {
    setToasts((prev) =>
      prev.map((t) => (t.id === id ? { ...t, leaving: true } : t)),
    );
    setTimeout(() => {
      setToasts((prev) => prev.filter((t) => t.id !== id));
    }, 300);
  }, []);

  return (
    <ToastContext.Provider value={{ toast: addToast }}>
      {children}
      {mounted ? (
        <div
          data-toast-container
          className="pointer-events-none fixed bottom-6 right-6 z-50 flex flex-col gap-2"
        >
          {toasts.map((item) => (
            <div key={item.id} className="pointer-events-auto">
              <ToastCard item={item} onDismiss={() => dismiss(item.id)} />
            </div>
          ))}
        </div>
      ) : null}
    </ToastContext.Provider>
  );
}
