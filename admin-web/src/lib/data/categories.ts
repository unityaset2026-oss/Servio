import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { PaginatedResult } from "./jobs";

export type CategoryItem = {
  id: string;
  name: string;
  slug: string;
  icon: string;
  description: string;
  isActive: boolean;
  sortOrder: number;
  createdAt: string;
};

function mapRow(cat: Record<string, unknown>): CategoryItem {
  return {
    id: cat.id as string,
    name: cat.name as string,
    slug: cat.slug as string,
    icon: (cat.icon as string) || "",
    description: (cat.description as string) || "",
    isActive: (cat.is_active as boolean) ?? true,
    sortOrder: (cat.sort_order as number) ?? 0,
    createdAt: new Date(cat.created_at as string).toLocaleString("tr-TR"),
  };
}

const PAGE_SIZE = 20;

export const getCategories = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<CategoryItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
    .from("categories")
    .select("*", { count: "exact", head: false })
    .order("sort_order", { ascending: true })
    .order("name", { ascending: true })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  return {
    data: (data as unknown as Record<string, unknown>[]).map(mapRow),
    total: count ?? 0,
  };
});
