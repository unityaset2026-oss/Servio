"use server";

import { revalidatePath } from "next/cache";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { ActionResult } from "@/types/admin";

export async function completeJob(id: string): Promise<ActionResult> {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { error } = await adminClient
    .from("jobs")
    .update({ status: "completed" })
    .eq("id", id);

  if (error) {
    return { success: false, error: error.message };
  }

  revalidatePath("/admin/jobs");

  return { success: true };
}

export async function cancelJob(id: string): Promise<ActionResult> {
  const adminClient = await getSupabaseAdminClient();

  if (!adminClient) {
    return { success: false, error: "Veritabani baglantisi kurulamadi." };
  }

  const { error } = await adminClient
    .from("jobs")
    .update({ status: "cancelled" })
    .eq("id", id);

  if (error) {
    return { success: false, error: error.message };
  }

  revalidatePath("/admin/jobs");

  return { success: true };
}
