import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!
const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY')!
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  try {
    const authClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
      global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
    })

    const { data: { user }, error: authError } = await authClient.auth.getUser()
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const body = await req.json()
    const providerId = body.provider_id
    const documentTypeId = body.document_type_id
    const fileUrl = body.file_url

    if (!providerId || !documentTypeId || !fileUrl) {
      return new Response(JSON.stringify({ error: 'Missing required fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const serviceClient = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

    const { data: providerProfile, error: providerError } = await serviceClient
      .from('provider_profiles')
      .select('id, profile_id')
      .eq('profile_id', user.id)
      .maybeSingle()

    if (providerError || !providerProfile) {
      return new Response(JSON.stringify({ error: 'Forbidden' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    if (providerId && providerProfile.id !== providerId) {
      return new Response(JSON.stringify({ error: 'Forbidden' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const documentRow = {
      provider_id: providerProfile.id,
      document_type_id: documentTypeId,
      file_url: fileUrl,
      status: 'pending',
    }

    const selectColumns =
      'id, provider_id, file_url, document_type_id, document_type, status, admin_note, reviewed_by, reviewed_at, created_at, updated_at'

    const { data: existing, error: lookupError } = await serviceClient
      .from('provider_documents')
      .select('id')
      .eq('provider_id', providerProfile.id)
      .eq('document_type_id', documentTypeId)
      .maybeSingle()

    if (lookupError) {
      return new Response(JSON.stringify({ error: 'Belge sorgulanirken hata olustu.' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    if (existing) {
      const { data: updated, error: updateError } = await serviceClient
        .from('provider_documents')
        .update({ file_url: fileUrl, status: 'pending', updated_at: new Date().toISOString() })
        .eq('id', existing.id)
        .select(selectColumns)
        .single()

      if (updateError) {
        return new Response(JSON.stringify({ error: 'Belge guncellenirken hata olustu.' }), {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        })
      }

      return new Response(JSON.stringify(updated), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const { data: inserted, error: insertError } = await serviceClient
      .from('provider_documents')
      .insert(documentRow)
      .select(selectColumns)
      .single()

    if (insertError) {
      return new Response(JSON.stringify({ error: 'Belge eklenirken hata olustu.' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    return new Response(JSON.stringify(inserted), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
