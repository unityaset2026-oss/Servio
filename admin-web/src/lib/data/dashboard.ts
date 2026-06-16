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

  const now = new Date();
  const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1).toISOString();
  const todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate()).toISOString();

  const [
    usersRes, providersRes, jobsRes,
    newUsersRes, completedJobsRes,
    todayJobsRes, todayOffersRes, todayApptsRes,
    aggregatesRes,
    recentJobsRes, recentOffersRes, recentApptsRes,
  ] = await Promise.all([
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("provider_profiles").select("id", { count: "exact", head: true }).eq("verification_status", "pending"),
    supabase.from("jobs").select("id", { count: "exact", head: true }).in("status", ["pending", "in_progress"]),
    supabase.from("profiles").select("id", { count: "exact", head: true }).gte("created_at", startOfMonth),
    supabase.from("jobs").select("id", { count: "exact", head: true }).eq("status", "completed").gte("created_at", startOfMonth),
    // Today
    supabase.from("jobs").select("id", { count: "exact", head: true }).gte("created_at", todayStart),
    supabase.from("offers").select("id", { count: "exact", head: true }).gte("created_at", todayStart),
    supabase.from("appointments").select("id", { count: "exact", head: true }).gte("scheduled_at", todayStart),
    // Server-side aggregates (RPC replaces client-side row fetching)
    supabase.rpc("get_admin_dashboard_aggregates"),
    // Recent activity
    supabase.from("jobs").select("id, title, created_at, profiles!customer_id(full_name)").order("created_at", { ascending: false }).limit(5),
    supabase.from("offers").select("id, price, created_at, provider_profiles!provider_id(profiles!profile_id(full_name)), jobs!job_id(title)").order("created_at", { ascending: false }).limit(5),
    supabase.from("appointments").select("id, scheduled_at, created_at, profiles!customer_id(full_name), provider_profiles!provider_id(profiles!profile_id(full_name))").order("created_at", { ascending: false }).limit(5),
  ]);

  // Server-side aggregates
  const agg = aggregatesRes.data as Record<string, unknown> | null;

  const totalCommission = (agg?.totalCommission as number) || 0;

  const jobBreakdown = (agg?.jobBreakdown as Record<string, number>) || { pending: 0, inProgress: 0, completed: 0, cancelled: 0 };
  const breakdown: JobBreakdown = {
    pending: jobBreakdown.pending || 0,
    inProgress: jobBreakdown.inProgress || 0,
    completed: jobBreakdown.completed || 0,
    cancelled: jobBreakdown.cancelled || 0,
  };

  const categoryDistribution: CategoryDistribution[] = (agg?.categoryDistribution as Array<{ name: string; count: number }>) || [];

  const funnelRaw = (agg?.onboardingFunnel as Record<string, number>) || { total: 0, pending: 0, needsRevision: 0, approved: 0, rejected: 0 };
  const funnel: OnboardingFunnel = {
    total: funnelRaw.total || 0,
    pending: funnelRaw.pending || 0,
    needsRevision: funnelRaw.needsRevision || 0,
    approved: funnelRaw.approved || 0,
    rejected: funnelRaw.rejected || 0,
  };

  // Recent activity (combined and sorted)
  const activities: ActivityItem[] = [];

  if (recentJobsRes.data) {
    for (const j of recentJobsRes.data as Array<Record<string, unknown>>) {
      const customer = j.profiles as Record<string, unknown> | undefined;
      activities.push({
        id: `job-${j.id}`,
        type: "job_created",
        title: "Yeni is olusturuldu",
        detail: `${(customer?.full_name as string) || "Bilinmiyor"} — ${(j.title as string) || ""}`,
        time: (j.created_at as string) || "",
      });
    }
  }

  if (recentOffersRes.data) {
    for (const o of recentOffersRes.data as Array<Record<string, unknown>>) {
      const pp = o.provider_profiles as Record<string, unknown> | undefined;
      const profile = pp?.profiles as Record<string, unknown> | undefined;
      const job = o.jobs as Record<string, unknown> | undefined;
      activities.push({
        id: `offer-${o.id}`,
        type: "offer_created",
        title: "Yeni teklif verildi",
        detail: `${(profile?.full_name as string) || "Bilinmiyor"} — ${formatCurrency(Number(o.price))} TL — ${(job?.title as string) || ""}`,
        time: (o.created_at as string) || "",
      });
    }
  }

  if (recentApptsRes.data) {
    for (const a of recentApptsRes.data as Array<Record<string, unknown>>) {
      const customer = a.profiles as Record<string, unknown> | undefined;
      const pp = a.provider_profiles as Record<string, unknown> | undefined;
      const profile = pp?.profiles as Record<string, unknown> | undefined;
      activities.push({
        id: `appt-${a.id}`,
        type: "appointment_scheduled",
        title: "Randevu planlandi",
        detail: `${(customer?.full_name as string) || "Bilinmiyor"} ↔ ${(profile?.full_name as string) || "Bilinmiyor"}`,
        time: (a.created_at as string) || "",
      });
    }
  }

  activities.sort((a, b) => new Date(b.time).getTime() - new Date(a.time).getTime());
  const recentActivity = activities.slice(0, 10);

  return {
    totalUsers: usersRes.count || 0,
    pendingProviders: providersRes.count || 0,
    activeJobs: jobsRes.count || 0,
    totalCommission,
    newUsersThisMonth: newUsersRes.count || 0,
    completedJobsThisMonth: completedJobsRes.count || 0,
    jobBreakdown: breakdown,
    categoryDistribution,
    onboardingFunnel: funnel,
    todaySummary: {
      jobsCreated: todayJobsRes.count || 0,
      offersMade: todayOffersRes.count || 0,
      appointmentsScheduled: todayApptsRes.count || 0,
    },
    recentActivity,
  };
});

function formatCurrency(n: number): string {
  return new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(n);
}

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
