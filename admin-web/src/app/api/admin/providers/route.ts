import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getProviders } from "@/lib/data/providers";

export async function GET() {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const providers = await getProviders();
    return NextResponse.json(providers);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
