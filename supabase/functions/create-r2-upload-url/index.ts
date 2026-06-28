import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { AwsClient } from 'https://esm.sh/aws4fetch'

const R2_ACCESS_KEY_ID = Deno.env.get('R2_ACCESS_KEY_ID')!
const R2_SECRET_ACCESS_KEY = Deno.env.get('R2_SECRET_ACCESS_KEY')!
const R2_BUCKET_NAME = Deno.env.get('R2_BUCKET_NAME')!
const R2_ACCOUNT_ID = Deno.env.get('R2_ACCOUNT_ID')!
const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!
const R2_PUBLIC_URL = Deno.env.get('R2_PUBLIC_URL') // e.g. https://media.example.com

const MAX_FILE_SIZE = 10 * 1024 * 1024 // 10MB
const ALLOWED_MIME_TYPES = [
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
  'image/heic',
  'image/heif',
  'image/avif',
  'application/pdf',
]

const r2 = new AwsClient({
  accessKeyId: R2_ACCESS_KEY_ID,
  secretAccessKey: R2_SECRET_ACCESS_KEY,
  service: 's3',
  region: 'auto',
})

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

function publicUrlFor(objectKey: string): string {
  const configuredUrl = R2_PUBLIC_URL?.replace(/\/$/, '')
  const shouldUseConfiguredUrl =
    configuredUrl && !configuredUrl.includes('.r2.dev')

  const publicBaseUrl = shouldUseConfiguredUrl
    ? configuredUrl
    : `${SUPABASE_URL.replace(/\/$/, '')}/functions/v1/r2-public-object`

  return `${publicBaseUrl}/${objectKey}`
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    const { data: { user }, error: authError } = await supabaseClient.auth.getUser()
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const { entity_type, entity_id, file_name, content_type, size_bytes } = await req.json()

    // 1. Missing fields check
    if (!entity_type || !entity_id || !file_name || !content_type || size_bytes === undefined) {
      return new Response(JSON.stringify({ error: 'Missing required fields' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 2. MIME type validation (Finding 2)
    if (!ALLOWED_MIME_TYPES.includes(content_type)) {
      return new Response(JSON.stringify({ error: `Invalid content type: ${content_type}` }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 3. File size validation (Finding 2)
    if (size_bytes > MAX_FILE_SIZE) {
      return new Response(JSON.stringify({ error: 'File size exceeds 10MB limit' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const fileExt = file_name.split('.').pop()
    const uuid = crypto.randomUUID() // Fixed case: crypto.randomUUID (Finding 1)
    
    let objectKey = ''
    switch (entity_type) {
      case 'avatar':
        objectKey = `avatars/${user.id}/${uuid}.${fileExt}`
        break
      case 'job':
        objectKey = `job-images/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      case 'provider_document':
        objectKey = `provider-documents/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      case 'portfolio':
        objectKey = `portfolio/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      case 'chat':
        objectKey = `chat-images/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      case 'review':
        objectKey = `review-images/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      case 'campaign':
        objectKey = `campaigns/${user.id}/${entity_id}/${uuid}.${fileExt}`
        break
      default:
        return new Response(JSON.stringify({ error: 'Invalid entity type' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        })
    }

    const endpoint = `https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com/${R2_BUCKET_NAME}/${objectKey}`
    
    const signedRequest = await r2.sign(
      new Request(`${endpoint}?X-Amz-Expires=3600`, {
        method: 'PUT',
        headers: {
          'Content-Type': content_type,
        },
      }),
      {
        aws: { signQuery: true },
      },
    )

    return new Response(
      JSON.stringify({
        upload_url: signedRequest.url,
        object_key: objectKey,
        public_url: publicUrlFor(objectKey),
        expires_in: 3600,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
