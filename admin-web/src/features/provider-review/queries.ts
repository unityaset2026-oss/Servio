import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import type { ProviderReviewItem } from "./mock-data";
import type { SupabaseClient } from "@supabase/supabase-js";

export async function fetchProviderReviewQueue(client?: SupabaseClient): Promise<ProviderReviewItem[]> {
  const supabase = client || getSupabaseBrowserClient();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from("provider_profiles")
    .select(`
      id,
      title,
      created_at,
      is_verified,
      profiles:profile_id(full_name, city, district),
      categories:category_id(name)
    `)
    .eq("is_verified", false)
    .order("created_at", { ascending: false });

  if (error) {
    console.error("Error fetching provider review queue:", {
      message: error.message,
      details: error.details,
      hint: error.hint,
      code: error.code,
    });
    return [];
  }

  return data.map((prov: any) => {
    const p = prov.profiles;
    const c = prov.categories;
    return {
      id: prov.id,
      fullName: p?.full_name || "Bilinmiyor",
      city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
      category: c?.name || "Diger",
      submittedAt: new Date(prov.created_at).toLocaleString("tr-TR"),
      verificationStatus: "pending", // Simplified
      completionRate: 100, // Simplified
      missingDocuments: 0, // Simplified
    };
  });
}

export async function fetchProviderReviewById(id: string, client?: SupabaseClient): Promise<ProviderReviewItem | null> {
  const supabase = client || getSupabaseBrowserClient();
  if (!supabase) return null;

  const { data, error } = await supabase
    .from("provider_profiles")
    .select(`
      id,
      title,
      created_at,
      is_verified,
      profiles:profile_id(full_name, city, district),
      categories:category_id(name)
    `)
    .eq("id", id)
    .single();

  if (error || !data) {
    console.error("Error fetching provider review:", error);
    return null;
  }

  const typedData = data as any;

  return {
    id: typedData.id,
    fullName: typedData.profiles?.full_name || "Bilinmiyor",
    city: (() => {
      const p = typedData.profiles;
      return p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "";
    })(),
    category: typedData.categories?.name || "Diger",
    submittedAt: new Date(typedData.created_at).toLocaleString("tr-TR"),
    verificationStatus: "pending",
    completionRate: 100,
    missingDocuments: 0,
  };
}
