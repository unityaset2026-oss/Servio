import { NextResponse } from "next/server";

const DEFAULT_PAGE = 1;
const DEFAULT_PAGE_SIZE = 20;
const MAX_PAGE_SIZE = 100;

export type PaginationParams = {
  page: number;
  pageSize: number;
};

export function parsePaginationParams(
  searchParams: URLSearchParams,
): PaginationParams | NextResponse {
  const pageRaw = searchParams.get("page");
  const pageSizeRaw = searchParams.get("pageSize");

  const page = pageRaw ? Number(pageRaw) : DEFAULT_PAGE;
  const pageSize = pageSizeRaw ? Number(pageSizeRaw) : DEFAULT_PAGE_SIZE;

  if (!Number.isInteger(page) || page < 1) {
    return NextResponse.json(
      { error: "Invalid page parameter" },
      { status: 400 },
    );
  }

  if (
    !Number.isInteger(pageSize) ||
    pageSize < 1 ||
    pageSize > MAX_PAGE_SIZE
  ) {
    return NextResponse.json(
      { error: `Invalid pageSize parameter. Max value is ${MAX_PAGE_SIZE}` },
      { status: 400 },
    );
  }

  return { page, pageSize };
}
