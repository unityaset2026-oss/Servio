import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import type { ProviderReviewItem } from "@/types/admin-domain";
import type { PaginatedResult } from "./jobs";

type DocStats = { completionRate: number; missingDocuments: number };

const PAGE_SIZE = 20;

function getSafeDocumentUrl(value: unknown): string | undefined {
  if (typeof value !== "string" || value.trim() === "") {
    return undefined;
  }

  try {
    const url = new URL(value);
    return url.protocol === "https:" || url.protocol === "http:"
      ? url.toString()
      : undefined;
  } catch {
    return undefined;
  }
}

function mapRow(
  prov: Record<string, unknown>,
  stats?: DocStats,
): ProviderReviewItem {
  const p = prov.profiles as Record<string, unknown> | undefined;
  const c = prov.categories as Record<string, unknown> | undefined;
  return {
    id: prov.id as string,
    fullName: (p?.full_name as string) || "Bilinmiyor",
    city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
    category: (c?.name as string) || "Diger",
    submittedAt: new Date(prov.created_at as string).toLocaleString("tr-TR"),
    verificationStatus:
      ((prov.verification_status as string) || "pending") as ProviderReviewItem["verificationStatus"],
    verificationNote: (prov.verification_note as string) || "",
    completionRate: stats?.completionRate ?? 100,
    missingDocuments: stats?.missingDocuments ?? 0,
  };
}

export async function computeDocStats(
  providerIds: string[],
): Promise<Map<string, DocStats>> {
  const statsMap = new Map<string, DocStats>();
  if (providerIds.length === 0) return statsMap;

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) return statsMap;

  const { data, error } = await adminClient.rpc(
    "get_provider_document_stats",
    { p_provider_ids: providerIds },
  );

  if (error || !data) {
    console.warn(
      "get_provider_document_stats RPC failed, falling back to client-side aggregation",
      error,
    );
    return computeDocStatsLegacy(adminClient, providerIds);
  }

  for (const row of data as Array<Record<string, unknown>>) {
    statsMap.set(row.provider_id as string, {
      completionRate: (row.completion_rate as number) ?? 100,
      missingDocuments: (row.missing_documents as number) ?? 0,
    });
  }

  return statsMap;
}

async function computeDocStatsLegacy(
  adminClient: Awaited<ReturnType<typeof getSupabaseAdminClient>>,
  providerIds: string[],
): Promise<Map<string, DocStats>> {
  if (!adminClient) return new Map();

  const statsMap = new Map<string, DocStats>();

  const [docsRes, docTypesRes] = await Promise.all([
    adminClient
      .from("provider_documents")
      .select("provider_id, status")
      .in("provider_id", providerIds),
    adminClient
      .from("provider_document_types")
      .select("id")
      .eq("is_active", true),
  ]);

  const totalTypes = docTypesRes.data?.length ?? 0;
  if (totalTypes === 0) {
    for (const pid of providerIds) {
      statsMap.set(pid, { completionRate: 100, missingDocuments: 0 });
    }
    return statsMap;
  }

  for (const pid of providerIds) {
    const approved = (docsRes.data as Array<Record<string, unknown>> | undefined)
      ?.filter((d) => d.provider_id === pid && d.status === "approved")
      .length ?? 0;
    statsMap.set(pid, {
      completionRate: Math.round((approved / totalTypes) * 100),
      missingDocuments: totalTypes - approved,
    });
  }

  return statsMap;
}

export const getProviders = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<ProviderReviewItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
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
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  const providerIds = data.map((p) => p.id as string);
  const statsMap = await computeDocStats(providerIds);

  return {
    data: data.map((prov) =>
      mapRow(prov as Record<string, unknown>, statsMap.get(prov.id as string)),
    ),
    total: count ?? 0,
  };
});

export type ProviderDoc = {
  id: string;
  title: string;
  code: string;
  status: "uploaded" | "missing" | "pending" | "rejected";
  fileUrl?: string;
  uploadedAt?: string;
};

type ProviderDocumentRow = {
  id: string;
  document_type_id: string | null;
  document_type: string | null;
  status: string | null;
  file_url: string | null;
  created_at: string | null;
};

type ProviderDocumentTypeRow = {
  id: string;
  title: string;
  code: string;
};

export async function getProviderDocuments(
  providerId: string,
): Promise<ProviderDoc[]> {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) return [];

  const [docsRes, docTypesRes] = await Promise.all([
    adminClient
      .from("provider_documents")
      .select("id, document_type_id, document_type, status, file_url, created_at")
      .eq("provider_id", providerId)
      .order("created_at", { ascending: false }),
    adminClient
      .from("provider_document_types")
      .select("id, title, code")
      .order("sort_order"),
  ]);

  if (docsRes.error) {
    console.warn("provider_documents query failed", docsRes.error);
  }
  if (docTypesRes.error) {
    console.warn("provider_document_types query failed", docTypesRes.error);
  }

  const docTypes = (docTypesRes.data || []) as ProviderDocumentTypeRow[];
  const uploadedDocs = (docsRes.data || []) as ProviderDocumentRow[];
  const docsByTypeId = new Map<string, ProviderDocumentRow>();
  for (const doc of uploadedDocs) {
    if (doc.document_type_id && !docsByTypeId.has(doc.document_type_id)) {
      docsByTypeId.set(doc.document_type_id, doc);
    }
  }

  const rows: ProviderDoc[] = docTypes.map((dt) => {
    const uploaded = docsByTypeId.get(dt.id);

    return {
      id: uploaded?.id ?? dt.id,
      title: dt.title,
      code: dt.code,
      status: uploaded ? mapDocumentStatus(uploaded.status) : "missing",
      fileUrl: getSafeDocumentUrl(uploaded?.file_url),
      uploadedAt: uploaded?.created_at ?? undefined,
    };
  });

  const knownTypeIds = new Set(docTypes.map((dt) => dt.id));
  for (const doc of uploadedDocs) {
    if (doc.document_type_id && knownTypeIds.has(doc.document_type_id)) {
      continue;
    }

    rows.push({
      id: doc.id,
      title: documentTitleFromRow(doc),
      code: doc.document_type || "uploaded_document",
      status: mapDocumentStatus(doc.status),
      fileUrl: getSafeDocumentUrl(doc.file_url),
      uploadedAt: doc.created_at ?? undefined,
    });
  }

  return rows;
}

function mapDocumentStatus(status: string | null): ProviderDoc["status"] {
  if (status === "approved") return "uploaded";
  if (status === "rejected") return "rejected";
  return "pending";
}

function documentTitleFromRow(doc: ProviderDocumentRow): string {
  if (doc.document_type && doc.document_type.trim() !== "") {
    return doc.document_type;
  }
  return "Yuklenen belge";
}

export const getProviderById = cache(
  async (id: string): Promise<ProviderReviewItem | null> => {
    const adminClient = await getSupabaseAdminClient();
    if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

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
      .maybeSingle();

    if (error) throw new Error(error.message);
    if (!data) return null;

    const statsMap = await computeDocStats([id]);

    return mapRow(data as Record<string, unknown>, statsMap.get(id));
  },
);
