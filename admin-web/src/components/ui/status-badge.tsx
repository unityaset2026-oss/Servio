import { cn } from "@/lib/utils/cn";

type StatusBadgeProps = {
  tone: "pending" | "approved" | "revision" | "danger";
  children: React.ReactNode;
};

const toneClasses = {
  pending: "bg-[rgba(138,97,22,0.12)] text-[var(--color-warning)]",
  approved: "bg-[rgba(51,107,79,0.12)] text-[var(--color-success)]",
  revision: "bg-[rgba(162,76,44,0.12)] text-[var(--color-brand-strong)]",
  danger: "bg-[rgba(143,45,36,0.12)] text-[var(--color-danger)]",
};

export function StatusBadge({ tone, children }: StatusBadgeProps) {
  return (
    <span
      className={cn(
        "inline-flex rounded-full px-3 py-1 text-xs font-medium tracking-[0.18em] uppercase",
        toneClasses[tone],
      )}
    >
      {children}
    </span>
  );
}
