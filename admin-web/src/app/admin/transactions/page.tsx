import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { transactions as mockTransactions, type TransactionItem } from "@/features/transactions/mock-data";
import { TransactionTable } from "./transaction-table";

export default async function TransactionsPage() {
  const adminClient = await getSupabaseAdminClient();
  let transactions: TransactionItem[] = mockTransactions;

  if (adminClient) {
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

    if (!error && data && data.length > 0) {
      transactions = data.map((txn: Record<string, unknown>) => ({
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
      })) as TransactionItem[];
    }
  }

  return <TransactionTable transactions={transactions} />;
}

function mapStatus(status: string): TransactionItem["status"] {
  switch (status) {
    case "success": return "successful";
    case "pending": return "pending";
    case "failed": return "failed";
    case "refunded": return "refunded";
    default: return "pending";
  }
}
