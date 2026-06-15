import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import type { TransactionItem, TransactionStatus } from "./mock-data";

export async function fetchTransactions(): Promise<TransactionItem[]> {
  const supabase = getSupabaseBrowserClient();
  if (!supabase) return [];

  const { data, error } = await supabase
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

  if (error) {
    console.error("Error fetching transactions:", {
      message: error.message,
      details: error.details,
      hint: error.hint,
      code: error.code,
    });
    return [];
  }

  return data.map((txn: any) => ({
    id: txn.id,
    userId: txn.customer?.id || "",
    userName: txn.customer?.full_name || "Bilinmiyor",
    amount: Number(txn.amount),
    commission: Number(txn.commission_amount),
    status: mapStatus(txn.payment_status),
    date: new Date(txn.created_at).toLocaleString("tr-TR"),
    jobId: txn.job_id || "",
    paymentMethod: "Iyzico", // Defaulting as we use Iyzico
  }));
}

function mapStatus(status: string): TransactionStatus {
  switch (status) {
    case "success": return "successful";
    case "pending": return "pending";
    case "failed": return "failed";
    case "refunded": return "refunded";
    default: return "pending";
  }
}
