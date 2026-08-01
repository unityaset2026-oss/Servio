import { getSrvCampaigns } from "@/lib/data/srv";
import { CampaignTable } from "./campaign-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function CampaignsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: campaigns, total } = await getSrvCampaigns(page);
  return <CampaignTable campaigns={campaigns} total={total} page={page} />;
}
