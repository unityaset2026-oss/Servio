import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { UserItem } from "@/features/users/mock-data";

function mapRole(role: string): UserItem["role"] {
  switch (role) {
    case "customer": return "musteri";
    case "provider": return "hizmet_veren";
    case "admin": return "admin";
    default: return "musteri";
  }
}

function mapRow(profile: Record<string, unknown>): UserItem {
  return {
    id: profile.id as string,
    fullName: (profile.full_name as string) || "",
    email: (profile.email as string) || "",
    role: mapRole(profile.role as string),
    registeredAt: new Date(profile.created_at as string).toISOString().split("T")[0],
    lastLogin: "-",
    status: profile.is_active ? "active" : "suspended",
    phone: (profile.phone as string) || "",
    city: profile.city
      ? `${profile.city}${profile.district ? ` / ${profile.district}` : ""}`
      : "",
    totalJobs: 0,
    totalSpent: 0,
  };
}

export const getUsers = cache(async (): Promise<UserItem[]> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const { data, error } = await adminClient
    .from("profiles")
    .select("id, full_name, email, role, created_at, is_active, phone, city, district")
    .order("created_at", { ascending: false });

  if (error) throw new Error(error.message);
  if (!data) return [];

  return data.map(mapRow);
});
