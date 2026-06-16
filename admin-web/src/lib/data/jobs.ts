import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { JobItem, JobTimelineEntry } from "@/features/jobs/mock-data";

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

type OfferRow = {
  job_id: string;
  status: string;
  price: number;
  created_at: string;
  provider_profiles: {
    profiles: {
      full_name: string | null;
    };
  } | null;
};

function buildTimeline(
  jobCreatedAt: string,
  offers: OfferRow[],
): JobTimelineEntry[] {
  const entries: JobTimelineEntry[] = [];

  // Job creation entry
  entries.push({
    date: new Date(jobCreatedAt).toISOString().replace("T", " ").slice(0, 16),
    status: "olusturuldu",
    note: "Musteri is talebi olusturdu",
  });

  // Offer entries sorted by date
  const sortedOffers = [...offers].sort(
    (a, b) => new Date(a.created_at).getTime() - new Date(b.created_at).getTime(),
  );

  for (const offer of sortedOffers) {
    const providerName =
      offer.provider_profiles?.profiles?.full_name || "Bilinmiyor";
    const date = new Date(offer.created_at).toISOString().replace("T", " ").slice(0, 16);

    entries.push({
      date,
      status: "teklif_verildi",
      note: `${providerName} teklif verdi: ${offer.price.toLocaleString("tr-TR")} TL`,
    });

    if (offer.status === "accepted") {
      entries.push({
        date,
        status: "onaylandi",
        note: "Teklif onaylandi ve is basladi",
      });
    } else if (offer.status === "rejected") {
      entries.push({
        date,
        status: "reddedildi",
        note: `Teklif muster tarafindan reddedildi`,
      });
    } else if (offer.status === "cancelled") {
      entries.push({
        date,
        status: "iptal_edildi",
        note: `Teklif iptal edildi`,
      });
    }
  }

  // Sort all entries newest first (reverse chronological) for display
  entries.sort(
    (a, b) => new Date(b.date).getTime() - new Date(a.date).getTime(),
  );

  return entries;
}

function getAcceptedOfferName(offers: OfferRow[]): string {
  const accepted = offers.find((o) => o.status === "accepted");
  if (accepted?.provider_profiles?.profiles?.full_name) {
    return accepted.provider_profiles.profiles.full_name;
  }
  // Fallback: latest offer provider name
  if (offers.length > 0) {
    const last = offers[offers.length - 1];
    if (last.provider_profiles?.profiles?.full_name) {
      return last.provider_profiles.profiles.full_name;
    }
  }
  return "-";
}

function mapRow(
  job: Record<string, unknown>,
  offersByJob: Map<string, OfferRow[]>,
): JobItem {
  const jobId = job.id as string;
  const jobOffers = offersByJob.get(jobId) || [];
  const createdAt = job.created_at as string;

  return {
    id: jobId,
    providerName: getAcceptedOfferName(jobOffers),
    customerName:
      (job.customer as Record<string, unknown> | undefined)?.full_name as string || "Bilinmiyor",
    category: (((job.category as Record<string, unknown> | undefined)?.name as string) || "Diger") as JobItem["category"],
    status: mapStatus(job.status as string),
    amount: (job.budget_max as number) || 0,
    date: new Date(createdAt).toISOString().split("T")[0],
    city: (job.city as string) || "",
    address: (job.address as string) || "",
    description: (job.description as string) || (job.title as string) || "",
    timeline: buildTimeline(createdAt, jobOffers),
  };
}

async function fetchOffers(
  jobIds: string[],
): Promise<Map<string, OfferRow[]>> {
  const map = new Map<string, OfferRow[]>();
  if (jobIds.length === 0) return map;

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) return map;

  const { data, error } = await adminClient
    .from("offers")
    .select(`
      job_id,
      status,
      price,
      created_at,
      provider_profiles!provider_id(
        profiles!profile_id(full_name)
      )
    `)
    .in("job_id", jobIds)
    .order("created_at", { ascending: false });

  if (error || !data) return map;

  for (const offer of data as unknown as OfferRow[]) {
    const existing = map.get(offer.job_id) || [];
    existing.push(offer);
    map.set(offer.job_id, existing);
  }

  return map;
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

  const jobs = data || [];
  const jobIds = jobs.map((j) => j.id as string);
  const offersByJob = await fetchOffers(jobIds);

  return {
    data: jobs.map((job) => mapRow(job as Record<string, unknown>, offersByJob)),
    total: count ?? 0,
  };
});
