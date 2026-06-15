import Link from "next/link";
import { notFound } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { StatusBadge } from "@/components/ui/status-badge";
import { PageHeader } from "@/components/ui/page-header";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { providerReviewQueue as mockQueue } from "@/features/provider-review/mock-data";

type ProviderDetailPageProps = {
  params: Promise<{
    id: string;
  }>;
};

export default async function ProviderDetailPage({
  params,
}: ProviderDetailPageProps) {
  const { id } = await params;
  const adminClient = await getSupabaseAdminClient();

  let provider = null;

  if (adminClient) {
    const { data, error } = await adminClient
      .from("provider_profiles")
      .select(`
        id,
        title,
        created_at,
        verification_status,
        verification_note,
        is_verified,
        profiles:profile_id(full_name, city, district),
        categories:category_id(name)
      `)
      .eq("id", id)
      .single();

    if (!error && data) {
      const d = data as Record<string, unknown>;
      const p = d.profiles as Record<string, unknown> | undefined;
      const c = d.categories as Record<string, unknown> | undefined;
      provider = {
        id: d.id as string,
        fullName: (p?.full_name as string) || "Bilinmiyor",
        city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
        category: (c?.name as string) || "Diger",
        submittedAt: new Date(d.created_at as string).toLocaleString("tr-TR"),
        verificationStatus: ((d.verification_status as string) || "pending") as "pending" | "approved" | "needs_revision",
        completionRate: 100,
        missingDocuments: 0,
      };
    }
  }

  if (!provider) {
    provider = mockQueue.find((item) => item.id === id) ?? null;
  }

  if (!provider) {
    notFound();
  }

  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <Link
          href="/admin/providers"
          className="text-sm font-medium text-[var(--color-brand)] transition hover:text-[var(--color-brand-strong)]"
        >
          ← Basvuru listesine don
        </Link>

        <div className="mt-5 flex flex-col gap-5 lg:flex-row lg:items-start lg:justify-between">
          <div>
            <PageHeader
              title={provider.fullName}
              description={`${provider.city} • ${provider.category} • Basvuru: ${provider.submittedAt}`}
            />
          </div>
          <StatusBadge
            tone={
              provider.verificationStatus === "needs_revision"
                ? "revision"
                : provider.verificationStatus === "approved"
                  ? "approved"
                  : "pending"
            }
          >
            {provider.verificationStatus === "needs_revision"
              ? "Revizyon bekleniyor"
              : provider.verificationStatus === "approved"
                ? "Onaylandi"
                : "Inceleme acik"}
          </StatusBadge>
        </div>
      </Panel>

      <div className="grid gap-4 xl:grid-cols-[1.2fr_0.8fr]">
        {/* Left column */}
        <div className="space-y-4">
          <Panel className="p-6">
            <h3 className="text-xl font-semibold tracking-tight">
              Inceleme Notlari
            </h3>
            <div className="mt-5 grid gap-3">
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                  Profil tamamlama
                </div>
                <div className="mt-2 flex items-center gap-3">
                  <div className="h-2 w-24 overflow-hidden rounded-full bg-[var(--color-line)]">
                    <div
                      className="h-full rounded-full bg-[var(--color-brand)] transition-all"
                      style={{ width: `${provider.completionRate}%` }}
                    />
                  </div>
                  <span className="text-base font-medium">%{provider.completionRate}</span>
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                  Eksik belge
                </div>
                <div className="mt-2 text-base font-medium">
                  {provider.missingDocuments} adet
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                  Inceleme notu
                </div>
                <div className="mt-2 text-sm leading-6 text-[var(--color-copy)]">
                  Bu ekran simdilik mock veri gosteriyor. Sonraki asamada Supabase sorgusu ile profil, dokuman ve audit gecmisi burada birlesecek.
                </div>
              </div>
            </div>
          </Panel>

          <Panel className="p-6">
            <h3 className="text-xl font-semibold tracking-tight">Belgeler</h3>
            <div className="mt-5 grid gap-3">
              {[
                { name: "Kimlik fotokopisi", status: "Yuklendi" },
                { name: "Ikametgah belgesi", status: "Yuklendi" },
                { name: "Vergi levhasi", status: provider.missingDocuments > 0 ? "Eksik" : "Yuklendi" },
                { name: "Mesleki sertifika", status: provider.completionRate < 100 ? "Eksik" : "Yuklendi" },
              ].map((doc) => (
                <div
                  key={doc.name}
                  className="flex items-center justify-between rounded-xl border border-[var(--color-line)] px-4 py-3"
                >
                  <div className="flex items-center gap-3">
                    <svg width="16" height="16" viewBox="0 0 16 16" fill="none" className="text-[var(--color-copy)]">
                      <path d="M4 2h5l4 4v8a1 1 0 01-1 1H4a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" strokeWidth="1.5"/>
                      <path d="M9 2v4h4" stroke="currentColor" strokeWidth="1.5"/>
                    </svg>
                    <span className="text-sm font-medium">{doc.name}</span>
                  </div>
                  <span className={`text-xs font-medium ${doc.status === "Yuklendi" ? "text-[var(--color-success)]" : "text-[var(--color-warning)]"}`}>
                    {doc.status}
                  </span>
                </div>
              ))}
            </div>
          </Panel>
        </div>

        {/* Right column */}
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">
            Karar Aksiyonlari
          </h3>
          <p className="mt-3 text-sm leading-6 text-[var(--color-copy)]">
            Gercek uygulamada bu butonlar Edge Function veya server route uzerinden audit log yazarak calismali.
          </p>

          <div className="mt-6 grid gap-3">
            <button
              type="button"
              className="rounded-full bg-[var(--color-success)] px-5 py-3 text-sm font-semibold text-white transition hover:opacity-90"
            >
              Onayla
            </button>
            <button
              type="button"
              className="rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]"
            >
              Revizyon iste
            </button>
            <button
              type="button"
              className="rounded-full bg-[var(--color-danger)] px-5 py-3 text-sm font-semibold text-white transition hover:opacity-90"
            >
              Reddet
            </button>
          </div>
        </Panel>
      </div>

      {/* Sticky action bar */}
      <div className="sticky bottom-4 z-30 mt-4">
        <Panel className="flex items-center justify-between p-4 shadow-lg">
          <div>
            <span className="text-sm font-medium">{provider.fullName}</span>
            <span className="ml-3 text-sm text-[var(--color-copy)]">{provider.category}</span>
          </div>
          <div className="flex gap-3">
            <button
              type="button"
              className="rounded-full bg-[var(--color-danger)] px-5 py-2.5 text-sm font-semibold text-white transition hover:opacity-90"
            >
              Reddet
            </button>
            <button
              type="button"
              className="rounded-full bg-[var(--color-brand)] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]"
            >
              Revizyon iste
            </button>
            <button
              type="button"
              className="rounded-full bg-[var(--color-success)] px-5 py-2.5 text-sm font-semibold text-white transition hover:opacity-90"
            >
              Onayla
            </button>
          </div>
        </Panel>
      </div>
    </div>
  );
}
