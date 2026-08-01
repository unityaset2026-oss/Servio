import { getSrvWallets } from "@/lib/data/srv";
import { WalletTable } from "./wallet-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function WalletsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: wallets, total } = await getSrvWallets(page);
  return <WalletTable wallets={wallets} total={total} page={page} />;
}
