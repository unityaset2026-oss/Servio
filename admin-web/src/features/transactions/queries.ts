import { transactions as mockTransactions, type TransactionItem } from "./mock-data";

export async function fetchTransactions(): Promise<TransactionItem[]> {
  try {
    const res = await fetch("/api/admin/transactions");
    if (!res.ok) return mockTransactions;
    const data = await res.json();
    if (!Array.isArray(data) || data.length === 0) return mockTransactions;
    return data;
  } catch {
    return mockTransactions;
  }
}
