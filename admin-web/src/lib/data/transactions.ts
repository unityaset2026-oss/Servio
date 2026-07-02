import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import type { PaginatedResult } from "./jobs";
import type { TransactionItem } from "@/types/admin-domain";

const PAGE_SIZE = 20;

function mapStatus(status: string): TransactionItem["status"] {
  switch (status) {
    case "paid":
    case "transferred":
      return "successful";
    case "pending": return "pending";
    case "failed": return "failed";
    case "refunded":
    case "partially_refunded":
      return "refunded";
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

export type TransactionAggregates = {
  totalRevenue: number;
  totalCommission: number;
  pendingCount: number;
  successfulCount: number;
};

export const getTransactionAggregates = cache(async (): Promise<TransactionAggregates> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const { data, error } = await adminClient
    .from("transactions")
    .select("amount, commission_amount, payment_status");

  if (error) throw new Error(error.message);
  if (!data) throw new Error("Transaction aggregate verisi alinamadi.");

  const rows = data as Array<{ amount: number; commission_amount: number; payment_status: string }>;
  return {
    totalRevenue: rows.reduce((sum, t) => sum + Number(t.amount), 0),
    totalCommission: rows.reduce((sum, t) => sum + Number(t.commission_amount), 0),
    pendingCount: rows.filter((t) => t.payment_status === "pending").length,
    successfulCount: rows.filter((t) =>
      t.payment_status === "paid" || t.payment_status === "transferred",
    ).length,
  };
});

export const getTransactions = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<TransactionItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
    .from("transactions")
    .select(`
      id,
      amount,
      commission_amount,
      payment_status,
      created_at,
      job_id,
      customer:profiles!customer_id(id, full_name)
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  return { data: data.map(mapRow), total: count ?? 0 };
});
