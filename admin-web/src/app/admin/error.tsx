"use client";

import { useEffect } from "react";

type ErrorPageProps = {
  error: Error & { digest?: string };
  reset: () => void;
};

export default function AdminError({ error, reset }: ErrorPageProps) {
  useEffect(() => {
    console.error("Admin page error:", error);
  }, [error]);

  return (
    <div className="flex flex-col items-center justify-center px-4 py-24 text-center">
      <div className="mb-6 rounded-full bg-[rgba(143,45,36,0.08)] p-4">
        <svg
          width="32"
          height="32"
          viewBox="0 0 16 16"
          fill="none"
          className="text-[var(--color-danger)]"
        >
          <circle cx="8" cy="8" r="6" stroke="currentColor" strokeWidth="1.5" />
          <path
            d="M8 5v3M8 11h.01"
            stroke="currentColor"
            strokeWidth="1.5"
            strokeLinecap="round"
          />
        </svg>
      </div>
      <h2 className="text-xl font-semibold tracking-tight text-[var(--color-ink)]">
        Bir hata olustu
      </h2>
      <p className="mt-2 max-w-md text-sm leading-6 text-[var(--color-copy)]">
        Sayfa yuklenirken beklenmeyen bir sorun olustu. Lutfen tekrar deneyin.
      </p>
      <button
        type="button"
        onClick={reset}
        className="mt-6 inline-flex rounded-full bg-[var(--color-brand)] px-6 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]"
      >
        Tekrar Dene
      </button>
    </div>
  );
}
