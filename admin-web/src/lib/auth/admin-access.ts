import { redirect } from "next/navigation";
import { NextResponse } from "next/server";
import { getSupabaseServerClient } from "@/lib/supabase/server";
import type { AdminAccessState, AdminProfile } from "@/types/admin";

function normalizeProfile(
  profile: Partial<AdminProfile> | null,
  userEmail?: string | null,
) {
  if (!profile) {
    return null;
  }

  return {
    id: profile.id ?? "",
    full_name: profile.full_name ?? null,
    email: profile.email ?? userEmail ?? null,
    role: profile.role ?? "customer",
  } satisfies AdminProfile;
}

export async function getAdminAccessState(): Promise<AdminAccessState> {
  const supabase = await getSupabaseServerClient();

  if (!supabase) {
    return { kind: "setup" };
  }

  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    return { kind: "anonymous" };
  }

  const { data: profile } = await supabase
    .from("profiles")
    .select("id, full_name, email, role")
    .eq("id", user.id)
    .maybeSingle();

  const normalizedProfile =
    normalizeProfile(profile, user.email) ??
    normalizeProfile(
      {
        id: user.id,
        full_name: (user.user_metadata.full_name as string | undefined) ?? null,
        email: user.email ?? null,
        role: (user.app_metadata.role as string | undefined) ?? "customer",
      },
      user.email,
    );

  if (!normalizedProfile || normalizedProfile.role !== "admin") {
    return {
      kind: "forbidden",
      profile: normalizedProfile,
    };
  }

  return {
    kind: "authorized",
    profile: normalizedProfile,
  };
}

export async function requireAdminAccess() {
  const state = await getAdminAccessState();

  if (state.kind === "anonymous") {
    redirect("/login");
  }

  if (state.kind === "forbidden") {
    redirect("/login?reason=forbidden");
  }

  return state;
}

/**
 * Server action'lar icin admin yetki dogrulamasi.
 * UI katmaninda gizlenmis olmasi yetmez; mutation islemleri kendi basina
 * admin session kontrolu yapmalidir.
 */
export async function verifyAdminAccess(): Promise<boolean> {
  const state = await getAdminAccessState();
  return state.kind === "authorized";
}

/**
 * API route'lar icin admin yetki guard'i.
 * Yetkisiz erisimde NextResponse hatasi dondurur, yetkili erisimde null doner
 * (arayan route normal akisina devam eder).
 */
export async function guardAdminApi(): Promise<NextResponse | null> {
  const state = await getAdminAccessState();

  if (state.kind === "setup") {
    return NextResponse.json({ error: "Server not configured" }, { status: 500 });
  }
  if (state.kind === "anonymous") {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }
  if (state.kind === "forbidden") {
    return NextResponse.json({ error: "Forbidden" }, { status: 403 });
  }

  return null;
}
