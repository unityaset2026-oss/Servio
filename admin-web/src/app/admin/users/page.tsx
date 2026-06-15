import { getSupabaseAdminClient } from "@/lib/supabase/server";
import { users as mockUsers, type UserItem } from "@/features/users/mock-data";
import { UserTable } from "./user-table";

export default async function UsersPage() {
  const adminClient = await getSupabaseAdminClient();
  let users: UserItem[] = mockUsers;

  if (adminClient) {
    const { data, error } = await adminClient
      .from("profiles")
      .select("id, full_name, email, role, created_at, is_active, phone, city, district")
      .order("created_at", { ascending: false });

    if (!error && data && data.length > 0) {
      users = data.map((profile: Record<string, unknown>) => ({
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
      }));
    }
  }

  return <UserTable users={users} />;
}

function mapRole(role: string): UserItem["role"] {
  switch (role) {
    case "customer":
      return "musteri";
    case "provider":
      return "hizmet_veren";
    case "admin":
      return "admin";
    default:
      return "musteri";
  }
}
