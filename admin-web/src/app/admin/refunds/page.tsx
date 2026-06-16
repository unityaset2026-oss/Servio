import { getRefunds } from "@/lib/data/refunds";
import { RefundTable } from "./refund-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function RefundsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: refunds, total } = await getRefunds(page);
  return <RefundTable refunds={refunds} total={total} page={page} />;
}
