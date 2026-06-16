import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getTransactions } from "@/lib/data/transactions";

export async function GET() {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const transactions = await getTransactions();
    return NextResponse.json(transactions);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
