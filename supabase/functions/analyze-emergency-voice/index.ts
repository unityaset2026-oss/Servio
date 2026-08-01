import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const openaiApiKey = Deno.env.get('OPENAI_API_KEY')!;
const openaiTranscribeModel = Deno.env.get('OPENAI_TRANSCRIBE_MODEL') || 'whisper-1';
const openaiExtractModel = Deno.env.get('OPENAI_EXTRACT_MODEL') || 'gpt-4o-mini';
const maxBytes = parseInt(Deno.env.get('EMERGENCY_VOICE_MAX_BYTES') || '8388608', 10); // 8 MB

const ALLOWED_MIME_TYPES = [
  'audio/m4a',
  'audio/mp4',
  'audio/aac',
  'audio/wav',
  'audio/webm',
  'audio/mpeg',
  'audio/mp3',
  'audio/ogg',
];

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const supabase = createClient(supabaseUrl, supabaseServiceKey);

interface Category {
  id: string;
  name: string;
  slug: string;
}

function normalizeText(value: string): string {
  return value.replace(/\s+/g, ' ').trim();
}

function hasReporterLanguage(value: string): boolean {
  return /\b(kullanıcı|müşteri|kişi|belirtiyor|ifade ediyor|söylüyor|aktarıyor)\b/i
    .test(value);
}

function cleanDescription(description: string, transcript: string): string {
  const includesReporterLanguage = hasReporterLanguage(description);
  const cleaned = normalizeText(description)
    .replace(/^(kullanıcı|müşteri|kişi)\s*,?\s+/i, '')
    .replace(/\s+(belirtiyor|ifade ediyor|söylüyor|aktarıyor)\.?$/i, '.')
    .trim();

  if (!includesReporterLanguage && !hasReporterLanguage(cleaned)) {
    return cleaned;
  }

  return cleanTranscriptFallback(transcript);
}

function cleanTranscriptFallback(transcript: string): string {
  return normalizeText(transcript)
    .replace(/\b(aracım|arabam)\b/gi, 'Araç')
    .replace(/\bistiyorum\b/gi, 'gerekiyor')
    .trim();
}

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    // 1. Auth
    const authHeader = req.headers.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return new Response(
        JSON.stringify({ error: 'Unauthorized' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const token = authHeader.replace('Bearer ', '');
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);

    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'Invalid token' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 2. Parse multipart/form-data
    const contentType = req.headers.get('Content-Type') || '';
    if (!contentType.includes('multipart/form-data')) {
      return new Response(
        JSON.stringify({ error: 'Expected multipart/form-data' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const form = await req.formData();
    const audioFile = form.get('audio');
    const locale = (form.get('locale') as string) || 'tr-TR';
    const city = form.get('city') as string | null;
    const district = form.get('district') as string | null;

    if (!audioFile || !(audioFile instanceof File)) {
      return new Response(
        JSON.stringify({ error: 'Audio file is required' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 3. Validate file size
    if (audioFile.size > maxBytes) {
      return new Response(
        JSON.stringify({ error: 'Ses kaydı çok uzun. Lütfen daha kısa anlatın.' }),
        { status: 413, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 4. Validate MIME type
    if (!ALLOWED_MIME_TYPES.includes(audioFile.type)) {
      return new Response(
        JSON.stringify({ error: `Desteklenmeyen ses formatı: ${audioFile.type}` }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 5. Rate limit check
    const { data: recentEvents, error: rateLimitError } = await supabase
      .from('voice_analysis_events')
      .select('created_at')
      .eq('profile_id', user.id)
      .gte('created_at', new Date(Date.now() - 60000).toISOString())
      .order('created_at', { ascending: false });

    if (!rateLimitError && recentEvents && recentEvents.length >= 3) {
      return new Response(
        JSON.stringify({ error: 'Çok fazla deneme yaptınız. Lütfen biraz bekleyin.' }),
        { status: 429, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // Log attempt before OpenAI calls so every attempt counts toward rate limit.
    await supabase.from('voice_analysis_events').insert({
      profile_id: user.id,
      transcript: null,
      category_id: null,
      category_confidence: null,
      budget_max: null,
      warnings: null,
    });

    // 6. Fetch active categories
    const { data: categories, error: catError } = await supabase
      .from('categories')
      .select('id, name, slug')
      .eq('is_active', true)
      .order('sort_order', { ascending: true });

    if (catError || !categories || categories.length === 0) {
      return new Response(
        JSON.stringify({ error: 'Kategori listesi alınamadı.' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 7. Transcribe audio via OpenAI
    const transcriptForm = new FormData();
    transcriptForm.append('file', audioFile);
    transcriptForm.append('model', openaiTranscribeModel);
    transcriptForm.append('language', locale.split('-')[0]);

    const transcribeResponse = await fetch(
      'https://api.openai.com/v1/audio/transcriptions',
      {
        method: 'POST',
        headers: { 'Authorization': `Bearer ${openaiApiKey}` },
        body: transcriptForm,
      },
    );

    if (!transcribeResponse.ok) {
      const errText = await transcribeResponse.text();
      console.error('Transcription failed:', transcribeResponse.status, errText);
      return new Response(
        JSON.stringify({ error: 'Ses anlaşılamadı. Manuel doldurabilir veya tekrar deneyebilirsiniz.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const transcribeData = await transcribeResponse.json();
    const transcript: string = transcribeData.text?.trim() || '';

    if (!transcript || transcript.length < 3) {
      return new Response(
        JSON.stringify({ error: 'Talebi algılamak için biraz daha uzun anlatın.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 8. Structured extraction via OpenAI
    const categoryList = (categories as Category[]).map((c) => ({
      id: c.id,
      name: c.name,
      slug: c.slug,
    }));

    const systemPrompt = `Sen bir acil servis çağrısı analiz asistanısın. Kullanıcının Türkçe sesli ifadesinden acil talep bilgilerini çıkar.

Kurallar:
- Başlık en fazla 80 karakter.
- Açıklama en fazla 280 karakter, kullanıcının sorununu net ve kısa özetle.
- Açıklama doğrudan talep metni gibi yazılır; "Kullanıcı...", "müşteri...", "belirtiyor", "ifade ediyor" gibi rapor dili kullanılmaz.
- Açıklama bir servis sağlayıcının göreceği kısa iş özeti olmalı: sorun + ihtiyaç. Birinci şahıs veya rapor anlatımı kullanma.
- Kategori sadece verilen listeden seçilir. Listedeki slug'lardan birini tam olarak kullan.
- Bütçe varsa sayı olarak çıkar. Yoksa null bırak, tahmin üretme.
- "maksimum X", "en fazla X", "X lira", "bütçem X" → budget_max = X
- "X ile Y arası", "X - Y arası" → budget_min = X, budget_max = Y
- Belirsiz/eksik bilgilerde düşük confidence döndür.
- Kullanıcının söylediği hassas/ilgisiz kişisel bilgileri açıklamaya taşıma.
- Cevap dili Türkçe.
- warnings dizisinde eksik/şüpheli konuları kısa Türkçe belirt.`;

    const userPrompt = `Aktif kategoriler: ${JSON.stringify(categoryList)}

Kullanıcı transkripti: "${transcript}"

${city ? `Şehir: ${city}` : ''}
${district ? `İlçe: ${district}` : ''}

Yukarıdaki transkripti analiz et ve JSON çıktısını üret.`;

    const extractionMessages = [
      { role: 'system', content: systemPrompt },
      { role: 'user', content: userPrompt },
    ];
    const extractionBasePayload = {
      model: openaiExtractModel,
      messages: extractionMessages,
      temperature: 0.1,
      max_tokens: 800,
    };

    let extractResponse = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${openaiApiKey}`,
      },
      body: JSON.stringify({
        ...extractionBasePayload,
        response_format: {
          type: 'json_schema',
          json_schema: {
            name: 'emergency_voice_analysis',
            strict: true,
            schema: {
              type: 'object',
              additionalProperties: false,
              required: [
                'title',
                'description',
                'category_slug',
                'category_confidence',
                'budget_min',
                'budget_max',
                'budget_confidence',
                'needs_budget',
                'warnings',
              ],
              properties: {
                title: { type: 'string', maxLength: 80 },
                description: { type: 'string', maxLength: 280 },
                category_slug: { type: ['string', 'null'] },
                category_confidence: { type: 'number', minimum: 0, maximum: 1 },
                budget_min: { type: ['number', 'null'], minimum: 0 },
                budget_max: { type: ['number', 'null'], minimum: 0 },
                budget_confidence: { type: 'number', minimum: 0, maximum: 1 },
                needs_budget: { type: 'boolean' },
                warnings: {
                  type: 'array',
                  items: { type: 'string' },
                },
              },
            },
          },
        },
      }),
    });

    if (!extractResponse.ok) {
      const errText = await extractResponse.text();
      console.error('Extraction failed:', extractResponse.status, errText);

      extractResponse = await fetch('https://api.openai.com/v1/chat/completions', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${openaiApiKey}`,
        },
        body: JSON.stringify({
          ...extractionBasePayload,
          messages: [
            ...extractionMessages,
            {
              role: 'system',
              content: 'Yalnızca geçerli JSON döndür. Markdown, açıklama veya kod bloğu ekleme.',
            },
          ],
          response_format: { type: 'json_object' },
        }),
      });

      if (!extractResponse.ok) {
        const fallbackErrText = await extractResponse.text();
        console.error('Extraction fallback failed:', extractResponse.status, fallbackErrText);
        return new Response(
          JSON.stringify({ error: 'Talep analiz edilemedi. Lütfen manuel doldurun.' }),
          { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
        );
      }
    }

    const extractData = await extractResponse.json();
    const content = extractData.choices?.[0]?.message?.content;

    if (!content) {
      return new Response(
        JSON.stringify({ error: 'Talep analiz edilemedi. Lütfen manuel doldurun.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    let parsed: Record<string, unknown>;
    try {
      parsed = JSON.parse(content);
    } catch {
      return new Response(
        JSON.stringify({ error: 'Talep analiz edilemedi. Lütfen manuel doldurun.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // 9. Map category slug to id/name and validate
    const categorySlug = (parsed.category_slug as string) || null;
    let categoryId: string | null = null;
    let categoryName: string | null = null;
    let categoryConfidence = Math.max(0, Math.min(1, (parsed.category_confidence as number) || 0));

    if (categorySlug) {
      const matched = (categories as Category[]).find(
        (c) => c.slug.toLowerCase() === categorySlug.toLowerCase(),
      );
      if (matched) {
        categoryId = matched.id;
        categoryName = matched.name;
      }
    }

    // If slug didn't match any active category, null it out
    if (categorySlug && !categoryId) {
      categoryConfidence = 0;
      if (!Array.isArray(parsed.warnings)) {
        parsed.warnings = [];
      }
      (parsed.warnings as string[]).push('Kategori net algılanamadı.');
    }

    // If confidence is low, flag for confirmation
    const needsCategoryConfirmation = categoryConfidence < 0.7;

    // 10. Sanitize and build response
    const rawTitle = (parsed.title as string) || transcript.substring(0, 80);
    const rawDescription = cleanDescription(
      (parsed.description as string) || transcript.substring(0, 280),
      transcript,
    );
    const budgetConfidence = Math.max(0, Math.min(1, (parsed.budget_confidence as number) || 0));

    let budgetMin: number | null = null;
    let budgetMax: number | null = null;

    if (typeof parsed.budget_min === 'number' && parsed.budget_min > 0) {
      budgetMin = parsed.budget_min;
    }
    if (typeof parsed.budget_max === 'number' && parsed.budget_max > 0) {
      budgetMax = parsed.budget_max;
    }

    // Validate budget values are reasonable
    if (budgetMin !== null && (budgetMin < 1 || budgetMin > 1000000)) {
      budgetMin = null;
    }
    if (budgetMax !== null && (budgetMax < 1 || budgetMax > 1000000)) {
      budgetMax = null;
    }
    if (budgetMin !== null && budgetMax !== null && budgetMin > budgetMax) {
      const tmp = budgetMin;
      budgetMin = budgetMax;
      budgetMax = tmp;
    }

    const needsBudget = budgetMin === null && budgetMax === null;

    if (needsBudget && budgetConfidence > 0.5) {
      if (!Array.isArray(parsed.warnings)) {
        parsed.warnings = [];
      }
      (parsed.warnings as string[]).push('Bütçe bilgisi bulunamadı.');
    }

    const warnings = Array.isArray(parsed.warnings)
      ? (parsed.warnings as string[]).slice(0, 5)
      : [];

    const result = {
      transcript,
      title: rawTitle.substring(0, 80),
      description: rawDescription.substring(0, 280),
      category_id: categoryId,
      category_name: categoryName,
      category_confidence: categoryConfidence,
      budget_min: budgetMin,
      budget_max: budgetMax,
      budget_confidence: budgetConfidence,
      needs_budget: needsBudget,
      needs_category_confirmation: needsCategoryConfirmation,
      warnings,
    };

    // 11. Return result (rate-limit event already logged before OpenAI calls).
    return new Response(
      JSON.stringify(result),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (error) {
    console.error('Unexpected error:', (error as Error).message, (error as Error).stack);
    return new Response(
      JSON.stringify({ error: 'Talep analiz edilemedi. Lütfen manuel doldurun.' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
