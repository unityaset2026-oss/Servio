import { NextResponse } from "next/server";
import { getRefunds } from "@/lib/data/refunds";

export async function GET() {
  try {
    const refunds = await getRefunds();
    return NextResponse.json(refunds);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
