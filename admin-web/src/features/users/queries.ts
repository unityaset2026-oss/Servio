import { users as mockUsers, type UserItem } from "./mock-data";

export async function fetchUsers(): Promise<UserItem[]> {
  try {
    const res = await fetch("/api/admin/users");
    if (!res.ok) {
      console.warn("[fetchUsers] API returned", res.status, res.statusText);
      return mockUsers;
    }
    const data = await res.json();
    if (!Array.isArray(data) || data.length === 0) {
      console.warn("[fetchUsers] empty or invalid data, falling back to mock");
      return mockUsers;
    }
    console.log("[fetchUsers] loaded", data.length, "users from Supabase");
    return data;
  } catch (err) {
    console.error("[fetchUsers] fetch failed", err);
    return mockUsers;
  }
}
