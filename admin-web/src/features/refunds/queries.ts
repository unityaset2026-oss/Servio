import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import type { RefundItem, RefundStatus, RefundReason } from "./mock-data";

export async function fetchRefunds(): Promise<RefundItem[]> {
  const supabase = getSupabaseBrowserClient();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from("refund_requests")
    .select(`
      id,
      job_id,
      reason,
      amount,
      status,
      created_at,
      admin_note,
      job:jobs!job_id(title, description, provider:provider_profiles(id, profiles(full_name))),
      customer:profiles!requested_by(id, full_name)
    `)
    .order("created_at", { ascending: false });

  if (error) {
    console.error("Error fetching refunds:", {
      message: error.message,
      details: error.details,
      hint: error.hint,
      code: error.code,
    });
    return [];
  }

  return data.map((ref: any) => ({
    id: ref.id,
    jobId: ref.job_id || "",
    jobDescription: ref.job?.title || ref.job?.description || "",
    userName: ref.customer?.full_name || "Bilinmiyor",
    userId: ref.customer?.id || "",
    amount: Number(ref.amount),
    reason: mapReason(ref.reason),
    reasonDetail: ref.admin_note || "",
    status: mapStatus(ref.status),
    date: new Date(ref.created_at).toLocaleString("tr-TR"),
    providerName: ref.job?.provider?.profiles?.full_name || "-",
  }));
}

function mapStatus(status: string): RefundStatus {
  switch (status) {
    case "pending": return "pending";
    case "approved": return "approved";
    case "rejected": return "rejected";
    case "processing": return "processing";
    default: return "pending";
  }
}

function mapReason(reason: string): RefundReason {
  // Map based on your DB values
  switch (reason) {
    case "hizmet_alinamadi": return "hizmet_alnamadi";
    case "hizmet_eksik": return "hizmet_eksik";
    case "fiyat_uyusmazligi": return "fiyat_uyusmazligi";
    case "cift_odeme": return "cift_odeme";
    default: return "diger";
  }
}
