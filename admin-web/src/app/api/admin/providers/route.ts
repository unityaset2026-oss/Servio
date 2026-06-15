import { NextResponse } from "next/server";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { providerReviewQueue as mockQueue } from "@/features/provider-review/mock-data";

export async function GET() {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return NextResponse.json(mockQueue);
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
    .order("created_at", { ascending: false });

  if (error || !data || data.length === 0) {
    return NextResponse.json(mockQueue);
  }

  const providers = data.map((prov: Record<string, unknown>) => {
    const p = prov.profiles as Record<string, unknown> | undefined;
    const c = prov.categories as Record<string, unknown> | undefined;

    return {
      id: prov.id as string,
      fullName: p?.full_name as string || "Bilinmiyor",
      city: p?.city
        ? `${p.city}${p.district ? ` / ${p.district}` : ""}`
        : "",
      category: c?.name as string || "Diger",
      submittedAt: new Date(prov.created_at as string).toLocaleString("tr-TR"),
      verificationStatus: (prov.verification_status || "pending") as "pending" | "approved" | "needs_revision",
      completionRate: 100,
      missingDocuments: 0,
    };
  });

  return NextResponse.json(providers);
}
