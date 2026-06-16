import Link from "next/link";
import { notFound } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { StatusBadge } from "@/components/ui/status-badge";
import { PageHeader } from "@/components/ui/page-header";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { getProviderById } from "@/lib/data/providers";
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
  const provider = await getProviderById(id);

  let documents: ProviderDoc[] = [];
  let completionRate = 0;
  let missingDocuments = 0;

  if (adminClient && provider) {
    const [docsRes, docTypesRes] = await Promise.all([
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

    provider.completionRate = completionRate;
    provider.missingDocuments = missingDocuments;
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
              {/* Eksik belge */}
              <div className="flex items-center gap-4 rounded-2xl border p-4" style={{
                borderColor: (missingDocuments || provider.missingDocuments) > 0 ? "var(--color-danger)" : "var(--color-line)",
                backgroundColor: (missingDocuments || provider.missingDocuments) > 0 ? "rgba(143,45,36,0.04)" : "var(--color-panel-strong)",
              }}>
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full" style={{
                  backgroundColor: (missingDocuments || provider.missingDocuments) > 0 ? "rgba(143,45,36,0.12)" : "rgba(51,107,79,0.1)",
                }}>
                  {(missingDocuments || provider.missingDocuments) > 0 ? (
                    <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-danger)]">
                      <circle cx="8" cy="8" r="6" stroke="currentColor" strokeWidth="1.5"/>
                      <path d="M8 5v3M8 11h.01" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/>
                    </svg>
                  ) : (
                    <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-success)]">
                      <path d="M3 8l3 3 7-7" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
                    </svg>
                  )}
                </div>
                <div className="flex-1">
                  <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
                    Eksik belge
                  </div>
                  <div className="mt-1 text-lg font-bold" style={{
                    color: (missingDocuments || provider.missingDocuments) > 0 ? "var(--color-danger)" : "var(--color-success)",
                  }}>
                    {(missingDocuments || provider.missingDocuments) > 0
                      ? `${missingDocuments || provider.missingDocuments} adet`
                      : "Tum belgeler tamam"}
                  </div>
                </div>
              </div>

              {/* Inceleme notu */}
              <div className="rounded-2xl border border-[var(--color-warning)] bg-[rgba(138,97,22,0.06)] p-5">
                <div className="flex items-start gap-3">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[rgba(138,97,22,0.12)]">
                    <svg width="18" height="18" viewBox="0 0 16 16" fill="none" className="text-[var(--color-warning)]">
                      <path d="M2 2h12v10a2 2 0 01-2 2H4a2 2 0 01-2-2V2z" stroke="currentColor" strokeWidth="1.5"/>
                      <path d="M5 5h6M5 8h4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/>
                    </svg>
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-warning)] font-semibold">
                      Inceleme notu
                    </div>
                    <div className="mt-2 text-sm leading-6 font-medium text-[var(--color-ink)] whitespace-pre-wrap">
                      {provider.verificationNote || (
                        <span className="text-[var(--color-copy)] font-normal italic">
                          Henuz bir inceleme notu eklenmedi.
                        </span>
                      )}
                    </div>
                  </div>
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

    </div>
  );
}
