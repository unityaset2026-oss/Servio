import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { ProviderReviewItem } from "@/features/provider-review/mock-data";

function mapRow(prov: Record<string, unknown>): ProviderReviewItem {
  const p = prov.profiles as Record<string, unknown> | undefined;
  const c = prov.categories as Record<string, unknown> | undefined;
  return {
    id: prov.id as string,
    fullName: (p?.full_name as string) || "Bilinmiyor",
    city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
    category: (c?.name as string) || "Diger",
    submittedAt: new Date(prov.created_at as string).toLocaleString("tr-TR"),
    verificationStatus: ((prov.verification_status as string) || "pending") as ProviderReviewItem["verificationStatus"],
    verificationNote: (prov.verification_note as string) || "",
    completionRate: 100,
    missingDocuments: 0,
  };
}

export const getProviders = cache(async (): Promise<ProviderReviewItem[]> => {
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
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);
  if (!data) return [];

  return data.map(mapRow);
});

export const getProviderById = cache(async (id: string): Promise<ProviderReviewItem | null> => {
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
    .single();

  if (error) throw new Error(error.message);
  if (!data) return null;

  return mapRow(data as Record<string, unknown>);
});
