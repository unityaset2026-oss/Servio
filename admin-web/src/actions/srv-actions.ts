"use server";

import { revalidatePath } from "next/cache";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
import { recordAdminAuditLog } from "@/lib/data/admin-audit";
import type { ActionResult } from "@/types/admin";
import {
  approveSrvTransaction,
  cancelSrvTransaction,
  freezeSrvWallet,
  unfreezeSrvWallet,
  removeCampaign,
  cancelProviderPromotion,
  markSrvTransactionUnderReview,
  adjustSrvWallet,
} from "@/lib/data/srv";

export async function approveTransaction(
  transactionId: string,
  adminNote?: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote?.trim() ?? "";
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await approveSrvTransaction(transactionId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_transaction_approved",
    targetType: "srv_points_transaction",
    targetId: transactionId,
    note: trimmedNote,
    afterState: { status: "approved" },
  });

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function cancelTransaction(
  transactionId: string,
  adminNote?: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote?.trim() ?? "";
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await cancelSrvTransaction(transactionId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_transaction_cancelled",
    targetType: "srv_points_transaction",
    targetId: transactionId,
    note: trimmedNote,
    afterState: { status: "cancelled" },
  });

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function freezeWallet(
  walletId: string,
  adminNote: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await freezeSrvWallet(walletId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_wallet_frozen",
    targetType: "srv_points_wallet",
    targetId: walletId,
    note: trimmedNote,
    afterState: { frozen: true },
  });

  revalidatePath("/admin/srv/wallets");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function unfreezeWallet(
  walletId: string,
  adminNote: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await unfreezeSrvWallet(walletId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_wallet_unfrozen",
    targetType: "srv_points_wallet",
    targetId: walletId,
    note: trimmedNote,
    afterState: { frozen: false },
  });

  revalidatePath("/admin/srv/wallets");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function removeCampaignAction(
  campaignId: string,
  adminNote: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await removeCampaign(campaignId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "campaign_removed",
    targetType: "campaign",
    targetId: campaignId,
    note: trimmedNote,
    afterState: { status: "removed" },
  });

  revalidatePath("/admin/srv/campaigns");
  revalidatePath("/admin/srv");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function cancelPromotionAction(
  promotionId: string,
  adminNote: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await cancelProviderPromotion(promotionId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "provider_promotion_cancelled",
    targetType: "provider_promotion",
    targetId: promotionId,
    note: trimmedNote,
    afterState: { status: "cancelled" },
  });

  revalidatePath("/admin/srv/promotions");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function markUnderReview(
  transactionId: string,
  adminNote?: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote?.trim() ?? "";
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await markSrvTransactionUnderReview(transactionId, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_transaction_marked_under_review",
    targetType: "srv_points_transaction",
    targetId: transactionId,
    note: trimmedNote,
    afterState: { status: "under_review", risk_flag: true },
  });

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}

export async function adjustWallet(
  profileId: string | null,
  providerId: string | null,
  pointsAmount: number,
  adminNote: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  const trimmedNote = adminNote.trim();
  if (!trimmedNote) {
    return { success: false, error: "Admin notu zorunludur." };
  }

  try {
    await adjustSrvWallet(profileId, providerId, pointsAmount, trimmedNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  const auditWarning = await recordAdminAuditLog({
    action: "srv_wallet_adjusted",
    targetType: providerId ? "provider_profile" : "profile",
    targetId: providerId ?? profileId,
    note: trimmedNote,
    afterState: { points_amount: pointsAmount },
  });

  revalidatePath("/admin/srv/wallets");
  revalidatePath("/admin/srv");
  return { success: true, ...(auditWarning ? { warning: auditWarning } : {}) };
}
