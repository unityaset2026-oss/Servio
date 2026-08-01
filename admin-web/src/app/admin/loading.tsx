import { Skeleton } from "@/components/ui/skeleton";

export default function AdminLoading() {
  return (
    <div className="space-y-4">
      {/* Page header skeleton */}
      <div className="rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] p-6 md:p-8">
        <Skeleton className="mb-2 h-7 w-64" />
        <Skeleton className="h-4 w-96" />
      </div>

      {/* Stat cards skeleton */}
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {Array.from({ length: 4 }).map((_, i) => (
          <div
            key={i}
            className="rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] p-5"
          >
            <Skeleton className="mb-3 h-3 w-24" />
            <Skeleton className="h-8 w-16" />
          </div>
        ))}
      </div>

      {/* Table skeleton */}
      <div className="rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel)] p-4 md:p-5">
        <Skeleton className="mb-4 h-6 w-40" />
        <Skeleton className="mb-2 h-4 w-72" />
        <div className="mt-6 space-y-3">
          {Array.from({ length: 5 }).map((_, i) => (
            <Skeleton key={i} className="h-12 w-full" />
          ))}
        </div>
      </div>
    </div>
  );
}
