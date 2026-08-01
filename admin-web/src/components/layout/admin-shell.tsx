"use client";

import { useMemo, useState, useEffect } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { LogoutButton } from "@/components/auth/logout-button";
import { Panel } from "@/components/ui/panel";
import { cn } from "@/lib/utils/cn";
import type { AdminProfile } from "@/types/admin";

function DashboardIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <rect x="1" y="1" width="6" height="7" rx="1.5" stroke="currentColor" strokeWidth="1.5" />
      <rect x="11" y="1" width="6" height="4" rx="1.5" stroke="currentColor" strokeWidth="1.5" />
      <rect x="1" y="11" width="6" height="6" rx="1.5" stroke="currentColor" strokeWidth="1.5" />
      <rect x="11" y="8" width="6" height="9" rx="1.5" stroke="currentColor" strokeWidth="1.5" />
    </svg>
  );
}

function UsersIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <circle cx="7" cy="5" r="3" stroke="currentColor" strokeWidth="1.5" />
      <path d="M1 16c0-3.3 2.7-6 6-6s6 2.7 6 6" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
      <path d="M12 5h4M14 3v4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

function ProvidersIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <path d="M5 2h5l4 4v9a1 1 0 01-1 1H5a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" strokeWidth="1.5" />
      <path d="M10 2v4h4" stroke="currentColor" strokeWidth="1.5" />
      <path d="M6 10h6M6 13h4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

function JobsIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <rect x="2" y="3" width="14" height="12" rx="2" stroke="currentColor" strokeWidth="1.5" />
      <path d="M6 8h6M6 11h4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

function CategoriesIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <rect x="2" y="2" width="5" height="5" rx="1" stroke="currentColor" strokeWidth="1.5" />
      <rect x="11" y="2" width="5" height="5" rx="1" stroke="currentColor" strokeWidth="1.5" />
      <rect x="2" y="11" width="5" height="5" rx="1" stroke="currentColor" strokeWidth="1.5" />
      <rect x="11" y="11" width="5" height="5" rx="1" stroke="currentColor" strokeWidth="1.5" />
    </svg>
  );
}

function OffersIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <path d="M3 4h12l-2 7H5L3 4z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <circle cx="7" cy="15" r="1.5" stroke="currentColor" strokeWidth="1.5" />
      <circle cx="13" cy="15" r="1.5" stroke="currentColor" strokeWidth="1.5" />
    </svg>
  );
}

function AppointmentsIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <rect x="2" y="3" width="14" height="13" rx="2" stroke="currentColor" strokeWidth="1.5" />
      <path d="M2 7h14M6 1v3M12 1v3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

function ReviewsIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <path d="M3 3h12v8a2 2 0 01-2 2H8l-4 3v-3H3a2 2 0 01-2-2V5a2 2 0 012-2z" stroke="currentColor" strokeWidth="1.5" strokeLinejoin="round" />
      <path d="M5 7h8M5 10h5" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

function FinansIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <path d="M9 1v16M4 6l5-5 5 5M3 13h12v2H3z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function SrvIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <circle cx="9" cy="9" r="7" stroke="currentColor" strokeWidth="1.5" />
      <path d="M9 5v4l3 2" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
      <circle cx="9" cy="9" r="1.5" fill="currentColor" />
    </svg>
  );
}

function AuditIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
      <path d="M5 2h8a1 1 0 011 1v12a1 1 0 01-1 1H5a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" strokeWidth="1.5" />
      <path d="M7 6h4M7 9h4M7 12h2" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
      <path d="M2 6h2M2 12h2M14 6h2M14 12h2" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" />
    </svg>
  );
}

type AdminShellProps = {
  children: React.ReactNode;
  profile: AdminProfile | null;
  showSetupBanner?: boolean;
};

export function AdminShell({
  children,
  profile,
  showSetupBanner = false,
}: AdminShellProps) {
  const pathname = usePathname();
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect -- mount detection for hydration safety
    setMounted(true);
  }, []);

  const navItems = useMemo(
    () => [
      { href: "/admin", label: "Dashboard", icon: <DashboardIcon /> },
      { href: "/admin/users", label: "Kullanicilar", icon: <UsersIcon /> },
      { href: "/admin/providers", label: "Basvurular", icon: <ProvidersIcon /> },
      { href: "/admin/jobs", label: "Is Yonetimi", icon: <JobsIcon /> },
      { href: "/admin/categories", label: "Kategoriler", icon: <CategoriesIcon /> },
      { href: "/admin/offers", label: "Teklifler", icon: <OffersIcon /> },
      { href: "/admin/appointments", label: "Randevular", icon: <AppointmentsIcon /> },
      { href: "/admin/reviews", label: "Yorumlar", icon: <ReviewsIcon /> },
      { href: "/admin/transactions", label: "Finans", icon: <FinansIcon /> },
      { href: "/admin/srv", label: "SRV", icon: <SrvIcon /> },
      { href: "/admin/audit", label: "Audit Log", icon: <AuditIcon /> },
    ],
    [],
  );

  return (
    <div className="min-h-screen px-4 py-4 md:px-6 md:py-6">
      <div className="mx-auto grid min-h-[calc(100vh-2rem)] max-w-7xl gap-4 md:grid-cols-[260px_minmax(0,1fr)]">
        <Panel className="flex flex-col justify-between p-6">
          <div className="space-y-8">
            <div>
              <div className="flex items-center gap-3 mb-3">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src="/servio-logo.png"
                  alt="Servio"
                  className="h-14 w-14 rounded-xl object-contain bg-white p-0.5"
                />
                <div className="text-xs font-medium tracking-[0.24em] uppercase text-[var(--color-copy)]">
                  Servio
                </div>
              </div>
              <h1 className="mt-3 text-3xl font-semibold tracking-tight">
                Admin Room
              </h1>
              <p className="mt-2 text-sm leading-6 text-[var(--color-copy)]">
                Operasyon, onay ve kalite kararlari icin hizli panel.
              </p>
            </div>

            <nav className="space-y-1">
              {navItems.map((item) => {
                const isActive =
                  mounted &&
                  (pathname === item.href || (item.href !== "/admin" && pathname.startsWith(item.href)));
                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={cn(
                      "flex items-center gap-3 rounded-2xl px-4 py-3 text-xs font-medium transition whitespace-nowrap",
                      isActive
                        ? "bg-[rgba(162,76,44,0.10)] text-[var(--color-brand-strong)]"
                        : "text-[var(--color-copy)] hover:bg-[rgba(162,76,44,0.06)] hover:text-[var(--color-ink)]",
                    )}
                  >
                    <span className={cn("flex-shrink-0", isActive ? "text-[var(--color-brand)]" : "text-[var(--color-copy)]")}>
                      {item.icon}
                    </span>
                    <span>{item.label}</span>
                  </Link>
                );
              })}
            </nav>
          </div>

          <div className="space-y-4">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
              <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                Oturum
              </div>
              <div className="mt-2 text-base font-medium">
                {profile?.full_name ?? "Kurulum modu"}
              </div>
              <div className="mt-1 text-sm text-[var(--color-copy)]">
                {profile?.email ?? "Supabase baglantisi bekleniyor"}
              </div>
            </div>
            <LogoutButton />
          </div>
        </Panel>

        <div className="space-y-4">
          {showSetupBanner ? (
            <Panel className="border-[rgba(138,97,22,0.25)] bg-[rgba(255,244,224,0.92)] p-5">
              <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-warning)]">
                Setup Required
              </div>
              <p className="mt-2 text-sm leading-6 text-[var(--color-copy)]">
                `NEXT_PUBLIC_SUPABASE_URL` ve `NEXT_PUBLIC_SUPABASE_ANON_KEY`
                tanimlanmadan gercek admin oturumu acilmaz. Bu ekran su an
                scaffold onizlemesi gosteriyor.
              </p>
            </Panel>
          ) : null}

          {children}
        </div>
      </div>
    </div>
  );
}
