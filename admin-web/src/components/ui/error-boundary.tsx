"use client";

import { Component, type ErrorInfo, type ReactNode } from "react";

type ErrorBoundaryProps = {
  children: ReactNode;
  fallback?: ReactNode;
};

type ErrorBoundaryState = {
  hasError: boolean;
  error: Error | null;
};

export class ErrorBoundary extends Component<ErrorBoundaryProps, ErrorBoundaryState> {
  constructor(props: ErrorBoundaryProps) {
    super(props);
    this.state = { hasError: false, error: null };
  }

  static getDerivedStateFromError(error: Error): ErrorBoundaryState {
    return { hasError: true, error };
  }

  componentDidCatch(error: Error, info: ErrorInfo) {
    console.error("ErrorBoundary caught:", error, info);
  }

  render() {
    if (this.state.hasError) {
      if (this.props.fallback) {
        return this.props.fallback;
      }

      return (
        <div className="flex flex-col items-center justify-center rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] px-4 py-16 text-center">
          <div className="mb-4 rounded-full bg-[rgba(143,45,36,0.08)] p-3">
            <svg
              width="24"
              height="24"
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
          <h3 className="text-lg font-semibold tracking-tight text-[var(--color-ink)]">
            Bilesen yuklenemedi
          </h3>
          <p className="mt-2 max-w-sm text-sm leading-6 text-[var(--color-copy)]">
            Bu bolum yuklenirken bir hata olustu. Sayfayi yenilemeyi deneyin.
          </p>
          <button
            type="button"
            onClick={() => this.setState({ hasError: false, error: null })}
            className="mt-4 inline-flex rounded-full border border-[var(--color-line)] px-5 py-2 text-sm font-medium transition hover:border-[var(--color-brand)] hover:text-[var(--color-brand)]"
          >
            Tekrar Dene
          </button>
        </div>
      );
    }

    return this.props.children;
  }
}
