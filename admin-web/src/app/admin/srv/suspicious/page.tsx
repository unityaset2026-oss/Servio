import { getSuspiciousTransactions } from "@/lib/data/srv";
import { SuspiciousTable } from "./suspicious-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function SuspiciousPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: transactions, total } = await getSuspiciousTransactions(page);
  return (
    <SuspiciousTable transactions={transactions} total={total} page={page} />
  );
}
