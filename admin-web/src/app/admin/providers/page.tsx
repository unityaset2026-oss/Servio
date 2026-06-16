import { getProviders } from "@/lib/data/providers";
import { ProviderTable } from "./provider-table";

export default async function ProvidersPage() {
  const providers = await getProviders();
  return <ProviderTable providers={providers} />;
}
