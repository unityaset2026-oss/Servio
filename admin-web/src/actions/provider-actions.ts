"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
import {
  combineActionWarnings,
  recordAdminAuditLog,
} from "@/lib/data/admin-audit";
import type { ActionResult } from "@/types/admin";

async function sendProviderStatusNotification(
  providerId: string,
  profileId: string,
  status: "approved" | "rejected" | "needs_revision",
  note?: string,
): Promise<string | null> {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) return "Bildirim servisine baglanilamadi.";

  const statusLabels: Record<typeof status, { title: string; body: string }> = {
    approved: {
      title: "Basvurunuz Onaylandi",
      body: "Hizmet veren basvurunuz onaylanmistir. Artik talepleri gorebilir ve teklif verebilirsiniz.",
    },
    rejected: {
      title: "Basvurunuz Reddedildi",
      body: note
        ? `Basvurunuz reddedildi. Sebep: ${note}`
        : "Basvurunuz reddedildi. Detaylar icin lutfen iletisime gecin.",
    },
    needs_revision: {
      title: "Basvurunuz Revizyon Bekliyor",
      body: note
        ? `Basvurunuzda revizyon isteniyor. Not: ${note}`
        : "Basvurunuzda revizyon isteniyor. Lutfen belgelerinizi kontrol edin.",
    },
  };

  const { title, body } = statusLabels[status];
  const eventType = status === "needs_revision"
    ? "provider_revision_requested"
    : `provider_${status}`;

  try {
    const { error: fnErr } = await adminClient.functions.invoke(
      "send-notification",
      {
        method: "POST",
        body: {
          recipient_profile_id: profileId,
          title,
          body,
          data: {
            type: eventType,
            provider_profile_id: providerId,
            verification_status: status,
          },
        },
      },
    );
    if (fnErr) {
      console.warn("Failed to dispatch provider notification:", fnErr.message);
      return `Bildirim gonderilemedi: ${fnErr.message}`;
    }
    return null;
  } catch (e) {
    console.warn("Provider notification dispatch error:", e);
    return `Bildirim gonderilemedi.`;
  }
}

export async function approveProvider(id: string): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { data: provider, error: lookupError } = await adminClient
    .from("provider_profiles")
    .select("profile_id")
    .eq("id", id)
    .maybeSingle();

  if (lookupError || !provider) {
    return { success: false, error: "Hizmet veren bulunamadi." };
  }

  const { error } = await adminClient
    .from("provider_profiles")
    .update({
      verification_status: "approved",
      is_verified: true,
      verified_at: new Date().toISOString(),
    })
    .eq("id", id);

  if (error) {
    return { success: false, error: error.message };
  }

  const notificationWarning = await sendProviderStatusNotification(
    id,
    provider.profile_id as string,
    "approved",
  );
  const auditWarning = await recordAdminAuditLog({
    action: "provider_approved",
    targetType: "provider_profile",
    targetId: id,
    afterState: { verification_status: "approved", is_verified: true },
  });

  revalidatePath("/admin/providers");
  revalidatePath(`/admin/providers/${id}`);
  revalidatePath("/admin");

  const warning = combineActionWarnings(notificationWarning, auditWarning);
  return { success: true, ...(warning ? { warning } : {}) };
}

export async function rejectProvider(
  id: string,
  note: string,
): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const trimmedNote = note.trim();
  if (!trimmedNote) {
    return { success: false, error: "Red sebebi zorunludur." };
  }

  const { data: provider, error: lookupError } = await adminClient
    .from("provider_profiles")
    .select("profile_id")
    .eq("id", id)
    .maybeSingle();

  if (lookupError || !provider) {
    return { success: false, error: "Hizmet veren bulunamadi." };
  }

  const { error } = await adminClient
    .from("provider_profiles")
    .update({
      verification_status: "rejected",
      verification_note: trimmedNote,
    })
    .eq("id", id);

  if (error) {
    return { success: false, error: error.message };
  }

  const notificationWarning = await sendProviderStatusNotification(
    id,
    provider.profile_id as string,
    "rejected",
    trimmedNote,
  );
  const auditWarning = await recordAdminAuditLog({
    action: "provider_rejected",
    targetType: "provider_profile",
    targetId: id,
    note: trimmedNote,
    afterState: { verification_status: "rejected" },
  });

  revalidatePath("/admin/providers");
  revalidatePath(`/admin/providers/${id}`);
  revalidatePath("/admin");

  const warning = combineActionWarnings(notificationWarning, auditWarning);
  return { success: true, ...(warning ? { warning } : {}) };
}

export async function requestRevisionProvider(
  id: string,
  note: string,
): Promise<ActionResult> {
  if (!await verifyAdminAccess()) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const trimmedNote = note.trim();
  if (!trimmedNote) {
    return { success: false, error: "Revizyon notu zorunludur." };
  }

  const { data: provider, error: lookupError } = await adminClient
    .from("provider_profiles")
    .select("profile_id")
    .eq("id", id)
    .maybeSingle();

  if (lookupError || !provider) {
    return { success: false, error: "Hizmet veren bulunamadi." };
  }

  const { error } = await adminClient
    .from("provider_profiles")
    .update({
      verification_status: "needs_revision",
      verification_note: trimmedNote,
    })
    .eq("id", id);

  if (error) {
    return { success: false, error: error.message };
  }

  const notificationWarning = await sendProviderStatusNotification(
    id,
    provider.profile_id as string,
    "needs_revision",
    trimmedNote,
  );
  const auditWarning = await recordAdminAuditLog({
    action: "provider_revision_requested",
    targetType: "provider_profile",
    targetId: id,
    note: trimmedNote,
    afterState: { verification_status: "needs_revision" },
  });

  revalidatePath("/admin/providers");
  revalidatePath(`/admin/providers/${id}`);
  revalidatePath("/admin");

  const warning = combineActionWarnings(notificationWarning, auditWarning);
  return { success: true, ...(warning ? { warning } : {}) };
}
