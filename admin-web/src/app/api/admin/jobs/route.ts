import { NextResponse } from "next/server";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { jobs as mockJobs } from "@/features/jobs/mock-data";
import type { JobStatus } from "@/features/jobs/mock-data";

export async function GET() {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return NextResponse.json(mockJobs);
  }

  const { data, error } = await adminClient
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

  if (error || !data || data.length === 0) {
    return NextResponse.json(mockJobs);
  }

  const jobs = data.map((job: Record<string, unknown>) => ({
    id: job.id as string,
    providerName: "-",
    customerName:
      (job.customer as Record<string, unknown> | undefined)?.full_name as string || "Bilinmiyor",
    category: ((job.category as Record<string, unknown> | undefined)?.name as string) || "Diger",
    status: mapStatus(job.status as string),
    amount: (job.budget_max as number) || 0,
    date: new Date(job.created_at as string).toISOString().split("T")[0],
    city: (job.city as string) || "",
    address: (job.address as string) || "",
    description: (job.description as string) || "",
    timeline: [],
  }));

  return NextResponse.json(jobs);
}

function mapStatus(status: string): JobStatus {
  switch (status) {
    case "pending":
      return "pending";
    case "in_progress":
      return "in_progress";
    case "completed":
      return "completed";
    case "cancelled":
      return "cancelled";
    default:
      return "pending";
  }
}
