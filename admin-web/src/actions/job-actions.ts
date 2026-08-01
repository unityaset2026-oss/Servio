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

async function setAdminJobStatus(
  id: string,
  status: "completed" | "cancelled",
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
  const { error } = await rpcClient.rpc("admin_set_job_status", {
    p_job_id: id,
    p_status: status,
    p_admin_note: trimmedNote,
  });

  if (error) {
    return { success: false, error: error.message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: status === "completed" ? "job_completed" : "job_cancelled",
    targetType: "job",
    targetId: id,
    note: trimmedNote,
    afterState: { status },
  });

  revalidatePath("/admin/jobs");

  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function completeJob(
  id: string,
  adminNote: string,
): Promise<ActionResult> {
  return setAdminJobStatus(id, "completed", adminNote);
}

export async function cancelJob(
  id: string,
  adminNote: string,
): Promise<ActionResult> {
  return setAdminJobStatus(id, "cancelled", adminNote);
}
