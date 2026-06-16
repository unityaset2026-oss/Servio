import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/server";
import type { PaginatedResult } from "./jobs";

export type AppointmentStatus = "scheduled" | "in_progress" | "completed" | "cancelled";

export type AppointmentItem = {
  id: string;
  jobId: string;
  jobTitle: string;
  customerName: string;
  providerName: string;
  scheduledAt: string;
  status: AppointmentStatus;
  createdAt: string;
  address: string;
  note: string;
};

export function appointmentStatusTone(status: AppointmentStatus): "pending" | "approved" | "danger" | "revision" {
  switch (status) {
    case "completed": return "approved";
    case "in_progress": return "revision";
    case "cancelled": return "danger";
    default: return "pending";
  }
}

export function appointmentStatusLabel(status: AppointmentStatus): string {
  switch (status) {
    case "scheduled": return "Planlandi";
    case "in_progress": return "Devam Ediyor";
    case "completed": return "Tamamlandi";
    case "cancelled": return "Iptal";
    default: return "Planlandi";
  }
}

function mapRow(appt: Record<string, unknown>): AppointmentItem {
  const job = appt.jobs as Record<string, unknown> | undefined;
  const customer = appt.profiles as Record<string, unknown> | undefined;
  const pp = appt.provider_profiles as Record<string, unknown> | undefined;
  const profile = (pp?.profiles as Record<string, unknown> | undefined);

  return {
    id: appt.id as string,
    jobId: (appt.job_id as string) || "",
    jobTitle: (job?.title as string) || (job?.description as string) || "",
    customerName: (customer?.full_name as string) || "Bilinmiyor",
    providerName: (profile?.full_name as string) || "Bilinmiyor",
    scheduledAt: new Date(appt.scheduled_at as string).toLocaleString("tr-TR"),
    status: (appt.status as AppointmentStatus) || "scheduled",
    createdAt: new Date(appt.created_at as string).toLocaleString("tr-TR"),
    address: (appt.address as string) || "",
    note: (appt.note as string) || "",
  };
}

const PAGE_SIZE = 20;

export const getAppointments = cache(async (
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<AppointmentItem>> => {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const { data, count, error } = await adminClient
    .from("appointments")
    .select(`
      id,
      job_id,
      scheduled_at,
      status,
      created_at,
      address,
      note,
      jobs!job_id(title, description),
      profiles!customer_id(full_name),
      provider_profiles!provider_id(
        profiles!profile_id(full_name)
      )
    `, { count: "exact", head: false })
    .order("scheduled_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);
  if (!data) return { data: [], total: 0 };

  return {
    data: (data as unknown as Record<string, unknown>[]).map(mapRow),
    total: count ?? 0,
  };
});
