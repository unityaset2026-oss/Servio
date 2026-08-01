import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { AwsClient } from 'https://esm.sh/aws4fetch'

const R2_ACCESS_KEY_ID = Deno.env.get('R2_ACCESS_KEY_ID')!
const R2_SECRET_ACCESS_KEY = Deno.env.get('R2_SECRET_ACCESS_KEY')!
const R2_BUCKET_NAME = Deno.env.get('R2_BUCKET_NAME')!
const R2_ACCOUNT_ID = Deno.env.get('R2_ACCOUNT_ID')!
const R2_PUBLIC_MEDIA_DOMAIN = Deno.env.get('R2_PUBLIC_MEDIA_DOMAIN')

const r2 = new AwsClient({
  accessKeyId: R2_ACCESS_KEY_ID,
  secretAccessKey: R2_SECRET_ACCESS_KEY,
  service: 's3',
  region: 'auto',
})

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  if (req.method !== 'GET' && req.method !== 'HEAD') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }

  try {
    const url = new URL(req.url)
    const prefix = '/r2-public-object/'
    const prefixIndex = url.pathname.indexOf(prefix)
    const objectKey = prefixIndex >= 0
      ? decodeURIComponent(url.pathname.slice(prefixIndex + prefix.length))
      : ''

    if (!objectKey || objectKey.includes('..')) {
      return new Response(JSON.stringify({ error: 'Invalid object key' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // When variant params (w, h, fit, format) are present and a public media
    // domain is configured, redirect to Cloudflare Image Resizing delivery URL.
    const width = url.searchParams.get('w');
    const height = url.searchParams.get('h');
    const fit = url.searchParams.get('fit') || 'cover';
    const format = url.searchParams.get('format') || 'auto';

    if (width && height && R2_PUBLIC_MEDIA_DOMAIN) {
      const transformPath = `/cdn-cgi/image/width=${width},height=${height},fit=${fit},format=${format}/${objectKey}`;
      const redirectUrl = `https://${R2_PUBLIC_MEDIA_DOMAIN}${transformPath}`;
      return new Response(null, {
        status: 302,
        headers: {
          ...corsHeaders,
          Location: redirectUrl,
        },
      });
    }

    // Strip variant query params before proxying to R2.
    // R2 ignores them but keeping the URL clean avoids confusion.
    const endpoint = `https://${R2_ACCOUNT_ID}.r2.cloudflarestorage.com/${R2_BUCKET_NAME}/${objectKey}`
    const r2Response = await r2.fetch(endpoint, { method: req.method })

    if (!r2Response.ok) {
      return new Response(JSON.stringify({ error: 'Media not found' }), {
        status: r2Response.status,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    const headers = new Headers(corsHeaders)
    const contentType = r2Response.headers.get('Content-Type')
    const contentLength = r2Response.headers.get('Content-Length')
    const etag = r2Response.headers.get('ETag')
    const lastModified = r2Response.headers.get('Last-Modified')

    if (contentType) headers.set('Content-Type', contentType)
    if (contentLength) headers.set('Content-Length', contentLength)
    if (etag) headers.set('ETag', etag)
    if (lastModified) headers.set('Last-Modified', lastModified)
    headers.set('Cache-Control', 'public, max-age=31536000, immutable')

    return new Response(req.method === 'HEAD' ? null : r2Response.body, {
      status: 200,
      headers,
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
