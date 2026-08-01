import { cn } from "@/lib/utils/cn";

type TrendDirection = "up" | "down";

type StatCardProps = {
  label: string;
  value: string;
  trend?: {
    value: string;
    direction: TrendDirection;
  };
  icon?: React.ReactNode;
  className?: string;
};

export function StatCard({ label, value, trend, icon, className }: StatCardProps) {
  return (
    <div className={cn("rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] p-6 shadow-[var(--shadow-panel)]", className)}>
      <div className="flex items-center justify-between">
        <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
          {label}
        </div>
        {icon && (
          <div className="flex h-8 w-8 items-center justify-center rounded-sm bg-[rgba(214,228,249,0.2)]">
            {icon}
          </div>
        )}
      </div>
      <div className="mt-3 text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
        {value}
      </div>
      {trend && (
        <div
          className={cn(
            "mt-1.5 text-[11px] font-medium",
            trend.direction === "up" ? "text-[var(--color-success)]" : "text-[var(--color-danger)]",
          )}
        >
          {trend.direction === "up" ? "↑" : "↓"} {trend.value}
        </div>
      )}
    </div>
  );
}
