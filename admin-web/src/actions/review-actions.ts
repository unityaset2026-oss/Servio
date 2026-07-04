"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import { getAdminAccessState } from "@/lib/auth/admin-access";
import { recordAdminAuditLog } from "@/lib/data/admin-audit";
import type { ActionResult } from "@/types/admin";

export async function hideReview(
  reviewId: string,
  moderationNote?: string,
): Promise<ActionResult> {
  const access = await getAdminAccessState();
  if (access.kind !== "authorized") {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { error } = await adminClient
    .from("reviews")
    .update({
      hidden_at: new Date().toISOString(),
      hidden_by: access.profile.id,
      moderation_note: moderationNote?.trim() || null,
      updated_at: new Date().toISOString(),
    })
    .eq("id", reviewId);

  if (error) {
    return { success: false, error: error.message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "review_hidden",
    targetType: "review",
    targetId: reviewId,
    note: moderationNote?.trim() || null,
    afterState: { hidden: true },
  });

  revalidatePath("/admin/reviews");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function restoreReview(reviewId: string): Promise<ActionResult> {
  const access = await getAdminAccessState();
  if (access.kind !== "authorized") {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { error } = await adminClient
    .from("reviews")
    .update({
      hidden_at: null,
      hidden_by: null,
      moderation_note: null,
      updated_at: new Date().toISOString(),
    })
    .eq("id", reviewId);

  if (error) {
    return { success: false, error: error.message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "review_restored",
    targetType: "review",
    targetId: reviewId,
    afterState: { hidden: false },
  });

  revalidatePath("/admin/reviews");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}
