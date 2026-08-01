"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
import { recordAdminAuditLog } from "@/lib/data/admin-audit";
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

  const { data: insertedCategory, error } = await adminClient
    .from("categories")
    .insert(row)
    .select("id")
    .single();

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

  const auditWarning = await recordAdminAuditLog({
    action: "category_created",
    targetType: "category",
    targetId: insertedCategory?.id ?? null,
    targetLabel: row.name,
    afterState: row,
  });

  revalidatePath("/admin/categories");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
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

  const auditWarning = await recordAdminAuditLog({
    action: "category_updated",
    targetType: "category",
    targetId: id,
    targetLabel: data.name ?? null,
    afterState: row as Record<string, unknown>,
  });

  revalidatePath("/admin/categories");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}
