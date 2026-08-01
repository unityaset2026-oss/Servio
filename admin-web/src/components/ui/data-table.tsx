import { type ReactNode } from "react";
import { cn } from "@/lib/utils/cn";
import { EmptyState } from "@/components/ui/empty-state";

export type Column<T> = {
  key: string;
  header: string;
  className?: string;
  render: (row: T) => React.ReactNode;
};

type EmptyStateConfig = {
  icon?: ReactNode;
  title: string;
  description?: string;
  action?: {
    label: string;
    onClick: () => void;
  };
};

type DataTableProps<T> = {
  columns: Column<T>[];
  rows: T[];
  getRowKey: (row: T) => string;
  onRowClick?: (row: T) => void;
  emptyMessage?: string;
  emptyState?: EmptyStateConfig;
  className?: string;
  pagination?: ReactNode;
};

export function DataTable<T>({
  columns,
  rows,
  getRowKey,
  onRowClick,
  emptyMessage = "Goruntulenecek veri yok.",
  emptyState,
  className,
  pagination,
}: DataTableProps<T>) {
  if (rows.length === 0) {
    if (emptyState) {
      return (
        <EmptyState
          icon={emptyState.icon}
          title={emptyState.title}
          description={emptyState.description}
          action={emptyState.action}
        />
      );
    }

    return (
      <div className="px-4 py-12 text-center text-sm text-[var(--color-copy)]">
        {emptyMessage}
      </div>
    );
  }

  const clickableRowClass = onRowClick
    ? "border-b border-[var(--color-line)] transition-colors cursor-pointer select-none hover:bg-[rgba(162,76,44,0.04)] [&_td]:cursor-pointer"
    : "border-b border-[var(--color-line)] transition-colors";

  return (
    <div className={cn("overflow-x-auto", className)}>
      <table className="w-full">
        <thead>
          <tr className="border-b border-[var(--color-line)]">
            {columns.map((col) => (
              <th
                key={col.key}
                className={cn(
                  "px-4 py-3 text-left text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]",
                  col.className,
                )}
              >
                {col.header}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row) => (
            <tr
              key={getRowKey(row)}
              onClick={() => onRowClick?.(row)}
              className={clickableRowClass}
            >
              {columns.map((col) => (
                <td
                  key={col.key}
                  className={cn("px-4 py-3 text-sm text-[var(--color-ink)]", col.className)}
                >
                  {col.render(row)}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
      {pagination && <div className="mt-2">{pagination}</div>}
    </div>
  );
}
