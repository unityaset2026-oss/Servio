import { createClient } from "@supabase/supabase-js";
import type { Database } from "./database.types";
import { getSupabaseEnv } from "./env";

let adminClientCache: ReturnType<typeof createClient<Database>> | null = null;

export async function getSupabaseAdminClient() {
  const env = getSupabaseEnv();
  const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!env || !serviceRoleKey) {
    return null;
  }

  if (!adminClientCache) {
    adminClientCache = createClient<Database>(env.supabaseUrl, serviceRoleKey);
  }

  return adminClientCache;
}
