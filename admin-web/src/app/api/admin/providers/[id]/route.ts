import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { adminApiErrorResponse } from "@/lib/api/error-response";
import { getProviderById } from "@/lib/data/providers";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ id: string }> },
) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  const { id } = await params;
  try {
    const provider = await getProviderById(id);
    if (!provider) {
      return NextResponse.json(null, { status: 404 });
    }
    return NextResponse.json(provider);
  } catch (error) {
    return adminApiErrorResponse(error);
  }
}
