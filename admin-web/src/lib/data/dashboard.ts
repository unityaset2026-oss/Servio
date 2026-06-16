import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { ProviderReviewItem } from "@/features/provider-review/mock-data";
import { computeDocStats } from "@/lib/data/providers";

export type JobBreakdown = {
  pending: number;
  inProgress: number;
  completed: number;
  cancelled: number;
};

export type CategoryDistribution = {
  name: string;
  count: number;
};

export type DashboardStats = {
  totalUsers: number;
  pendingProviders: number;
  activeJobs: number;
  totalCommission: number;
  newUsersThisMonth: number;
  completedJobsThisMonth: number;
  jobBreakdown: JobBreakdown;
  categoryDistribution: CategoryDistribution[];
};

export const getDashboardStats = cache(async (): Promise<DashboardStats> => {
  const supabase = await getSupabaseAdminClient();
  if (!supabase) throw new Error("Supabase baglantisi kurulamadi.");

  const now = new Date();
  const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1).toISOString();

  const [
    usersRes,
    providersRes,
    jobsRes,
    transactionsRes,
    newUsersRes,
    completedJobsRes,
    jobBreakdownRes,
    categoryJobsRes,
  ] = await Promise.all([
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("provider_profiles").select("id", { count: "exact", head: true }).eq("verification_status", "pending"),
    supabase.from("jobs").select("id", { count: "exact", head: true }).in("status", ["pending", "in_progress"]),
    supabase.from("transactions").select("commission_amount").eq("payment_status", "paid"),
    supabase.from("profiles").select("id", { count: "exact", head: true }).gte("created_at", startOfMonth),
    supabase.from("jobs").select("id", { count: "exact", head: true }).eq("status", "completed").gte("created_at", startOfMonth),
    supabase.from("jobs").select("status"),
    supabase.from("jobs").select("category_id, categories!category_id(name)").not("category_id", "is", null),
  ]);

  // Job breakdown
  const breakdown: JobBreakdown = { pending: 0, inProgress: 0, completed: 0, cancelled: 0 };
  if (jobBreakdownRes.data) {
    for (const j of jobBreakdownRes.data as Array<{ status: string }>) {
      switch (j.status) {
        case "pending": breakdown.pending++; break;
        case "in_progress": breakdown.inProgress++; break;
        case "completed": breakdown.completed++; break;
        case "cancelled": breakdown.cancelled++; break;
      }
    }
  }

  // Category distribution (top 6)
  const catMap = new Map<string, number>();
  if (categoryJobsRes.data) {
    for (const j of categoryJobsRes.data as Array<{ categories: { name: string } | null }>) {
      const name = j.categories?.name || "Diger";
      catMap.set(name, (catMap.get(name) || 0) + 1);
    }
  }
  const categoryDistribution: CategoryDistribution[] = [...catMap.entries()]
    .sort((a, b) => b[1] - a[1])
    .slice(0, 6)
    .map(([name, count]) => ({ name, count }));

  return {
    totalUsers: usersRes.count || 0,
    pendingProviders: providersRes.count || 0,
    activeJobs: jobsRes.count || 0,
    totalCommission: transactionsRes.data?.reduce((sum, t) => sum + Number(t.commission_amount), 0) || 0,
    newUsersThisMonth: newUsersRes.count || 0,
    completedJobsThisMonth: completedJobsRes.count || 0,
    jobBreakdown: breakdown,
    categoryDistribution,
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
