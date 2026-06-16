import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getRefunds } from "@/lib/data/refunds";

export async function GET() {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const refunds = await getRefunds();
    return NextResponse.json(refunds);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
