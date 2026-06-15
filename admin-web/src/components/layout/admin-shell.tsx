import Link from "next/link";
import { LogoutButton } from "@/components/auth/logout-button";
import { Panel } from "@/components/ui/panel";
import type { AdminProfile } from "@/types/admin";

const navItems = [
  { href: "/admin", label: "Dashboard" },
  { href: "/admin/providers", label: "Provider Review" },
];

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
  return (
    <div className="min-h-screen px-4 py-4 md:px-6 md:py-6">
      <div className="mx-auto grid min-h-[calc(100vh-2rem)] max-w-7xl gap-4 md:grid-cols-[260px_minmax(0,1fr)]">
        <Panel className="flex flex-col justify-between p-6">
          <div className="space-y-8">
            <div>
              <div className="text-xs font-medium tracking-[0.24em] uppercase text-[var(--color-copy)]">
                Servio
              </div>
              <h1 className="mt-3 text-3xl font-semibold tracking-tight">
                Admin Room
              </h1>
              <p className="mt-2 text-sm leading-6 text-[var(--color-copy)]">
                Operasyon, onay ve kalite kararları için hızlı panel.
              </p>
            </div>

            <nav className="space-y-2">
              {navItems.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  className="flex items-center justify-between rounded-2xl px-4 py-3 text-sm font-medium transition hover:bg-[rgba(162,76,44,0.08)] hover:text-[var(--color-brand-strong)]"
                >
                  <span>{item.label}</span>
                  <span className="font-mono text-xs text-[var(--color-copy)]">
                    /
                  </span>
                </Link>
              ))}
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
