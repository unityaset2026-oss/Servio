import Link from "next/link";
import { LoginForm } from "@/components/auth/login-form";
import { Panel } from "@/components/ui/panel";
import { hasSupabaseEnv } from "@/lib/supabase/env";

const checklist = [
  "Supabase URL ve anon key baglandi",
  "profiles.role = admin olan hesap hazir",
  "RLS ile admin erisimi sinirlandi",
];

type AdminLoginPageProps = {
  searchParams: Promise<{
    reason?: string;
  }>;
};

export default async function AdminLoginPage({
  searchParams,
}: AdminLoginPageProps) {
  const isSupabaseConfigured = hasSupabaseEnv();
  const { reason } = await searchParams;

  return (
    <main className="flex min-h-screen items-center justify-center px-4 py-10">
      <div className="grid w-full max-w-5xl gap-4 lg:grid-cols-[1.1fr_0.9fr]">
        <Panel className="overflow-hidden p-8 md:p-10">
          <div className="max-w-xl">
            <div className="text-xs font-medium tracking-[0.24em] uppercase text-[var(--color-brand)]">
              Servio Operations
            </div>
            <h1 className="mt-5 text-4xl font-semibold tracking-tight md:text-5xl">
              Admin paneli tek ekranda operasyon temposu için hazır.
            </h1>
            <p className="mt-5 max-w-lg text-base leading-7 text-[var(--color-copy)]">
              Hizmet veren onayı, problemli kayıt takibi ve operasyonel kararlar
              için ayrı bir web yüzeyi kuruldu.
            </p>

            <div className="mt-8 grid gap-3">
              {checklist.map((item) => (
                <div
                  key={item}
                  className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] px-4 py-4 text-sm text-[var(--color-copy)]"
                >
                  {item}
                </div>
              ))}
            </div>
          </div>
        </Panel>

        <Panel className="p-8 md:p-10">
          <div className="text-xs font-medium tracking-[0.24em] uppercase text-[var(--color-copy)]">
            Secure Access
          </div>
          <h2 className="mt-4 text-2xl font-semibold tracking-tight">
            Admin girişi
          </h2>
          <p className="mt-3 text-sm leading-6 text-[var(--color-copy)]">
            Yalnızca admin rolüne sahip hesaplar `/admin` yüzeyine erişebilir.
          </p>

          <div className="mt-8">
            <LoginForm isSupabaseConfigured={isSupabaseConfigured} reason={reason} />
          </div>

          <div className="mt-8 text-sm text-[var(--color-copy)]">
            Mobil uygulama repo kökünde kalır. Admin web ayrı deploy edilir.
            <br />
            <Link
              href="/admin"
              className="mt-3 inline-flex font-medium text-[var(--color-brand)] transition hover:text-[var(--color-brand-strong)]"
            >
              Demo dashboard onizlemesine git
            </Link>
          </div>
        </Panel>
      </div>
    </main>
  );
}
