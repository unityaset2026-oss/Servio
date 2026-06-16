import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getJobs } from "@/lib/data/jobs";

export async function GET() {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const jobs = await getJobs();
    return NextResponse.json(jobs);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
