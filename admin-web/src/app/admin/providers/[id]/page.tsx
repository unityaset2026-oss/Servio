import Link from "next/link";
import { notFound } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { StatusBadge } from "@/components/ui/status-badge";
import { PageHeader } from "@/components/ui/page-header";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { providerReviewQueue as mockQueue } from "@/features/provider-review/mock-data";
import { ProviderActions } from "./provider-actions";

type ProviderDetailPageProps = {
  params: Promise<{
    id: string;
  }>;
};

type ProviderDoc = {
  id: string;
  title: string;
  code: string;
  status: "uploaded" | "missing" | "pending";
  fileUrl?: string;
};

export default async function ProviderDetailPage({
  params,
}: ProviderDetailPageProps) {
  const { id } = await params;
  const adminClient = await getSupabaseAdminClient();

  let provider = null;
  let documents: ProviderDoc[] = [];
  let completionRate = 0;
  let missingDocuments = 0;

  if (adminClient) {
    const [providerRes, docsRes, docTypesRes] = await Promise.all([
      adminClient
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
        .single(),
      adminClient
        .from("provider_documents")
        .select("id, document_type_id, status, file_url")
        .eq("provider_id", id),
      adminClient
        .from("provider_document_types")
        .select("*")
        .eq("is_active", true)
        .order("sort_order"),
    ]);

    if (!providerRes.error && providerRes.data) {
      const d = providerRes.data as Record<string, unknown>;
      const p = d.profiles as Record<string, unknown> | undefined;
      const c = d.categories as Record<string, unknown> | undefined;

      // Build document list from doc types + uploaded docs
      if (docTypesRes.data && docTypesRes.data.length > 0) {
        const uploadedDocs = (docsRes.data || []) as Array<Record<string, unknown>>;
        documents = docTypesRes.data.map((dt: Record<string, unknown>) => {
          const uploaded = uploadedDocs.find(
            (ud) => ud.document_type_id === dt.id,
          );
          return {
            id: dt.id as string,
            title: dt.title as string,
            code: dt.code as string,
            status: uploaded
              ? ((uploaded.status as string) === "approved"
                ? "uploaded"
                : "pending") as ProviderDoc["status"]
              : "missing",
            fileUrl: uploaded?.file_url as string | undefined,
          };
        });
        const uploadedCount = documents.filter((d) => d.status === "uploaded").length;
        completionRate = docTypesRes.data.length > 0
          ? Math.round((uploadedCount / docTypesRes.data.length) * 100)
          : 100;
        missingDocuments = documents.filter((d) => d.status === "missing").length;
      }

      provider = {
        id: d.id as string,
        fullName: (p?.full_name as string) || "Bilinmiyor",
        city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
        category: (c?.name as string) || "Diger",
        submittedAt: new Date(d.created_at as string).toLocaleString("tr-TR"),
        verificationStatus: ((d.verification_status as string) || "pending") as "pending" | "approved" | "needs_revision",
        verificationNote: (d.verification_note as string) || "",
        completionRate,
        missingDocuments,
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
                      style={{ width: `${completionRate || provider.completionRate}%` }}
                    />
                  </div>
                  <span className="text-base font-medium">%{completionRate || provider.completionRate}</span>
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                  Eksik belge
                </div>
                <div className="mt-2 text-base font-medium">
                  {missingDocuments || provider.missingDocuments} adet
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                  Inceleme notu
                </div>
                <div className="mt-2 text-sm leading-6 text-[var(--color-copy)]">
                  {provider.verificationNote || "Henuz bir inceleme notu eklenmedi."}
                </div>
              </div>
            </div>
          </Panel>

          <Panel className="p-6">
            <h3 className="text-xl font-semibold tracking-tight">Belgeler</h3>
            {documents.length > 0 ? (
              <div className="mt-5 grid gap-3">
                {documents.map((doc) => (
                  <div
                    key={doc.id}
                    className="flex items-center justify-between rounded-xl border border-[var(--color-line)] px-4 py-3"
                  >
                    <div className="flex items-center gap-3">
                      <svg width="16" height="16" viewBox="0 0 16 16" fill="none" className="text-[var(--color-copy)]">
                        <path d="M4 2h5l4 4v8a1 1 0 01-1 1H4a1 1 0 01-1-1V3a1 1 0 011-1z" stroke="currentColor" strokeWidth="1.5"/>
                        <path d="M9 2v4h4" stroke="currentColor" strokeWidth="1.5"/>
                      </svg>
                      <div>
                        <span className="text-sm font-medium">{doc.title}</span>
                        {doc.fileUrl && (
                          <a
                            href={doc.fileUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="ml-2 text-xs text-[var(--color-brand)] hover:underline"
                          >
                            Goruntule
                          </a>
                        )}
                      </div>
                    </div>
                    <span
                      className={`text-xs font-medium ${
                        doc.status === "uploaded"
                          ? "text-[var(--color-success)]"
                          : doc.status === "pending"
                            ? "text-[var(--color-warning)]"
                            : "text-[var(--color-copy)]"
                      }`}
                    >
                      {doc.status === "uploaded"
                        ? "Yuklendi"
                        : doc.status === "pending"
                          ? "Incelemede"
                          : "Eksik"}
                    </span>
                  </div>
                ))}
              </div>
            ) : (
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
            )}
          </Panel>
        </div>

        {/* Right column */}
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">
            Karar Aksiyonlari
          </h3>
          <p className="mt-3 mb-6 text-sm leading-6 text-[var(--color-copy)]">
            Hizmet veren basvurusu hakkinda kararinizi verin. Tum aksiyonlar kayit altina alinir.
          </p>

          <ProviderActions providerId={provider.id} />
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
            <ProviderActions providerId={provider.id} />
          </div>
        </Panel>
      </div>
    </div>
  );
}
