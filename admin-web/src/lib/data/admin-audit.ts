import { getAdminAccessState } from "@/lib/auth/admin-access";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import type { PaginatedResult } from "./jobs";

type AdminRpcClient = {
  rpc: (
    fn: string,
    args: Record<string, unknown>,
  ) => Promise<{ error: { message: string } | null }>;
};

type AuditLogQueryResult = {
  data: unknown[] | null;
  count: number | null;
  error: { message: string } | null;
};

type AuditLogDbClient = {
  from: (table: "admin_audit_logs") => {
    select: (
      columns: string,
      options: { count: "exact"; head: false },
    ) => {
      order: (
        column: string,
        options: { ascending: boolean },
      ) => {
        range: (from: number, to: number) => Promise<AuditLogQueryResult>;
      };
    };
  };
};

export type AdminAuditLogItem = {
  id: string;
  actorName: string;
  actorEmail: string;
  action: string;
  targetType: string;
  targetId: string | null;
  targetLabel: string | null;
  note: string | null;
  beforeState: Record<string, unknown> | null;
  afterState: Record<string, unknown> | null;
  createdAt: string;
};

type AuditLogRow = {
  id: string;
  action: string;
  target_type: string;
  target_id: string | null;
  target_label: string | null;
  note: string | null;
  before_state: Record<string, unknown> | null;
  after_state: Record<string, unknown> | null;
  created_at: string;
  actor?: {
    full_name: string | null;
    email: string | null;
  } | null;
};

function mapAuditLog(row: AuditLogRow): AdminAuditLogItem {
  return {
    id: row.id,
    actorName: row.actor?.full_name || "Bilinmeyen admin",
    actorEmail: row.actor?.email || "-",
    action: row.action,
    targetType: row.target_type,
    targetId: row.target_id,
    targetLabel: row.target_label,
    note: row.note,
    beforeState: row.before_state,
    afterState: row.after_state,
    createdAt: new Date(row.created_at).toLocaleString("tr-TR"),
  };
}

const PAGE_SIZE = 20;

export async function getAdminAuditLogs(
  page = 1,
  pageSize = PAGE_SIZE,
): Promise<PaginatedResult<AdminAuditLogItem>> {
  const adminClient = await getSupabaseAdminClient();
  if (!adminClient) throw new Error("Supabase baglantisi kurulamadi.");

  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  const auditClient = adminClient as unknown as AuditLogDbClient;
  const { data, count, error } = await auditClient
    .from("admin_audit_logs")
    .select(`
      id,
      action,
      target_type,
      target_id,
      target_label,
      note,
      before_state,
      after_state,
      created_at,
      actor:profiles!actor_profile_id(full_name, email)
    `, { count: "exact", head: false })
    .order("created_at", { ascending: false })
    .range(from, to);

  if (error) throw new Error(error.message);

  return {
    data: ((data || []) as unknown as AuditLogRow[]).map(mapAuditLog),
    total: count ?? 0,
  };
}

type RecordAdminAuditLogArgs = {
  action: string;
  targetType: string;
  targetId?: string | null;
  targetLabel?: string | null;
  note?: string | null;
  beforeState?: Record<string, unknown> | null;
  afterState?: Record<string, unknown> | null;
};

export async function recordAdminAuditLog({
  action,
  targetType,
  targetId,
  targetLabel,
  note,
  beforeState,
  afterState,
}: RecordAdminAuditLogArgs): Promise<string | null> {
  try {
    const access = await getAdminAccessState();
    if (access.kind !== "authorized") {
      return "Audit kaydi icin admin oturumu dogrulanamadi.";
    }

    const adminClient = await getSupabaseAdminClient();
    if (!adminClient) {
      return "Audit kaydi icin veritabani baglantisi kurulamadi.";
    }

    const rpcClient = adminClient as unknown as AdminRpcClient;
    const { error } = await rpcClient.rpc("admin_record_audit_log", {
      p_actor_profile_id: access.profile.id,
      p_action: action,
      p_target_type: targetType,
      p_target_id: targetId ?? null,
      p_target_label: targetLabel ?? null,
      p_note: note ?? null,
      p_before_state: beforeState ?? null,
      p_after_state: afterState ?? null,
    });

    if (error) {
      return `Audit kaydi olusturulamadi: ${error.message}`;
    }

    return null;
  } catch (error) {
    return `Audit kaydi olusturulamadi: ${(error as Error).message}`;
  }
}

export function combineActionWarnings(
  ...warnings: Array<string | null | undefined>
): string | undefined {
  const cleanWarnings = warnings.filter((warning): warning is string =>
    Boolean(warning),
  );
  return cleanWarnings.length > 0 ? cleanWarnings.join(" ") : undefined;
}
