import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { parsePaginationParams } from "@/lib/api/pagination";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getSrvTransactions } from "@/lib/data/srv";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const url = request.nextUrl;
    const pagination = parsePaginationParams(url.searchParams);
    if (pagination instanceof NextResponse) return pagination;

    const status = url.searchParams.get("status") || undefined;
    const type = url.searchParams.get("type") || undefined;

    const filters: { status?: string; type?: string } = {};
    if (status) filters.status = status;
    if (type) filters.type = type;

    const result = await getSrvTransactions(
      pagination.page,
      pagination.pageSize,
      filters,
    );
    return NextResponse.json(result);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
