import { NextResponse } from "next/server";
import { getProviders } from "@/lib/data/providers";

export async function GET() {
  try {
    const providers = await getProviders();
    return NextResponse.json(providers);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
