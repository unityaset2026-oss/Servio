import { getSupabaseBrowserClient } from "@/lib/supabase/browser";

export async function fetchDashboardStats() {
  const supabase = getSupabaseBrowserClient();
  if (!supabase) return { totalUsers: 0, pendingProviders: 0, activeJobs: 0, totalRevenue: 0 };

  const [usersRes, providersRes, jobsRes, transactionsRes] = await Promise.all([
    supabase.from("profiles").select("id", { count: "exact", head: true }),
    supabase.from("provider_profiles").select("id", { count: "exact", head: true }).eq("is_verified", false),
    supabase.from("jobs").select("id", { count: "exact", head: true }).eq("status", "in_progress"),
    supabase.from("transactions").select("commission_amount").eq("payment_status", "success")
  ]);

  const totalRevenue = transactionsRes.data?.reduce((sum, t) => sum + Number(t.commission_amount), 0) || 0;

  return {
    totalUsers: usersRes.count || 0,
    pendingProviders: providersRes.count || 0,
    activeJobs: jobsRes.count || 0,
    totalRevenue
  };
}
