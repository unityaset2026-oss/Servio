"use client";

import { useEffect, useRef } from "react";
import { cn } from "@/lib/utils/cn";

type DetailDrawerProps = {
  open: boolean;
  onClose: () => void;
  title: string;
  children: React.ReactNode;
  footer?: React.ReactNode;
};

export function DetailDrawer({ open, onClose, title, children, footer }: DetailDrawerProps) {
  const overlayRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (open) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = "";
    }
    return () => {
      document.body.style.overflow = "";
    };
  }, [open]);

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === "Escape" && open) {
        onClose();
      }
    }
    document.addEventListener("keydown", handleKeyDown);
    return () => document.removeEventListener("keydown", handleKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  return (
    <div className="fixed inset-0 z-50 flex justify-end">
      {/* Overlay */}
      <div
        ref={overlayRef}
        className="absolute inset-0 bg-[rgba(29,22,15,0.3)] backdrop-blur-sm"
        onClick={onClose}
      />
      {/* Drawer */}
      <div
        className={cn(
          "relative z-10 flex h-full w-full max-w-lg flex-col border-l border-[var(--color-line)] bg-[var(--color-panel-strong)] shadow-[var(--shadow-panel)] animate-in slide-in-from-right",
        )}
      >
        {/* Header */}
        <div className="flex items-center justify-between border-b border-[var(--color-line)] px-6 py-5">
          <h2 className="text-lg font-semibold tracking-tight text-[var(--color-ink)]">
            {title}
          </h2>
          <button
            onClick={onClose}
            className="flex h-8 w-8 items-center justify-center rounded-full text-[var(--color-copy)] transition hover:bg-[rgba(162,76,44,0.08)] hover:text-[var(--color-ink)]"
          >
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M4 4L12 12M12 4L4 12" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
            </svg>
          </button>
        </div>
        {/* Body */}
        <div className="flex-1 overflow-y-auto px-6 py-5">
          {children}
        </div>
        {/* Footer */}
        {footer && (
          <div className="border-t border-[var(--color-line)] px-6 py-4">
            {footer}
          </div>
        )}
      </div>
    </div>
  );
}
