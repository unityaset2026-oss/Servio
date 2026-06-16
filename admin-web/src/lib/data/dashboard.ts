import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { ProviderReviewItem } from "@/features/provider-review/mock-data";
import { computeDocStats } from "@/lib/data/providers";

export type DashboardStats = {
  totalUsers: number;
  pendingProviders: number;
  activeJobs: number;
  totalCommission: number;
};

export const getDashboardStats = cache(async (): Promise<DashboardStats> => {
  const supabase = await getSupabaseAdminClient();
  if (!supabase) throw new Error("Supabase baglantisi kurulamadi.");

  const [usersRes, providersRes, jobsRes, transactionsRes] = await Promise.all([
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("provider_profiles").select("id", { count: "exact", head: true }).eq("verification_status", "pending"),
    supabase.from("jobs").select("id", { count: "exact", head: true }).in("status", ["pending", "in_progress"]),
    supabase.from("transactions").select("commission_amount").eq("payment_status", "paid"),
  ]);

  return {
    totalUsers: usersRes.count || 0,
    pendingProviders: providersRes.count || 0,
    activeJobs: jobsRes.count || 0,
    totalCommission: transactionsRes.data?.reduce((sum, t) => sum + Number(t.commission_amount), 0) || 0,
  };
});

export const getDashboardProviders = cache(async (): Promise<ProviderReviewItem[]> => {
  const supabase = await getSupabaseAdminClient();
  if (!supabase) throw new Error("Supabase baglantisi kurulamadi.");

  const { data, error } = await supabase
    .from("provider_profiles")
    .select(`
      id,
      title,
      created_at,
      verification_status,
      is_verified,
      profiles:profile_id(full_name, city, district),
      categories:category_id(name)
    `)
    .eq("verification_status", "pending")
    .order("created_at", { ascending: false })
    .limit(10);

  if (error) throw new Error(error.message);
  if (!data) return [];

  const providerIds = data.map((p) => p.id as string);
  const statsMap = await computeDocStats(providerIds);

  return data.map((prov) => {
    const p = prov.profiles as unknown as Record<string, unknown> | undefined;
    const c = prov.categories as unknown as Record<string, unknown> | undefined;
    const stats = statsMap.get(prov.id as string);
    return {
      id: prov.id as string,
      fullName: (p?.full_name as string) || "Bilinmiyor",
      city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
      category: (c?.name as string) || "Diger",
      submittedAt: new Date(prov.created_at as string).toLocaleString("tr-TR"),
      verificationStatus: ((prov.verification_status as string) || "pending") as ProviderReviewItem["verificationStatus"],
      completionRate: stats?.completionRate ?? 100,
      missingDocuments: stats?.missingDocuments ?? 0,
    };
  });
});
