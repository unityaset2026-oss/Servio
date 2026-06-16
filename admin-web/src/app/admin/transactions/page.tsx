import { getTransactions, getTransactionAggregates } from "@/lib/data/transactions";
import { TransactionTable } from "./transaction-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function TransactionsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const [{ data: transactions, total }, aggregates] = await Promise.all([
    getTransactions(page),
    getTransactionAggregates(),
  ]);
  return <TransactionTable transactions={transactions} total={total} page={page} aggregates={aggregates} />;
}
