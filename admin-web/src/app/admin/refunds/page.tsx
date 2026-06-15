import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { refunds as mockRefunds, type RefundItem } from "@/features/refunds/mock-data";
import { RefundTable } from "./refund-table";

export default async function RefundsPage() {
  const adminClient = await getSupabaseAdminClient();
  let refunds: RefundItem[] = mockRefunds;

  if (adminClient) {
    const { data, error } = await adminClient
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
      `)
      .order("created_at", { ascending: false });

    if (!error && data && data.length > 0) {
      refunds = data.map((ref: Record<string, unknown>) => ({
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
      })) as RefundItem[];
    }
  }

  return <RefundTable refunds={refunds} />;
}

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
