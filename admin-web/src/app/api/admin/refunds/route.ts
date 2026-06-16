import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getRefunds } from "@/lib/data/refunds";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const page = Number(request.nextUrl.searchParams.get("page")) || 1;
    const refunds = await getRefunds(page);
    return NextResponse.json(refunds);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
