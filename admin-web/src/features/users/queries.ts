import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import type { UserItem, UserRole, UserStatus } from "./mock-data";

export async function fetchUsers(): Promise<UserItem[]> {
  const supabase = getSupabaseBrowserClient();
  if (!supabase) return [];

  const { data, error } = await supabase
    .from("profiles")
    .select(`
      id,
      full_name,
      email,
      role,
      created_at,
      is_active,
      phone,
      city,
      district
    `)
    .order("created_at", { ascending: false });

  if (error) {
    console.error("Error fetching users:", {
      message: error.message,
      details: error.details,
      hint: error.hint,
      code: error.code,
    });
    return [];
  }

  // We can't easily fetch aggregate counts in a single query with standard Supabase client 
  // without complex joins or separate queries. For now, let's just map the basics.
  // In a real app, we'd use a view or a dedicated RPC.
  
  return data.map((profile: any) => ({
    id: profile.id,
    fullName: profile.full_name,
    email: profile.email || "",
    role: mapRole(profile.role),
    registeredAt: new Date(profile.created_at).toISOString().split('T')[0],
    lastLogin: "-", 
    status: profile.is_active ? "active" : "suspended",
    phone: profile.phone || "",
    city: profile.city ? `${profile.city}${profile.district ? ` / ${profile.district}` : ""}` : "",
    totalJobs: 0, // Simplified for now
    totalSpent: 0, // Simplified for now
  }));
}

function mapRole(role: string): UserRole {
  switch (role) {
    case "customer": return "musteri";
    case "provider": return "hizmet_veren";
    case "admin": return "admin";
    default: return "musteri";
  }
}
