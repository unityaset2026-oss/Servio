import { NextResponse } from "next/server";

export function adminApiErrorResponse(error: unknown): NextResponse {
  console.error("Admin API error:", error);

  return NextResponse.json(
    { error: "Admin verisi alinamadi." },
    { status: 500 },
  );
}
