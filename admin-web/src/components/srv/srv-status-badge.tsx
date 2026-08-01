import { cn } from "@/lib/utils/cn";

type SrvStatusBadgeProps = {
  status: string;
  children?: React.ReactNode;
};

const srvStatusConfig: Record<string, { label: string; className: string }> = {
  approved: {
    label: "Onaylandi",
    className:
      "bg-[rgba(51,107,79,0.12)] text-[var(--color-success)]",
  },
  pending: {
    label: "Beklemede",
    className:
      "bg-[rgba(138,97,22,0.12)] text-[var(--color-warning)]",
  },
  under_review: {
    label: "Incelemede",
    className:
      "bg-[rgba(162,76,44,0.12)] text-[var(--color-brand-strong)]",
  },
  cancelled: {
    label: "Iptal",
    className:
      "bg-[rgba(143,45,36,0.12)] text-[var(--color-danger)]",
  },
  refunded: {
    label: "Iade Edildi",
    className:
      "bg-[rgba(99,99,102,0.12)] text-[var(--color-copy)]",
  },
  active: {
    label: "Aktif",
    className:
      "bg-[rgba(51,107,79,0.12)] text-[var(--color-success)]",
  },
  draft: {
    label: "Taslak",
    className:
      "bg-[rgba(99,99,102,0.12)] text-[var(--color-copy)]",
  },
  pending_review: {
    label: "Onay Bekliyor",
    className:
      "bg-[rgba(138,97,22,0.12)] text-[var(--color-warning)]",
  },
  rejected: {
    label: "Reddedildi",
    className:
      "bg-[rgba(143,45,36,0.12)] text-[var(--color-danger)]",
  },
  paused: {
    label: "Duraklatildi",
    className:
      "bg-[rgba(138,97,22,0.12)] text-[var(--color-warning)]",
  },
  expired: {
    label: "Suresi Doldu",
    className:
      "bg-[rgba(99,99,102,0.12)] text-[var(--color-copy)]",
  },
  removed: {
    label: "Kaldirildi",
    className:
      "bg-[rgba(143,45,36,0.12)] text-[var(--color-danger)]",
  },
};

export function SrvStatusBadge({ status, children }: SrvStatusBadgeProps) {
  const config = srvStatusConfig[status] || {
    label: status,
    className:
      "bg-[rgba(99,99,102,0.12)] text-[var(--color-copy)]",
  };

  return (
    <span
      className={cn(
        "inline-flex rounded-full px-3 py-1 text-xs font-medium tracking-[0.18em] uppercase",
        config.className,
      )}
    >
      {children ?? config.label}
    </span>
  );
}

export function srvStatusLabel(status: string): string {
  return srvStatusConfig[status]?.label ?? status;
}
