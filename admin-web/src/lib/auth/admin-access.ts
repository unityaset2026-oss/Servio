import { redirect } from "next/navigation";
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
    redirect("/admin/login");
  }

  if (state.kind === "forbidden") {
    redirect("/admin/login?reason=forbidden");
  }

  return state;
}
