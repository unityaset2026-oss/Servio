import { cn } from "@/lib/utils/cn";

type SkeletonProps = {
  className?: string;
};

export function Skeleton({ className }: SkeletonProps) {
  return (
    <div
      className={cn(
        "animate-pulse rounded-[28px] bg-[rgba(162,76,44,0.06)]",
        className,
      )}
    />
  );
}
