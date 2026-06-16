import { getOffers } from "@/lib/data/offers";
import { OfferTable } from "./offer-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function OffersPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: offers, total } = await getOffers(page);
  return <OfferTable offers={offers} total={total} page={page} />;
}
