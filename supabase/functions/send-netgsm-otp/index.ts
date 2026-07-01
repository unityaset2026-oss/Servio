import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

import {
  buildOtpMessage,
  normalizePhoneForNetgsm,
  sendNetgsmOtpSms,
} from '../_shared/netgsm.ts'

interface SendSmsHookPayload {
  user?: {
    id?: string
    phone?: string
  }
  sms?: {
    otp?: string
  }
}

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type, webhook-id, webhook-timestamp, webhook-signature',
}

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  if (req.method !== 'POST') {
    return hookError(405, 'Method not allowed')
  }

  try {
    const rawBody = await req.text()
    await verifySupabaseHook(req, rawBody)

    const payload = JSON.parse(rawBody) as SendSmsHookPayload
    const phone = payload.user?.phone
    const otp = payload.sms?.otp

    if (!phone || !otp) {
      return hookError(400, 'Invalid Send SMS hook payload')
    }

    const normalizedPhone = normalizePhoneForNetgsm(phone)
    if (!/^90\d{10}$/.test(normalizedPhone)) {
      return hookError(400, 'Invalid phone number')
    }

    const result = await sendNetgsmOtpSms({
      phone: normalizedPhone,
      message: buildOtpMessage(otp),
    })

    await logSmsEvent({
      userId: payload.user?.id,
      phone: normalizedPhone,
      status: result.ok ? 'sent' : 'failed',
      providerCode: result.code,
      providerJobId: result.jobId,
      errorMessage: result.error,
      providerResponse: result.rawBody,
    })

    if (!result.ok) {
      console.error('Netgsm OTP send failed:', result.code, result.error)
      return hookError(502, 'SMS gönderilemedi. Lütfen daha sonra tekrar deneyin.')
    }

    return new Response(null, { status: 200, headers: corsHeaders })
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unknown error'
    console.error('send-netgsm-otp error:', message)

    if (message === 'Unauthorized') {
      return hookError(401, 'Unauthorized')
    }
    if (message.includes('Netgsm credentials')) {
      return hookError(500, 'SMS servisi yapılandırılmadı.')
    }
    return hookError(500, 'SMS gönderimi sırasında beklenmeyen bir hata oluştu.')
  }
})

async function verifySupabaseHook(req: Request, rawBody: string): Promise<void> {
  const allowUnsigned = Deno.env.get('NETGSM_ALLOW_UNSIGNED_HOOKS') === 'true'
  const secret = getHookSecret()

  if (!secret) {
    if (allowUnsigned) return
    throw new Error('Unauthorized')
  }

  const webhookId = req.headers.get('webhook-id')
  const timestamp = req.headers.get('webhook-timestamp')
  const signatureHeader = req.headers.get('webhook-signature')

  if (!webhookId || !timestamp || !signatureHeader) {
    if (allowUnsigned) return
    throw new Error('Unauthorized')
  }

  const timestampSeconds = Number(timestamp)
  if (!Number.isFinite(timestampSeconds)) throw new Error('Unauthorized')

  const ageSeconds = Math.abs(Date.now() / 1000 - timestampSeconds)
  if (ageSeconds > 300) throw new Error('Unauthorized')

  const signedPayload = `${webhookId}.${timestamp}.${rawBody}`
  const expected = await hmacSha256Base64(secret, signedPayload)
  const signatures = signatureHeader
    .split(' ')
    .flatMap((part) => part.split(','))
    .map((part) => part.trim())
    .filter((part) => part && part !== 'v1')

  const isValid = signatures.some((signature) =>
    timingSafeEqual(signature, expected),
  )
  if (!isValid) throw new Error('Unauthorized')
}

function getHookSecret(): string | null {
  const value = Deno.env.get('SEND_SMS_HOOK_SECRETS')
  if (!value) return null

  const secret = value
    .split(',')
    .map((part) => part.trim())
    .find((part) => part.startsWith('whsec_'))

  return secret ? secret.replace(/^whsec_/, '') : value
}

async function hmacSha256Base64(secret: string, payload: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    'raw',
    base64ToBytes(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  )
  const signature = await crypto.subtle.sign(
    'HMAC',
    key,
    new TextEncoder().encode(payload),
  )
  return btoa(String.fromCharCode(...new Uint8Array(signature)))
}

function base64ToBytes(value: string): Uint8Array {
  const normalized = value
    .replace(/-/g, '+')
    .replace(/_/g, '/')
    .padEnd(Math.ceil(value.length / 4) * 4, '=')
  return Uint8Array.from(atob(normalized), (char) => char.charCodeAt(0))
}

function timingSafeEqual(a: string, b: string): boolean {
  const left = new TextEncoder().encode(a)
  const right = new TextEncoder().encode(b)
  if (left.length !== right.length) return false

  let result = 0
  for (let i = 0; i < left.length; i++) {
    result |= left[i] ^ right[i]
  }
  return result === 0
}

async function logSmsEvent(params: {
  userId?: string
  phone: string
  status: string
  providerCode: string
  providerJobId?: string
  errorMessage?: string
  providerResponse: string
}): Promise<void> {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
  if (!supabaseUrl || !serviceRoleKey) return

  const client = createClient(supabaseUrl, serviceRoleKey)
  const { error } = await client.from('sms_delivery_events').insert({
    user_id: params.userId,
    phone: params.phone,
    provider: 'netgsm',
    status: params.status,
    provider_code: params.providerCode,
    provider_job_id: params.providerJobId,
    error_message: params.errorMessage,
    provider_response: params.providerResponse,
  })

  if (error) {
    console.error('Failed to log SMS event:', error.message)
  }
}

function hookError(status: number, message: string): Response {
  return new Response(
    JSON.stringify({ error: { http_code: status, message } }),
    {
      status,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    },
  )
}
