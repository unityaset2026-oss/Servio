import { getProviders } from "@/lib/data/providers";
import { ProviderTable } from "./provider-table";

type Props = {
  searchParams: Promise<{ page?: string }>;
};

export default async function ProvidersPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: providers, total } = await getProviders(page);

  return <ProviderTable providers={providers} total={total} page={page} />;
}
