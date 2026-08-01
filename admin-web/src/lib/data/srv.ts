import { cache } from "react";
import { getSupabaseAdminClient } from "@/lib/supabase/admin";
import type { PaginatedResult } from "./jobs";

export type SrvTransactionItem = {
  id: string;
  customerName: string;
  providerName: string;
  type: string;
  points: number;
  status: string;
  riskFlag: boolean;
  riskReason: string | null;
  adminNote: string | null;
  date: string;
};

export type SrvWalletItem = {
  id: string;
  profileName: string;
  role: string;
  totalPoints: number;
  availablePoints: number;
  pendingPoints: number;
  spentPoints: number;
  frozenPoints: number;
  updatedAt: string;
};

export type SrvCampaignItem = {
  id: string;
  providerName: string;
  title: string;
  discountRate: number;
  status: string;
  isBoosted: boolean;
  startDate: string;
  endDate: string;
};

export type SrvPromotionItem = {
  id: string;
  providerName: string;
  promotionType: string;
  pointsSpent: number;
  status: string;
  startTime: string;
  endTime: string;
};

export type SrvStats = {
  totalPoints: number;
  totalTransactions: number;
  suspiciousCount: number;
  activeCampaigns: number;
};

type DbError = { message: string } | null;

type SrvQueryResult = {
  data: unknown;
  count: number | null;
  error: DbError;
};

type SrvRpcResult = {
  data: unknown;
  error: DbError;
};

type SrvQueryBuilder = PromiseLike<SrvQueryResult> & {
  select: (
    columns: string,
    options?: { count?: "exact"; head?: boolean },
  ) => SrvQueryBuilder;
  order: (column: string, options?: { ascending?: boolean }) => SrvQueryBuilder;
  range: (from: number, to: number) => SrvQueryBuilder;
  eq: (column: string, value: unknown) => SrvQueryBuilder;
  in: (column: string, values: readonly unknown[]) => SrvQueryBuilder;
};

type SrvDbClient = {
  from: (table: string) => SrvQueryBuilder;
  rpc: (fn: string, args: Record<string, unknown>) => Promise<SrvRpcResult>;
};

// ---- Helpers ----

async function getDb(): Promise<SrvDbClient> {
  const client = await getSupabaseAdminClient();
  if (!client) throw new Error("Supabase baglantisi kurulamadi.");
  return client as unknown as SrvDbClient;
}

const srvTypeLabels: Record<string, string> = {
  service_reward: "Hizmet Odulu",
  provider_satisfaction_bonus: "Memnuniyet Bonusu",
  provider_dissatisfaction_penalty: "Memnuniyetsizlik Cezasi",
  discount_transfer_hold: "Indirim Transfer (Beklemede)",
  discount_transfer_release: "Indirim Transfer (Tamamlandi)",
  discount_transfer_refund: "Indirim Transfer (Iade)",
  ad_spend: "Reklam Harcamasi",
  campaign_boost: "Kampanya One Cikarma",
  refund: "Iade",
  admin_adjustment: "Admin Duzenlemesi",
};

function srvTypeLabel(type: string): string {
  return srvTypeLabels[type] || type;
}

function getProfileName(
  row: Record<string, unknown>,
  key: string,
): string {
  const rel = row[key] as Record<string, unknown> | null | undefined;
  return (rel?.full_name as string) || "-";
}

function getProviderNameFromNested(
  row: Record<string, unknown>,
  key: string,
): string {
  const prov = row[key] as Record<string, unknown> | null | undefined;
  const profiles = prov?.profiles as Record<string, unknown> | null | undefined;
  return (profiles?.full_name as string) || (prov?.title as string) || "-";
}

function mapTransactionRow(tx: Record<string, unknown>): SrvTransactionItem {
  return {
    id: tx.id as string,
    customerName: getProfileName(tx, "from_p") || getProfileName(tx, "to_p"),
    providerName:
      getProviderNameFromNested(tx, "from_prov") ||
      getProviderNameFromNested(tx, "to_prov") ||
      getProfileName(tx, "to_p"),
    type: srvTypeLabel(tx.transaction_type as string),
    points: Number(tx.points_amount),
    status: tx.status as string,
    riskFlag: (tx.risk_flag as boolean) ?? false,
    riskReason: (tx.risk_reason as string) || null,
    adminNote: (tx.admin_note as string) || null,
    date: new Date(tx.created_at as string).toLocaleString("tr-TR"),
  };
}

function mapWalletRow(w: Record<string, unknown>): SrvWalletItem {
  return {
    id: w.id as string,
    profileName:
      getProfileName(w, "profiles") || (w.profile_id as string).slice(0, 8),
    role: w.role as string,
    totalPoints: Number(w.total_points),
    availablePoints: Number(w.available_points),
    pendingPoints: Number(w.pending_points),
    spentPoints: Number(w.spent_points),
    frozenPoints: Number(w.frozen_points),
    updatedAt: new Date(w.updated_at as string).toLocaleString("tr-TR"),
  };
}

function mapCampaignRow(c: Record<string, unknown>): SrvCampaignItem {
  return {
    id: c.id as string,
    providerName:
      getProviderNameFromNested(c, "provider_profiles") ||
      getProfileName(c, "provider_profiles"),
    title: c.title as string,
    discountRate: Number(c.discount_rate),
    status: c.status as string,
    isBoosted: (c.is_boosted as boolean) ?? false,
    startDate: (c.start_date as string) || "",
    endDate: (c.end_date as string) || "",
  };
}

function mapPromotionRow(p: Record<string, unknown>): SrvPromotionItem {
  return {
    id: p.id as string,
    providerName:
      getProviderNameFromNested(p, "provider_profiles") ||
      getProfileName(p, "provider_profiles"),
    promotionType: p.promotion_type as string,
    pointsSpent: Number(p.points_spent),
    status: p.status as string,
    startTime: new Date(p.start_time as string).toLocaleString("tr-TR"),
    endTime: new Date(p.end_time as string).toLocaleString("tr-TR"),
  };
}

const PAGE_SIZE = 20;

const emptyStats: SrvStats = {
  totalPoints: 0,
  totalTransactions: 0,
  suspiciousCount: 0,
  activeCampaigns: 0,
};

function isPermissionDenied(error: DbError): boolean {
  return error?.message.toLowerCase().includes("permission denied") ?? false;
}

function handleReadError(error: DbError): boolean {
  if (!error) return false;
  if (isPermissionDenied(error)) return true;
  throw new Error(error.message);
}

// ---- Paginated queries ----

export const getSrvTransactions = cache(
  async (
    page = 1,
    pageSize = PAGE_SIZE,
    filters?: { status?: string; type?: string },
  ): Promise<PaginatedResult<SrvTransactionItem>> => {
    const db = await getDb();

    const from = (page - 1) * pageSize;
    const to = from + pageSize - 1;

    let query = db
      .from("srv_points_transactions")
      .select(
        `
        id, transaction_type, points_amount, status, risk_flag, risk_reason, admin_note, created_at,
        from_p:profiles!srv_points_transactions_from_profile_id_fkey(full_name),
        to_p:profiles!srv_points_transactions_to_profile_id_fkey(full_name),
        from_prov:provider_profiles!srv_points_transactions_from_provider_id_fkey(profiles!provider_profiles_profile_id_fkey(full_name), title),
        to_prov:provider_profiles!srv_points_transactions_to_provider_id_fkey(profiles!provider_profiles_profile_id_fkey(full_name), title)
      `,
        { count: "exact", head: false },
      )
      .order("created_at", { ascending: false })
      .range(from, to);

    if (filters?.status) {
      query = query.eq("status", filters.status);
    }
    if (filters?.type) {
      query = query.eq("transaction_type", filters.type);
    }

    const { data, count, error } = await query;

    if (handleReadError(error)) return { data: [], total: 0 };
    if (!data) return { data: [], total: 0 };

    return {
      data: (data as Record<string, unknown>[]).map(mapTransactionRow),
      total: (count as number) ?? 0,
    };
  },
);

export const getSrvWallets = cache(
  async (
    page = 1,
    pageSize = PAGE_SIZE,
  ): Promise<PaginatedResult<SrvWalletItem>> => {
    const db = await getDb();

    const from = (page - 1) * pageSize;
    const to = from + pageSize - 1;

    const { data, count, error } = await db
      .from("srv_points_wallets")
      .select(
        `id, profile_id, role, total_points, available_points, pending_points, spent_points, frozen_points, updated_at, profiles:profile_id(full_name)`,
        { count: "exact", head: false },
      )
      .order("updated_at", { ascending: false })
      .range(from, to);

    if (handleReadError(error)) return { data: [], total: 0 };
    if (!data) return { data: [], total: 0 };

    return {
      data: (data as Record<string, unknown>[]).map(mapWalletRow),
      total: (count as number) ?? 0,
    };
  },
);

export const getSrvCampaigns = cache(
  async (
    page = 1,
    pageSize = PAGE_SIZE,
    filters?: { status?: string },
  ): Promise<PaginatedResult<SrvCampaignItem>> => {
    const db = await getDb();

    const from = (page - 1) * pageSize;
    const to = from + pageSize - 1;

    let query = db
      .from("campaigns")
      .select(
        `id, title, discount_rate, status, is_boosted, start_date, end_date, provider_profiles:provider_id(profiles:profile_id(full_name), title)`,
        { count: "exact", head: false },
      )
      .order("created_at", { ascending: false })
      .range(from, to);

    if (filters?.status) {
      query = query.eq("status", filters.status);
    }

    const { data, count, error } = await query;

    if (handleReadError(error)) return { data: [], total: 0 };
    if (!data) return { data: [], total: 0 };

    return {
      data: (data as Record<string, unknown>[]).map(mapCampaignRow),
      total: (count as number) ?? 0,
    };
  },
);

export const getSrvPromotions = cache(
  async (
    page = 1,
    pageSize = PAGE_SIZE,
    filters?: { status?: string },
  ): Promise<PaginatedResult<SrvPromotionItem>> => {
    const db = await getDb();

    const from = (page - 1) * pageSize;
    const to = from + pageSize - 1;

    let query = db
      .from("provider_promotions")
      .select(
        `id, promotion_type, points_spent, status, start_time, end_time, provider_profiles:provider_id(profiles:profile_id(full_name), title)`,
        { count: "exact", head: false },
      )
      .order("created_at", { ascending: false })
      .range(from, to);

    if (filters?.status) {
      query = query.eq("status", filters.status);
    }

    const { data, count, error } = await query;

    if (handleReadError(error)) return { data: [], total: 0 };
    if (!data) return { data: [], total: 0 };

    return {
      data: (data as Record<string, unknown>[]).map(mapPromotionRow),
      total: (count as number) ?? 0,
    };
  },
);

export const getSuspiciousTransactions = cache(
  async (
    page = 1,
    pageSize = PAGE_SIZE,
  ): Promise<PaginatedResult<SrvTransactionItem>> => {
    const db = await getDb();

    const from = (page - 1) * pageSize;
    const to = from + pageSize - 1;

    const { data, count, error } = await db
      .from("srv_points_transactions")
      .select(
        `
        id, transaction_type, points_amount, status, risk_flag, risk_reason, admin_note, created_at,
        from_p:profiles!srv_points_transactions_from_profile_id_fkey(full_name),
        to_p:profiles!srv_points_transactions_to_profile_id_fkey(full_name),
        from_prov:provider_profiles!srv_points_transactions_from_provider_id_fkey(profiles!provider_profiles_profile_id_fkey(full_name), title),
        to_prov:provider_profiles!srv_points_transactions_to_provider_id_fkey(profiles!provider_profiles_profile_id_fkey(full_name), title)
      `,
        { count: "exact", head: false },
      )
      .eq("risk_flag", true)
      .in("status", ["pending", "under_review"])
      .order("created_at", { ascending: false })
      .range(from, to);

    if (handleReadError(error)) return { data: [], total: 0 };
    if (!data) return { data: [], total: 0 };

    return {
      data: (data as Record<string, unknown>[]).map(mapTransactionRow),
      total: (count as number) ?? 0,
    };
  },
);

// ---- Aggregates ----

export const getSrvStats = cache(async (): Promise<SrvStats> => {
  const db = await getDb();

  const [
    walletRes,
    txCountRes,
    suspiciousRes,
    campaignRes,
  ] = await Promise.all([
    db.from("srv_points_wallets").select("total_points"),
    db
      .from("srv_points_transactions")
      .select("id", { count: "exact", head: true }),
    db
      .from("srv_points_transactions")
      .select("id", { count: "exact", head: true })
      .eq("risk_flag", true)
      .in("status", ["pending", "under_review"]),
    db
      .from("campaigns")
      .select("id", { count: "exact", head: true })
      .eq("status", "active"),
  ]);

  if (
    isPermissionDenied(walletRes.error) ||
    isPermissionDenied(txCountRes.error) ||
    isPermissionDenied(suspiciousRes.error) ||
    isPermissionDenied(campaignRes.error)
  ) {
    return emptyStats;
  }

  for (const result of [walletRes, txCountRes, suspiciousRes, campaignRes]) {
    if (result.error) throw new Error(result.error.message);
  }

  const totalPoints =
    ((walletRes.data as Array<{ total_points: number }>) ?? []).reduce(
      (sum: number, w: { total_points: number }) =>
        sum + Number(w.total_points),
      0,
    );

  return {
    totalPoints,
    totalTransactions: (txCountRes.count as number) ?? 0,
    suspiciousCount: (suspiciousRes.count as number) ?? 0,
    activeCampaigns: (campaignRes.count as number) ?? 0,
  };
});

// ---- Admin mutations (not cached) ----

export async function approveSrvTransaction(
  transactionId: string,
  adminNote?: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_approve_srv_transaction", {
    p_transaction_id: transactionId,
    p_admin_note: adminNote || null,
  });

  if (error) throw new Error(error.message);
}

export async function cancelSrvTransaction(
  transactionId: string,
  adminNote?: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_cancel_srv_transaction", {
    p_transaction_id: transactionId,
    p_admin_note: adminNote || null,
  });

  if (error) throw new Error(error.message);
}

export async function freezeSrvWallet(
  walletId: string,
  adminNote: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_freeze_srv_wallet", {
    p_wallet_id: walletId,
    p_admin_note: adminNote,
  });

  if (error) throw new Error(error.message);
}

export async function unfreezeSrvWallet(
  walletId: string,
  adminNote: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_unfreeze_srv_wallet", {
    p_wallet_id: walletId,
    p_admin_note: adminNote,
  });

  if (error) throw new Error(error.message);
}

export async function removeCampaign(
  campaignId: string,
  adminNote: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_remove_campaign", {
    p_campaign_id: campaignId,
    p_admin_note: adminNote,
  });

  if (error) throw new Error(error.message);
}

export async function cancelProviderPromotion(
  promotionId: string,
  adminNote: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_cancel_provider_promotion", {
    p_promotion_id: promotionId,
    p_admin_note: adminNote,
  });

  if (error) throw new Error(error.message);
}

export async function markSrvTransactionUnderReview(
  transactionId: string,
  adminNote?: string,
): Promise<void> {
  const db = await getDb();

  const { error } = await db.rpc("admin_mark_srv_transaction_under_review", {
    p_transaction_id: transactionId,
    p_risk_reason: adminNote || null,
  });

  if (error) throw new Error(error.message);
}

export async function adjustSrvWallet(
  profileId: string | null,
  providerId: string | null,
  pointsAmount: number,
  adminNote: string,
): Promise<{ transactionId: string }> {
  const db = await getDb();

  const { data, error } = await db.rpc("admin_adjust_srv_wallet", {
    p_profile_id: profileId,
    p_provider_id: providerId,
    p_points_amount: pointsAmount,
    p_admin_note: adminNote,
  });

  if (error) throw new Error(error.message);
  return data as { transactionId: string };
}
