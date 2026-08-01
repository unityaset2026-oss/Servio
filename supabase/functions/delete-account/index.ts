import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"
import { AwsClient } from "https://esm.sh/aws4fetch"

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? ""
const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY") ?? ""
const SUPABASE_SERVICE_ROLE_KEY =
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
const R2_ACCESS_KEY_ID = Deno.env.get("R2_ACCESS_KEY_ID")
const R2_SECRET_ACCESS_KEY = Deno.env.get("R2_SECRET_ACCESS_KEY")
const R2_BUCKET_NAME = Deno.env.get("R2_BUCKET_NAME")
const R2_ACCOUNT_ID = Deno.env.get("R2_ACCOUNT_ID")

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
}

type MediaFile = {
  object_key: string
}

type SupabaseResult = {
  error: unknown
}

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  })
}

function throwIfError(result: SupabaseResult): void {
  if (result.error) throw result.error
}

async function deleteR2Objects(files: MediaFile[]): Promise<void> {
  if (
    !R2_ACCESS_KEY_ID ||
    !R2_SECRET_ACCESS_KEY ||
    !R2_BUCKET_NAME ||
    !R2_ACCOUNT_ID
  ) {
    return
  }

  const r2 = new AwsClient({
    accessKeyId: R2_ACCESS_KEY_ID,
    secretAccessKey: R2_SECRET_ACCESS_KEY,
    service: "s3",
    region: "auto",
  })

  await Promise.allSettled(
    files.map((file) =>
      r2.fetch(
        `https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com/${R2_BUCKET_NAME}/${file.object_key}`,
        { method: "DELETE" },
      )
    ),
  )
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders })
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405)
  }

  try {
    const authClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
      global: {
        headers: { Authorization: req.headers.get("Authorization") ?? "" },
      },
    })

    const {
      data: { user },
      error: authError,
    } = await authClient.auth.getUser()

    if (authError || !user) {
      return jsonResponse({ error: "Unauthorized" }, 401)
    }

    const serviceClient = createClient(
      SUPABASE_URL,
      SUPABASE_SERVICE_ROLE_KEY,
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      },
    )

    const { data: providerProfiles, error: providerError } =
      await serviceClient
        .from("provider_profiles")
        .select("id")
        .eq("profile_id", user.id)

    if (providerError) throw providerError

    const providerIds = (providerProfiles ?? []).map((profile) => profile.id)

    const { data: mediaFiles, error: mediaError } = await serviceClient
      .from("media_files")
      .select("object_key")
      .eq("owner_id", user.id)

    if (mediaError) throw mediaError

    await deleteR2Objects((mediaFiles ?? []) as MediaFile[])

    if (providerIds.length > 0) {
      throwIfError(
        await serviceClient
          .from("provider_documents")
          .delete()
          .in("provider_id", providerIds),
      )

      throwIfError(
        await serviceClient
          .from("provider_sub_merchants")
          .delete()
          .in("provider_id", providerIds),
      )
    }

    throwIfError(
      await serviceClient.from("media_files").delete().eq("owner_id", user.id),
    )
    throwIfError(
      await serviceClient
        .from("provider_payment_details")
        .delete()
        .eq("profile_id", user.id),
    )
    throwIfError(
      await serviceClient
        .from("notification_tokens")
        .delete()
        .eq("profile_id", user.id),
    )
    throwIfError(
      await serviceClient.from("legal_consents").delete().eq("user_id", user.id),
    )

    throwIfError(
      await serviceClient
        .from("provider_profiles")
        .update({
          title: "Silinmiş Profil",
          description: null,
          working_districts: [],
          is_available: false,
        })
        .eq("profile_id", user.id),
    )

    const anonymizedEmail = `deleted-${user.id}@deleted.servio.local`
    const { error: profileError } = await serviceClient
      .from("profiles")
      .update({
        phone: null,
        full_name: "Silinmiş Kullanıcı",
        email: anonymizedEmail,
        avatar_url: null,
        district: null,
        city: null,
        address: null,
        latitude: null,
        longitude: null,
        customer_type: null,
        preferred_category_ids: [],
        is_active: false,
        is_profile_completed: false,
      })
      .eq("id", user.id)

    if (profileError) throw profileError

    const { error: deleteUserError } =
      await serviceClient.auth.admin.deleteUser(user.id, true)

    if (deleteUserError) throw deleteUserError

    return jsonResponse({ success: true })
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error"
    return jsonResponse({ error: message }, 500)
  }
})
