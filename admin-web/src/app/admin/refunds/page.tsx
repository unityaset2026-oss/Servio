import { getRefunds, getRefundAggregates } from "@/lib/data/refunds";
import { RefundTable } from "./refund-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function RefundsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const [{ data: refunds, total }, aggregates] = await Promise.all([
    getRefunds(page),
    getRefundAggregates(),
  ]);
  return <RefundTable refunds={refunds} total={total} page={page} aggregates={aggregates} />;
}
