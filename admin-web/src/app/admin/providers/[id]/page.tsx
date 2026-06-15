import Link from "next/link";
import { notFound } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { StatusBadge } from "@/components/ui/status-badge";
import { providerReviewQueue } from "@/features/provider-review/mock-data";

type ProviderDetailPageProps = {
  params: Promise<{
    id: string;
  }>;
};

export default async function ProviderDetailPage({
  params,
}: ProviderDetailPageProps) {
  const { id } = await params;
  const provider = providerReviewQueue.find((item) => item.id === id);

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
          ← Queue listesine dön
        </Link>

        <div className="mt-5 flex flex-col gap-5 lg:flex-row lg:items-start lg:justify-between">
          <div>
            <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
              Provider detail
            </div>
            <h2 className="mt-2 text-3xl font-semibold tracking-tight">
              {provider.fullName}
            </h2>
            <p className="mt-3 text-sm text-[var(--color-copy)]">
              {provider.city} • {provider.category} • Basvuru:{" "}
              {provider.submittedAt}
            </p>
          </div>
          <StatusBadge
            tone={
              provider.verificationStatus === "needs_revision"
                ? "revision"
                : "pending"
            }
          >
            {provider.verificationStatus === "needs_revision"
              ? "Revizyon bekleniyor"
              : "Inceleme acik"}
          </StatusBadge>
        </div>
      </Panel>

      <div className="grid gap-4 xl:grid-cols-[1.2fr_0.8fr]">
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">
            Inceleme notlari
          </h3>
          <div className="mt-5 grid gap-3">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
              <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                Profil tamamlama
              </div>
              <div className="mt-2 text-base font-medium">
                %{provider.completionRate}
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
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4 text-sm leading-6 text-[var(--color-copy)]">
              Bu ekran şimdilik mock veri gösteriyor. Sonraki adımda Supabase
              sorgusu ile profil, doküman ve audit geçmişi burada birleşecek.
            </div>
          </div>
        </Panel>

        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">
            Karar aksiyonlari
          </h3>
          <p className="mt-3 text-sm leading-6 text-[var(--color-copy)]">
            Gerçek uygulamada bu butonlar Edge Function veya server route
            üzerinden audit log yazarak çalışmalı.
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
    </div>
  );
}
