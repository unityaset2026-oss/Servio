import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { parsePaginationParams } from "@/lib/api/pagination";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getSrvPromotions } from "@/lib/data/srv";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const url = request.nextUrl;
    const pagination = parsePaginationParams(url.searchParams);
    if (pagination instanceof NextResponse) return pagination;

    const status = url.searchParams.get("status") || undefined;

    const filters: { status?: string } = {};
    if (status) filters.status = status;

    const result = await getSrvPromotions(
      pagination.page,
      pagination.pageSize,
      filters,
    );
    return NextResponse.json(result);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
