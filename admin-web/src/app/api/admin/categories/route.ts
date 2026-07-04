import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { parsePaginationParams } from "@/lib/api/pagination";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getCategories } from "@/lib/data/categories";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const pagination = parsePaginationParams(request.nextUrl.searchParams);
    if (pagination instanceof NextResponse) return pagination;

    const categories = await getCategories(pagination.page, pagination.pageSize);
    return NextResponse.json(categories);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
