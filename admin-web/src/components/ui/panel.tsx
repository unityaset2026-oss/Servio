import { cn } from "@/lib/utils/cn";

type PanelProps = {
  children: React.ReactNode;
  className?: string;
};

export function Panel({ children, className }: PanelProps) {
  return (
    <section
      className={cn(
        "rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] shadow-[var(--shadow-panel)] backdrop-blur-sm",
        className,
      )}
    >
      {children}
    </section>
  );
}
