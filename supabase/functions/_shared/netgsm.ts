export interface NetgsmConfig {
  usercode: string
  password: string
  header: string
  endpoint: string
}

export interface NetgsmSendResult {
  ok: boolean
  code: string
  jobId?: string
  error?: string
  rawBody: string
}

export function getNetgsmConfig(): NetgsmConfig {
  const usercode = Deno.env.get('NETGSM_USERCODE')
  const password = Deno.env.get('NETGSM_PASSWORD')
  const header = Deno.env.get('NETGSM_HEADER')
  const endpoint =
    Deno.env.get('NETGSM_OTP_ENDPOINT') ??
    Deno.env.get('NETGSM_BASE_URL') ??
    'https://api.netgsm.com.tr/sms/send/otp'

  if (!usercode || !password || !header) {
    throw new Error('Netgsm credentials are not configured')
  }

  return {
    usercode,
    password,
    header,
    endpoint: endpoint.endsWith('/sms/send/otp')
      ? endpoint
      : `${endpoint.replace(/\/$/, '')}/sms/send/otp`,
  }
}

export async function sendNetgsmOtpSms(params: {
  phone: string
  message: string
  config?: NetgsmConfig
}): Promise<NetgsmSendResult> {
  const config = params.config ?? getNetgsmConfig()
  const body = buildOtpXml({
    usercode: config.usercode,
    password: config.password,
    header: config.header,
    phone: params.phone,
    message: params.message,
  })

  const response = await fetch(config.endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/xml; charset=utf-8' },
    body,
  })
  const rawBody = (await response.text()).trim()

  if (!response.ok) {
    return {
      ok: false,
      code: `http_${response.status}`,
      error: `Netgsm HTTP ${response.status}`,
      rawBody,
    }
  }

  return parseNetgsmResponse(rawBody)
}

export function buildOtpMessage(otp: string): string {
  return `Servio doğrulama kodunuz: ${otp}. Kod 5 dakika geçerlidir.`
}

export function normalizePhoneForNetgsm(value: string): string {
  const digits = value.replace(/\D/g, '')
  if (digits.startsWith('90') && digits.length === 12) return digits
  if (digits.startsWith('0') && digits.length === 11) return `9${digits}`
  if (digits.startsWith('5') && digits.length === 10) return `90${digits}`
  return digits
}

function buildOtpXml(params: {
  usercode: string
  password: string
  header: string
  phone: string
  message: string
}): string {
  return `<mainbody>
  <header>
    <usercode>${escapeXml(params.usercode)}</usercode>
    <password>${escapeXml(params.password)}</password>
    <msgheader>${escapeXml(params.header)}</msgheader>
  </header>
  <body>
    <msg><![CDATA[${params.message.replaceAll(']]>', ']]]]><![CDATA[>')}]]></msg>
    <no>${escapeXml(params.phone)}</no>
  </body>
</mainbody>`
}

function parseNetgsmResponse(rawBody: string): NetgsmSendResult {
  const code = firstXmlValue(rawBody, 'code') ?? firstToken(rawBody)
  const jobId = firstXmlValue(rawBody, 'jobid') ?? secondToken(rawBody)
  const error = firstXmlValue(rawBody, 'error') ?? firstXmlValue(rawBody, 'description')
  const ok = code === '0' || code === '00'

  return {
    ok,
    code,
    jobId,
    error: ok ? undefined : error ?? mapNetgsmError(code),
    rawBody,
  }
}

function firstXmlValue(xml: string, tag: string): string | undefined {
  const match = new RegExp(`<${tag}>([^<]+)</${tag}>`, 'i').exec(xml)
  return match?.[1]?.trim()
}

function firstToken(value: string): string {
  return value.split(/\s+/).filter(Boolean)[0] ?? ''
}

function secondToken(value: string): string | undefined {
  return value.split(/\s+/).filter(Boolean)[1]
}

function mapNetgsmError(code: string): string {
  switch (code) {
    case '20':
      return 'Message text or recipient number is invalid'
    case '30':
      return 'Invalid Netgsm credentials or insufficient API permission'
    case '40':
      return 'Sender header is not authorized'
    case '50':
      return 'Netgsm account balance is insufficient'
    case '70':
      return 'Malformed Netgsm request'
    default:
      return 'Netgsm rejected the SMS request'
  }
}

function escapeXml(value: string): string {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;')
}
