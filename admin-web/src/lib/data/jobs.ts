import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { JobItem } from "@/features/jobs/mock-data";

export type PaginatedResult<T> = { data: T[]; total: number };

const PAGE_SIZE = 20;

function mapStatus(status: string): JobItem["status"] {
  switch (status) {
    case "in_progress": return "in_progress";
    case "completed": return "completed";
    case "cancelled": return "cancelled";
    default: return "pending";
  }
}

function mapRow(job: Record<string, unknown>): JobItem {
  return {
    id: job.id as string,
    providerName: "-",
    customerName:
      (job.customer as Record<string, unknown> | undefined)?.full_name as string || "Bilinmiyor",
    category: (((job.category as Record<string, unknown> | undefined)?.name as string) || "Diger") as JobItem["category"],
    status: mapStatus(job.status as string),
    amount: (job.budget_max as number) || 0,
    date: new Date(job.created_at as string).toISOString().split("T")[0],
    city: (job.city as string) || "",
    address: (job.address as string) || "",
    description: (job.description as string) || (job.title as string) || "",
    timeline: [],
  };
}

export const getJobs = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<JobItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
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
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);

  return { data: (data || []).map(mapRow), total: count ?? 0 };
});
