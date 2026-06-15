import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { jobs as mockJobs, type JobItem } from "@/features/jobs/mock-data";
import { JobTable } from "./job-table";

export default async function JobsPage() {
  const adminClient = await getSupabaseAdminClient();
  let jobs: JobItem[] = mockJobs;

  if (adminClient) {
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

    if (!error && data && data.length > 0) {
      jobs = data.map((job: Record<string, unknown>) => ({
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
        description: (job.description as string) || (job.title as string) || "",
        timeline: [],
      })) as JobItem[];
    }
  }

  return <JobTable jobs={jobs} />;
}

function mapStatus(status: string): JobItem["status"] {
  switch (status) {
    case "in_progress": return "in_progress";
    case "completed": return "completed";
    case "cancelled": return "cancelled";
    default: return "pending";
  }
}
