import { NextResponse } from "next/server";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { transactions as mockTransactions } from "@/features/transactions/mock-data";
import type { TransactionStatus } from "@/features/transactions/mock-data";

export async function GET() {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return NextResponse.json(mockTransactions);
  }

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

  if (error || !data || data.length === 0) {
    return NextResponse.json(mockTransactions);
  }

  const txns = data.map((txn: Record<string, unknown>) => ({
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
  }));

  return NextResponse.json(txns);
}

function mapStatus(status: string): TransactionStatus {
  switch (status) {
    case "success":
      return "successful";
    case "pending":
      return "pending";
    case "failed":
      return "failed";
    case "refunded":
      return "refunded";
    default:
      return "pending";
  }
}
