import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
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

export type OnboardingFunnel = {
  total: number;
  pending: number;
  needsRevision: number;
  approved: number;
  rejected: number;
};

export type ActivityItem = {
  id: string;
  type: "job_created" | "offer_created" | "offer_accepted" | "job_completed" | "appointment_scheduled" | "provider_applied";
  title: string;
  detail: string;
  time: string;
};

export type TodaySummary = {
  jobsCreated: number;
  offersMade: number;
  appointmentsScheduled: number;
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
  onboardingFunnel: OnboardingFunnel;
  todaySummary: TodaySummary;
  recentActivity: ActivityItem[];
};

export const getDashboardStats = cache(async (): Promise<DashboardStats> => {
  const supabase = await getSupabaseAdminClient();
  if (!supabase) throw new Error("Supabase baglantisi kurulamadi.");

  const [aggregatesRes, recentActivityRes] = await Promise.all([
    supabase.rpc("get_admin_dashboard_aggregates"),
    supabase.rpc("get_admin_recent_activity", { p_limit: 10 }),
  ]);

  if (aggregatesRes.error) throw new Error(aggregatesRes.error.message);
  if (recentActivityRes.error) throw new Error(recentActivityRes.error.message);

  const agg = aggregatesRes.data as Record<string, unknown> | null;
  const todaySummaryRaw = (agg?.todaySummary as Record<string, number>) || { jobsCreated: 0, offersMade: 0, appointmentsScheduled: 0 };
  const jobBreakdownRaw = (agg?.jobBreakdown as Record<string, number>) || { pending: 0, inProgress: 0, completed: 0, cancelled: 0 };
  const funnelRaw = (agg?.onboardingFunnel as Record<string, number>) || { total: 0, pending: 0, needsRevision: 0, approved: 0, rejected: 0 };

  const recentActivity: ActivityItem[] = ((recentActivityRes.data || []) as Array<Record<string, unknown>>).map(
    (row) => ({
      id: (row.id as string) || "",
      type: (row.activity_type as ActivityItem["type"]) || "job_created",
      title: (row.title as string) || "",
      detail: (row.detail as string) || "",
      time: (row.created_at as string) || "",
    }),
  );

  return {
    totalUsers: (agg?.totalUsers as number) || 0,
    pendingProviders: (agg?.pendingProviders as number) || 0,
    activeJobs: (agg?.activeJobs as number) || 0,
    totalCommission: (agg?.totalCommission as number) || 0,
    newUsersThisMonth: (agg?.newUsersThisMonth as number) || 0,
    completedJobsThisMonth: (agg?.completedJobsThisMonth as number) || 0,
    jobBreakdown: {
      pending: jobBreakdownRaw.pending || 0,
      inProgress: jobBreakdownRaw.inProgress || 0,
      completed: jobBreakdownRaw.completed || 0,
      cancelled: jobBreakdownRaw.cancelled || 0,
    },
    categoryDistribution: (agg?.categoryDistribution as CategoryDistribution[]) || [],
    onboardingFunnel: {
      total: funnelRaw.total || 0,
      pending: funnelRaw.pending || 0,
      needsRevision: funnelRaw.needsRevision || 0,
      approved: funnelRaw.approved || 0,
      rejected: funnelRaw.rejected || 0,
    },
    todaySummary: {
      jobsCreated: todaySummaryRaw.jobsCreated || 0,
      offersMade: todaySummaryRaw.offersMade || 0,
      appointmentsScheduled: todaySummaryRaw.appointmentsScheduled || 0,
    },
    recentActivity,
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
