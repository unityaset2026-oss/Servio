"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
import type { ActionResult } from "@/types/admin";
import type { Database } from "@/lib/supabase/database.types";

function slugify(text: string): string {
  const trMap: Record<string, string> = {
    ç: "c", Ç: "c",
    ğ: "g", Ğ: "g",
    ı: "i", İ: "i",
    ö: "o", Ö: "o",
    ş: "s", Ş: "s",
    ü: "u", Ü: "u",
  };
  return text
    .replace(/[çÇğĞıİöÖşŞüÜ]/g, (ch) => trMap[ch] || ch)
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

type CategoryInsert = Database["public"]["Tables"]["categories"]["Insert"];
type CategoryUpdate = Database["public"]["Tables"]["categories"]["Update"];

export async function createCategory(data: {
  name: string;
  slug: string;
  icon?: string;
  description?: string;
  sortOrder?: number;
}): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const finalSlug = data.slug?.trim() || slugify(data.name);

  const row: CategoryInsert = {
    name: data.name,
    slug: finalSlug,
    icon: data.icon || null,
    description: data.description || null,
    sort_order: data.sortOrder ?? 0,
  };

  const { error } = await adminClient
    .from("categories")
    .insert(row);

  if (error) {
    if (error.code === "23505") {
      const detail = error.message?.toLowerCase?.() ?? "";
      const field = detail.includes("slug")
        ? "bu isim (slug)"
        : "bu isim";
      return {
        success: false,
        error: `${field} zaten kullaniliyor. Lutfen farkli bir deger girin.`,
      };
    }
    return { success: false, error: error.message };
  }

  revalidatePath("/admin/categories");
  return { success: true };
}

export async function updateCategory(
  id: string,
  data: {
    name?: string;
    slug?: string;
    icon?: string;
    description?: string;
    sortOrder?: number;
    isActive?: boolean;
  },
): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const row: CategoryUpdate = {};
  if (data.name !== undefined) row.name = data.name;
  if (data.slug !== undefined) row.slug = data.slug;
  if (data.icon !== undefined) row.icon = data.icon || null;
  if (data.description !== undefined) row.description = data.description || null;
  if (data.sortOrder !== undefined) row.sort_order = data.sortOrder;
  if (data.isActive !== undefined) row.is_active = data.isActive;

  const { error } = await adminClient
    .from("categories")
    .update(row)
    .eq("id", id);

  if (error) {
    if (error.code === "23505") {
      const detail = error.message?.toLowerCase?.() ?? "";
      const field = detail.includes("slug")
        ? "bu isim (slug)"
        : "bu isim";
      return {
        success: false,
        error: `${field} zaten kullaniliyor. Lutfen farkli bir deger girin.`,
      };
    }
    return { success: false, error: error.message };
  }

  revalidatePath("/admin/categories");
  return { success: true };
}
