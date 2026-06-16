import { getTransactions } from "@/lib/data/transactions";
import { TransactionTable } from "./transaction-table";

export default async function TransactionsPage() {
  const transactions = await getTransactions();
  return <TransactionTable transactions={transactions} />;
}
