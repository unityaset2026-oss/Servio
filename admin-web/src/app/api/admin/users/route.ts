import { NextResponse } from "next/server";
import { guardAdminApi } from "@/lib/auth/admin-access";
import { getUsers } from "@/lib/data/users";

export async function GET() {
  const guard = await guardAdminApi();
  if (guard) return guard;

  try {
    const users = await getUsers();
    return NextResponse.json(users);
  } catch (error) {
    return NextResponse.json({ error: (error as Error).message }, { status: 500 });
  }
}
