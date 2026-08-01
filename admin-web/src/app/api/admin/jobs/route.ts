import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { parsePaginationParams } from "@/lib/api/pagination";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getJobs } from "@/lib/data/jobs";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const pagination = parsePaginationParams(request.nextUrl.searchParams);
    if (pagination instanceof NextResponse) return pagination;

    const jobs = await getJobs(pagination.page, pagination.pageSize);
    return NextResponse.json(jobs);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
