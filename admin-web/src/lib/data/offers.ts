import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { PaginatedResult } from "./jobs";

export type OfferStatus = "pending" | "accepted" | "rejected" | "cancelled";

export type OfferItem = {
  id: string;
  jobId: string;
  jobTitle: string;
  providerName: string;
  price: number;
  estimatedDuration: string;
  status: OfferStatus;
  date: string;
  description: string;
};

export function offerStatusTone(status: OfferStatus): "pending" | "approved" | "danger" | "revision" {
  switch (status) {
    case "accepted": return "approved";
    case "rejected": return "danger";
    case "cancelled": return "danger";
    default: return "pending";
  }
}

export function offerStatusLabel(status: OfferStatus): string {
  switch (status) {
    case "pending": return "Beklemede";
    case "accepted": return "Kabul Edildi";
    case "rejected": return "Reddedildi";
    case "cancelled": return "Iptal";
    default: return "Beklemede";
  }
}

function mapRow(offer: Record<string, unknown>): OfferItem {
  const job = offer.jobs as Record<string, unknown> | undefined;
  const pp = offer.provider_profiles as Record<string, unknown> | undefined;
  const profile = (pp?.profiles as Record<string, unknown> | undefined);

  return {
    id: offer.id as string,
    jobId: (offer.job_id as string) || "",
    jobTitle: (job?.title as string) || (job?.description as string) || "",
    providerName: (profile?.full_name as string) || "Bilinmiyor",
    price: Number(offer.price),
    estimatedDuration: (offer.estimated_duration as string) || "",
    status: (offer.status as OfferStatus) || "pending",
    date: new Date(offer.created_at as string).toLocaleString("tr-TR"),
    description: (offer.description as string) || "",
  };
}

const PAGE_SIZE = 20;

export const getOffers = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<OfferItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
    .from("offers")
    .select(`
      id,
      job_id,
      price,
      status,
      description,
      estimated_duration,
      created_at,
      jobs!job_id(title, description),
      provider_profiles!provider_id(
        profiles!profile_id(full_name)
      )
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  return {
    data: (data as unknown as Record<string, unknown>[]).map(mapRow),
    total: count ?? 0,
  };
});
