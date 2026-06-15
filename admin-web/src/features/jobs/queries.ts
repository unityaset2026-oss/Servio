import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import type { JobItem, JobStatus, JobCategory } from "./mock-data";

export async function fetchJobs(): Promise<JobItem[]> {
  const supabase = getSupabaseBrowserClient();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from("jobs")
    .select(`
      id,
      title,
      description,
      status,
      created_at,
      city,
      address,
      budget_max,
      customer:profiles!customer_id(full_name),
      category:categories!category_id(name)
    `)
    .order("created_at", { ascending: false });

  if (error) {
    console.error("Error fetching jobs:", {
      message: error.message,
      details: error.details,
      hint: error.hint,
      code: error.code,
    });
    return [];
  }

  return data.map((job: any) => ({
    id: job.id,
    providerName: "-", // Need to fetch from accepted offer or provider_profiles
    customerName: job.customer?.full_name || "Bilinmiyor",
    category: (job.category?.name || "Diger") as JobCategory,
    status: mapStatus(job.status),
    amount: job.budget_max || 0,
    date: new Date(job.created_at).toISOString().split('T')[0],
    city: job.city || "",
    address: job.address || "",
    description: job.description || "",
    timeline: [], // Simplified
  }));
}

function mapStatus(status: string): JobStatus {
  switch (status) {
    case "pending": return "pending";
    case "in_progress": return "in_progress";
    case "completed": return "completed";
    case "cancelled": return "cancelled";
    default: return "pending";
  }
}
