"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
import { recordAdminAuditLog } from "@/lib/data/admin-audit";
import type { ActionResult } from "@/types/admin";

type AdminRpcClient = {
  rpc: (
    fn: string,
    args: Record<string, unknown>,
  ) => Promise<{ error: { message: string } | null }>;
};

export async function setUserStatus(
  userId: string,
  isActive: boolean,
  adminNote: string,
): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const rpcClient = adminClient as unknown as AdminRpcClient;
  const { error } = await rpcClient.rpc("admin_set_user_status", {
    p_profile_id: userId,
    p_is_active: isActive,
    p_admin_note: trimmedNote,
  });

  if (error) {
    return { success: false, error: error.message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: isActive ? "user_activated" : "user_suspended",
    targetType: "profile",
    targetId: userId,
    note: trimmedNote,
    afterState: { is_active: isActive },
  });

  revalidatePath("/admin/users");

  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}
