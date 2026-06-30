import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import type { PaginatedResult } from "./jobs";

const PAGE_SIZE = 20;

export type ReviewTargetFilter = "all" | "provider" | "customer" | "hidden";
export type ReviewTargetType = "provider" | "customer";

export type ReviewModerationItem = {
  id: string;
  jobId: string;
  jobTitle: string;
  reviewerId: string;
  reviewerName: string;
  revieweeId: string;
  revieweeName: string;
  providerId: string | null;
  providerTitle: string | null;
  targetType: ReviewTargetType;
  rating: number;
  comment: string | null;
  createdAt: string;
  hiddenAt: string | null;
  moderationNote: string | null;
};

type ReviewRow = {
  id: string;
  job_id: string;
  reviewer_id: string;
  reviewee_id: string;
  provider_id: string | null;
  target_type: ReviewTargetType;
  rating: number;
  comment: string | null;
  created_at: string | null;
  hidden_at: string | null;
  moderation_note: string | null;
  jobs?: { title: string | null } | null;
  reviewer?: { full_name: string | null } | null;
  reviewee?: { full_name: string | null } | null;
  provider_profiles?: { title: string | null } | null;
};

function formatDate(value: string | null): string {
  if (!value) return "-";
  return new Date(value).toLocaleString("tr-TR");
}

function mapReview(row: ReviewRow): ReviewModerationItem {
  return {
    id: row.id,
    jobId: row.job_id,
    jobTitle: row.jobs?.title || "Is bulunamadi",
    reviewerId: row.reviewer_id,
    reviewerName: row.reviewer?.full_name || "Bilinmeyen kullanici",
    revieweeId: row.reviewee_id,
    revieweeName: row.reviewee?.full_name || "Bilinmeyen kullanici",
    providerId: row.provider_id,
    providerTitle: row.provider_profiles?.title || null,
    targetType: row.target_type,
    rating: row.rating,
    comment: row.comment,
    createdAt: formatDate(row.created_at),
    hiddenAt: row.hidden_at ? formatDate(row.hidden_at) : null,
    moderationNote: row.moderation_note,
  };
}

export const getReviews = cache(async (
  page = 1,
  filter: ReviewTargetFilter = "all",
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<ReviewModerationItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  let query = adminClient
    .from("reviews")
    .select(`
      id,
      job_id,
      reviewer_id,
      reviewee_id,
      provider_id,
      target_type,
      rating,
      comment,
      created_at,
      hidden_at,
      moderation_note,
      jobs:job_id(title),
      reviewer:reviewer_id(full_name),
      reviewee:reviewee_id(full_name),
      provider_profiles:provider_id(title)
    `, { count: "exact", head: false });

  if (filter === "hidden") {
    query = query.not("hidden_at", "is", null);
  } else {
    query = query.is("hidden_at", null);
    if (filter !== "all") {
      query = query.eq("target_type", filter);
    }
  }

  const { data, count, error } = await query
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);

  return {
    data: ((data || []) as unknown as ReviewRow[]).map(mapReview),
    total: count ?? 0,
  };
});

export const getReviewStats = cache(async () => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const { data, error } = await adminClient
    .from("reviews")
    .select("target_type, hidden_at");

  if (error) throw new Error(error.message);

  const rows = (data || []) as Array<{
    target_type: ReviewTargetType;
    hidden_at: string | null;
  }>;

  return {
    provider: rows.filter((r) => r.target_type === "provider" && !r.hidden_at).length,
    customer: rows.filter((r) => r.target_type === "customer" && !r.hidden_at).length,
    hidden: rows.filter((r) => !!r.hidden_at).length,
    visible: rows.filter((r) => !r.hidden_at).length,
  };
});
