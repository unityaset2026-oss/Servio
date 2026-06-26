"use client";

import { usePathname } from "next/navigation";
import Link from "next/link";
import { cn } from "@/lib/utils/cn";

const tabs = [
  { href: "/admin/srv", label: "Tum Islemler" },
  { href: "/admin/srv/suspicious", label: "Supheli Islemler" },
  { href: "/admin/srv/wallets", label: "Cuzdanlar" },
  { href: "/admin/srv/campaigns", label: "Kampanyalar" },
  { href: "/admin/srv/promotions", label: "Reklamlar" },
];

export function SrvTabs() {
  const pathname = usePathname();

  return (
    <div className="flex flex-wrap gap-1 rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-1">
      {tabs.map((tab) => {
        const isActive = pathname === tab.href;
        return (
          <Link
            key={tab.href}
            href={tab.href}
            className={cn(
              "rounded-xl px-4 py-2 text-sm font-medium transition-colors",
              isActive
                ? "bg-[var(--color-brand)] text-white shadow-sm"
                : "text-[var(--color-copy)] hover:bg-[rgba(162,76,44,0.06)] hover:text-[var(--color-ink)]",
            )}
          >
            {tab.label}
          </Link>
        );
      })}
    </div>
  );
}
