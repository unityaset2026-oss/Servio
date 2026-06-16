"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/server";

type ActionResult = { success: true } | { success: false; error: string };

export async function setUserStatus(
  userId: string,
  isActive: boolean,
): Promise<ActionResult> {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { error } = await adminClient
    .from("profiles")
    .update({ is_active: isActive })
    .eq("id", userId);

  if (error) {
    return { success: false, error: error.message };
  }

  revalidatePath("/admin/users");

  return { success: true };
}
