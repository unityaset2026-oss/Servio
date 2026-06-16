import { NextRequest, NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getAppointments } from "@/lib/data/appointments";

export async function GET(request: NextRequest) {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const page = Number(request.nextUrl.searchParams.get("page")) || 1;
    const appointments = await getAppointments(page);
    return NextResponse.json(appointments);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
