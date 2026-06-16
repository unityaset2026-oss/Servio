import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getCategories } from "@/lib/data/categories";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const page = Number(request.nextUrl.searchParams.get("page")) || 1;
    const categories = await getCategories(page);
    return NextResponse.json(categories);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
