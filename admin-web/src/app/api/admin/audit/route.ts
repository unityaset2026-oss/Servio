import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { parsePaginationParams } from "@/lib/api/pagination";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getAdminAuditLogs } from "@/lib/data/admin-audit";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const pagination = parsePaginationParams(request.nextUrl.searchParams);
    if (pagination instanceof NextResponse) return pagination;

    const logs = await getAdminAuditLogs(pagination.page, pagination.pageSize);
    return NextResponse.json(logs);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
