import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getOffers } from "@/lib/data/offers";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const page = Number(request.nextUrl.searchParams.get("page")) || 1;
    const offers = await getOffers(page);
    return NextResponse.json(offers);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
