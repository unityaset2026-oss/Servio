import { getRefunds } from "@/lib/data/refunds";
import { RefundTable } from "./refund-table";

export default async function RefundsPage() {
  const refunds = await getRefunds();
  return <RefundTable refunds={refunds} />;
}
