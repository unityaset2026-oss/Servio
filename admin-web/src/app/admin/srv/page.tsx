import { getSrvTransactions, getSrvStats } from "@/lib/data/srv";
import { SrvTable } from "./srv-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function SrvPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const [{ data: transactions, total }, stats] = await Promise.all([
    getSrvTransactions(page),
    getSrvStats(),
  ]);
  return (
    <SrvTable
      transactions={transactions}
      total={total}
      page={page}
      stats={stats}
    />
  );
}
