import { NextResponse } from "next/server";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { providerReviewQueue as mockQueue } from "@/features/provider-review/mock-data";

export async function GET(
  _request: Request,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    const fallback = mockQueue.find((item) => item.id === id) ?? null;
    return NextResponse.json(fallback);
  }

  const { data, error } = await adminClient
    .from("provider_profiles")
    .select(`
      id,
      title,
      created_at,
      verification_status,
      verification_note,
      is_verified,
      profiles:profile_id(full_name, city, district),
      categories:category_id(name)
    `)
    .eq("id", id)
    .single();

  if (error || !data) {
    const fallback = mockQueue.find((item) => item.id === id) ?? null;
    return NextResponse.json(fallback);
  }

  const typedData = data as Record<string, unknown>;
  const p = typedData.profiles as Record<string, unknown> | undefined;
  const c = typedData.categories as Record<string, unknown> | undefined;

  return NextResponse.json({
    id: typedData.id as string,
    fullName: (p?.full_name as string) || "Bilinmiyor",
    city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
    category: (c?.name as string) || "Diger",
    submittedAt: new Date(typedData.created_at as string).toLocaleString("tr-TR"),
    verificationStatus: ((typedData.verification_status as string) || "pending") as "pending" | "approved" | "needs_revision",
    completionRate: 100,
    missingDocuments: 0,
  });
}
