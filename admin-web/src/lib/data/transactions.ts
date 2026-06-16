import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { TransactionItem } from "@/features/transactions/mock-data";

function mapStatus(status: string): TransactionItem["status"] {
  switch (status) {
    case "success": return "successful";
    case "pending": return "pending";
    case "failed": return "failed";
    case "refunded": return "refunded";
    default: return "pending";
  }
}

function mapRow(txn: Record<string, unknown>): TransactionItem {
  return {
    id: txn.id as string,
    userId: (txn.customer as Record<string, unknown> | undefined)?.id as string || "",
    userName:
      ((txn.customer as Record<string, unknown> | undefined)?.full_name as string) || "Bilinmiyor",
    amount: Number(txn.amount),
    commission: Number(txn.commission_amount),
    status: mapStatus(txn.payment_status as string),
    date: new Date(txn.created_at as string).toLocaleString("tr-TR"),
    jobId: (txn.job_id as string) || "",
    paymentMethod: "Iyzico",
  };
}

export const getTransactions = cache(async (): Promise<TransactionItem[]> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const { data, error } = await adminClient
    .from("transactions")
    .select(`
      id,
      amount,
      commission_amount,
      payment_status,
      created_at,
      job_id,
      customer:profiles!customer_id(id, full_name)
    `)
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);
  if (!data) return [];

  return data.map(mapRow);
});
