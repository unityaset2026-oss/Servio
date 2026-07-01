"use server";

import { revalidatePath } from "next/cache";
import { verifyAdminAccess } from "@/lib/auth/admin-access";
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

  try {
    await approveSrvTransaction(transactionId, adminNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true };
}

export async function cancelTransaction(
  transactionId: string,
  adminNote?: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await cancelSrvTransaction(transactionId, adminNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true };
}

export async function freezeWallet(
  walletId: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await freezeSrvWallet(walletId);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv/wallets");
  return { success: true };
}

export async function unfreezeWallet(
  walletId: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await unfreezeSrvWallet(walletId);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv/wallets");
  return { success: true };
}

export async function removeCampaignAction(
  campaignId: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await removeCampaign(campaignId);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv/campaigns");
  revalidatePath("/admin/srv");
  return { success: true };
}

export async function cancelPromotionAction(
  promotionId: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await cancelProviderPromotion(promotionId);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv/promotions");
  return { success: true };
}

export async function markUnderReview(
  transactionId: string,
  adminNote?: string,
): Promise<ActionResult> {
  if (!(await verifyAdminAccess())) {
    return { success: false, error: "Bu islem icin admin yetkisi gereklidir." };
  }

  try {
    await markSrvTransactionUnderReview(transactionId, adminNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv");
  revalidatePath("/admin/srv/suspicious");
  return { success: true };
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

  try {
    await adjustSrvWallet(profileId, providerId, pointsAmount, adminNote);
  } catch (error) {
    return { success: false, error: (error as Error).message };
  }

  revalidatePath("/admin/srv/wallets");
  revalidatePath("/admin/srv");
  return { success: true };
}
