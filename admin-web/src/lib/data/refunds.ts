import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { PaginatedResult } from "./jobs";
import type { RefundItem } from "@/features/refunds/mock-data";

const PAGE_SIZE = 20;

function mapStatus(status: string): RefundItem["status"] {
  switch (status) {
    case "approved": return "approved";
    case "rejected": return "rejected";
    case "processing": return "processing";
    default: return "pending";
  }
}

function mapReason(reason: string): RefundItem["reason"] {
  switch (reason) {
    case "hizmet_alinamadi": return "hizmet_alnamadi";
    case "hizmet_eksik": return "hizmet_eksik";
    case "fiyat_uyusmazligi": return "fiyat_uyusmazligi";
    case "cift_odeme": return "cift_odeme";
    default: return "diger";
  }
}

function mapRow(ref: Record<string, unknown>): RefundItem {
  return {
    id: ref.id as string,
    jobId: (ref.job_id as string) || "",
    jobDescription:
      ((ref.job as Record<string, unknown> | undefined)?.title as string) ||
      ((ref.job as Record<string, unknown> | undefined)?.description as string) ||
      "",
    userName:
      ((ref.customer as Record<string, unknown> | undefined)?.full_name as string) || "Bilinmiyor",
    userId: (ref.customer as Record<string, unknown> | undefined)?.id as string || "",
    amount: Number(ref.amount),
    reason: mapReason(ref.reason as string),
    reasonDetail: (ref.admin_note as string) || "",
    status: mapStatus(ref.status as string),
    date: new Date(ref.created_at as string).toLocaleString("tr-TR"),
    providerName: "-",
  };
}

export type RefundAggregates = {
  totalCount: number;
  pendingCount: number;
  totalAmount: number;
  approvedAmount: number;
};

export const getRefundAggregates = cache(async (): Promise<RefundAggregates> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) return { totalCount: 0, pendingCount: 0, totalAmount: 0, approvedAmount: 0 };

  const { data, error } = await adminClient
    .from("refund_requests")
    .select("amount, status");

  if (error || !data) return { totalCount: 0, pendingCount: 0, totalAmount: 0, approvedAmount: 0 };

  const rows = data as Array<{ amount: number; status: string }>;
  return {
    totalCount: rows.length,
    pendingCount: rows.filter((r) => r.status === "pending").length,
    totalAmount: rows.reduce((sum, r) => sum + Number(r.amount), 0),
    approvedAmount: rows.filter((r) => r.status === "approved").reduce((sum, r) => sum + Number(r.amount), 0),
  };
});

export const getRefunds = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<RefundItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
    .from("refund_requests")
    .select(`
      id,
      job_id,
      reason,
      amount,
      status,
      created_at,
      admin_note,
      job:jobs!job_id(title, description),
      customer:profiles!requested_by(id, full_name)
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  return { data: data.map(mapRow), total: count ?? 0 };
});
