import { getSrvPromotions } from "@/lib/data/srv";
import { PromotionTable } from "./promotion-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function PromotionsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: promotions, total } = await getSrvPromotions(page);
  return <PromotionTable promotions={promotions} total={total} page={page} />;
}
