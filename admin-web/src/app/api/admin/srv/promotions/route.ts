import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getSrvPromotions } from "@/lib/data/srv";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const url = request.nextUrl;
    const page = Number(url.searchParams.get("page")) || 1;
    const status = url.searchParams.get("status") || undefined;

    const filters: { status?: string } = {};
    if (status) filters.status = status;

    const result = await getSrvPromotions(page, undefined, filters);
    return NextResponse.json(result);
  } catch (error) {
    return NextResponse.json(
      { error: (error as Error).message },
      { status: 500 },
    );
  }
}
