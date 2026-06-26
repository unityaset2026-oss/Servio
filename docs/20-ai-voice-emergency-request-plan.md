# AI ile Sesli Acil Talep Olusturma Plani

## Ozet

Kullanici acil servis ekraninda mikrofon butonuna basar, talebini Turkce olarak soyler ve uygulama bu sesi AI destekli analizle acil talep formuna aktarir. Sistem sesli ifadeden baslik, aciklama, kategori ve varsa butce bilgisini cikarir. Kullanici son asamada formu kontrol eder, eksikse butceyi girer ve mevcut acil cagri olusturma akisi ile talebi gonderir.

Bu ozellik mevcut `EmergencyRequestScreen`, `EmergencyRequestController` ve `EmergencyRepository.createEmergencyJob()` akisini bozmayacak sekilde form doldurma yardimcisi olarak tasarlanir. Talep kaydi yine Supabase `create_job` RPC'si uzerinden yapilir.

## Hedef Davranis

1. Kullanici `Acil Servis Cagrisi` ekranindaki mikrofon butonuna basar.
2. Uygulama mikrofon izni ister; izin yoksa kullaniciya Turkce hata/yonlendirme gosterir.
3. Kayit basladiginda ekranda kayit durumu, sure ve durdur/iptal aksiyonlari gorunur.
4. Kullanici ornek olarak "Mutfakta su borusu patladi, her yer su oldu, en fazla 2500 lira verebilirim" der.
5. Ses dosyasi Supabase Edge Function'a gonderilir.
6. Edge Function:
   - Kullaniciyi Supabase JWT ile dogrular.
   - Dosya boyutu, MIME type ve sure limitlerini kontrol eder.
   - Sesi metne cevirir.
   - Metni mevcut aktif kategorilerle birlikte LLM'e verir.
   - Yapilandirilmis JSON olarak baslik, aciklama, kategori eslesmesi, butce ve guven skorlarini dondurur.
7. Flutter sonucu forma uygular:
   - `title`
   - `description`
   - `selectedCategoryId` / `selectedCategoryName`
   - `budgetMin` / `budgetMax`
8. Kullanici formu duzenleyebilir. Butce algilanamadiysa butce alani zorunlu kalir.
9. Kullanici `Acil Cagriyi Baslat` ile mevcut `create_job` RPC'sine talebi gonderir.

## Kapsam

### Dahil

- Acil talep ekranina sesli komut butonu ve kayit durumlari.
- Mikrofon izni ve temel hata durumlari.
- Ses kaydi icin Flutter paketi entegrasyonu.
- Supabase Edge Function ile server-side AI analizi.
- OpenAI API anahtarinin sadece Edge Function ortam degiskeninde tutulmasi.
- Kategori eslestirmesinin aktif kategori listesine gore yapilmasi.
- Butce alaninin acil talep formuna eklenmesi ve sesli komuttan otomatik doldurulmasi.
- Unit/widget testleri ve Edge Function manuel testleri.

### Haric

- Talebi kullanici onayi olmadan otomatik gonderme.
- Canli streaming speech-to-text.
- Provider tarafinda yeni bildirim davranisi.
- Yeni kategori olusturma.
- Odeme/escrow akisini degistirme.

## Mimari Karar

AI entegrasyonu client yerine Supabase Edge Function uzerinden yapilacak.

Nedenleri:

- OpenAI API key client-side koda yazilmaz.
- Dosya boyutu, yetki ve rate limit kontrolleri server tarafinda merkezi uygulanir.
- Kategori listesi DB'den guvenilir sekilde okunur.
- Model/prompt degisiklikleri app release gerektirmeden Edge Function deploy ile guncellenebilir.

Onerilen isleme modeli iki asamalidir:

1. Speech-to-text: Ses dosyasi transcribe edilir.
2. Structured extraction: Transkript aktif kategori listesiyle LLM'e verilir ve sabit JSON semasina parse edilir.

OpenAI tarafinda speech-to-text ve structured outputs yetenekleri kullanilabilir. Uygulama planinda model isimleri environment/config uzerinden yonetilmeli; kod icine kalici model karari gomulmemelidir.

Referanslar:

- OpenAI Speech to Text docs: https://platform.openai.com/docs/guides/speech-to-text
- OpenAI Structured Outputs docs: https://platform.openai.com/docs/guides/structured-outputs
- Supabase Edge Functions docs: https://supabase.com/docs/guides/functions

## Veri Sozlesmesi

### Edge Function

Yeni function:

```text
supabase/functions/analyze-emergency-voice/index.ts
```

Endpoint:

```text
POST /functions/v1/analyze-emergency-voice
Authorization: Bearer <supabase-jwt>
Content-Type: multipart/form-data
```

Form fields:

```text
audio: File
locale: tr-TR
```

Opsiyonel fields:

```text
city
district
```

Basarili response:

```json
{
  "transcript": "Mutfakta su borusu patladi, her yer su oldu, en fazla 2500 lira verebilirim.",
  "title": "Mutfakta su borusu patladi",
  "description": "Mutfakta su borusu patladigi ve su baskini olustugu icin acil tesisat destegi gerekiyor.",
  "category_id": "uuid",
  "category_name": "Tesisat",
  "category_confidence": 0.93,
  "budget_min": null,
  "budget_max": 2500,
  "budget_confidence": 0.88,
  "needs_budget": false,
  "needs_category_confirmation": false,
  "warnings": []
}
```

Dusuk guven response ornegi:

```json
{
  "transcript": "Arabam yolda kaldi, bir usta lazim.",
  "title": "Arac yolda kaldi",
  "description": "Arac yolda kaldigi icin acil yardim gerekiyor.",
  "category_id": null,
  "category_name": null,
  "category_confidence": 0.41,
  "budget_min": null,
  "budget_max": null,
  "budget_confidence": 0,
  "needs_budget": true,
  "needs_category_confirmation": true,
  "warnings": ["Kategori net algilanamadi.", "Butce bilgisi bulunamadi."]
}
```

### LLM JSON Semasi

```json
{
  "type": "object",
  "additionalProperties": false,
  "required": [
    "title",
    "description",
    "category_slug",
    "category_confidence",
    "budget_min",
    "budget_max",
    "budget_confidence",
    "needs_budget",
    "warnings"
  ],
  "properties": {
    "title": {
      "type": "string",
      "maxLength": 80
    },
    "description": {
      "type": "string",
      "maxLength": 280
    },
    "category_slug": {
      "type": ["string", "null"]
    },
    "category_confidence": {
      "type": "number",
      "minimum": 0,
      "maximum": 1
    },
    "budget_min": {
      "type": ["number", "null"],
      "minimum": 0
    },
    "budget_max": {
      "type": ["number", "null"],
      "minimum": 0
    },
    "budget_confidence": {
      "type": "number",
      "minimum": 0,
      "maximum": 1
    },
    "needs_budget": {
      "type": "boolean"
    },
    "warnings": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```

### Butce Kurallari

- "2500 lira", "maksimum 2500", "butcem 2500" ifadeleri `budget_max = 2500` olarak kaydedilir.
- "1500 ile 2500 arasi" ifadeleri `budget_min = 1500`, `budget_max = 2500` olarak kaydedilir.
- "Uygun olsun", "butce sonra" gibi belirsiz ifadelerde butce bos kalir ve kullaniciya zorunlu alan olarak gosterilir.
- Para birimi MVP'de TRY kabul edilir; farkli para birimi algilanirsa uyari donulur ve otomatik doldurma yapilmaz.
- Negatif, asiri dusuk veya asiri yuksek degerler client ve server tarafinda validate edilir.

## Flutter Degisiklikleri

### Paketler

`pubspec.yaml` icin aday paketler:

```yaml
record: ^latest
permission_handler: ^latest
```

Not: Versiyonlar implementasyon sirasinda pub.dev uzerinden guncel stabil surume sabitlenmeli.

### Platform Izinleri

Android:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

iOS:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Acil talebinizi sesli olarak olusturmak icin mikrofon erisimi gerekir.</string>
```

### Yeni Domain Model

```text
lib/features/emergency/domain/emergency_voice_analysis.dart
```

Alanlar:

- `transcript`
- `title`
- `description`
- `categoryId`
- `categoryName`
- `categoryConfidence`
- `budgetMin`
- `budgetMax`
- `budgetConfidence`
- `needsBudget`
- `needsCategoryConfirmation`
- `warnings`

Freezed + JSON serialization kullanilir; generated dosyalar commit edilir.

### Repository

`EmergencyRepository` icine eklenecek method:

```dart
Future<EmergencyVoiceAnalysis> analyzeVoiceRequest({
  required File audioFile,
  String locale = 'tr-TR',
  String? city,
  String? district,
});
```

Bu method Supabase Functions invoke veya HTTP multipart ile `analyze-emergency-voice` function'ini cagirir. Supabase Flutter multipart destegi yetersiz kalirsa `http.MultipartRequest` kullanilir; Authorization header Supabase session access token ile eklenir.

### Controller

`EmergencyRequestState` yeni alanlar:

- `budgetMin`
- `budgetMax`
- `recording`
- `analyzingVoice`
- `voiceTranscript`
- `voiceWarnings`
- `voiceErrorMessage`
- `categoryNeedsConfirmation`

Yeni methodlar:

- `setBudget({double? min, double? max})`
- `startVoiceRecording()`
- `stopAndAnalyzeVoice()`
- `cancelVoiceRecording()`
- `applyVoiceAnalysis(EmergencyVoiceAnalysis analysis)`

`canSubmit` guncellemesi:

```text
selectedCategoryId != null
title.trim().isNotEmpty
latitude != null
longitude != null
budgetMax veya budgetMin dolu
!submitting
!recording
!analyzingVoice
```

`submit()` payload'ina eklenecek alanlar:

- `budget_min`
- `budget_max`

### UI

`EmergencyRequestScreen` icinde:

- Baslik/aciklama alanlarinin ustune veya header altina mikrofon butonu eklenir.
- Kayit sirasinda buton durumu:
  - idle: `Sesli Talep Olustur`
  - recording: sure + `Durdur` + `Iptal`
  - analyzing: progress + `Talep analiz ediliyor...`
- Analiz sonrasi transcript kisa bir bilgi kutusunda gosterilir.
- Warnings varsa Turkce uyarilar listelenir.
- Kategori dusuk guvenle geldiyse kategori alaninda "Kontrol edin" durumu gosterilir.
- Bütce input'u eklenir:
  - Tek alan: `Butce`
  - Ileri ihtiyac icin state `budgetMin`/`budgetMax` tutar; UI ilk fazda `budgetMax` olarak davranabilir.

## Supabase Edge Function Tasarimi

### Environment Variables

```text
OPENAI_API_KEY
OPENAI_TRANSCRIBE_MODEL
OPENAI_EXTRACT_MODEL
EMERGENCY_VOICE_MAX_BYTES
EMERGENCY_VOICE_MAX_SECONDS
```

### Guvenlik

- Function yalnizca authenticated kullanicilar icin calisir.
- `SUPABASE_SERVICE_ROLE_KEY` sadece function icinde kategori okumak icin kullanilir.
- Client'a OpenAI key veya service role key donulmez.
- Max dosya boyutu MVP icin 8-10 MB ile sinirlanir.
- Max kayit suresi MVP icin 30-45 saniye ile sinirlanir.
- MIME allowlist: `audio/m4a`, `audio/mp4`, `audio/aac`, `audio/wav`, `audio/webm`.
- Rate limit onerisi: kullanici basina dakikada 3 analiz, gunluk 30 analiz. Ilk fazda DB tablosu veya Upstash benzeri harici rate limit yerine function icinde basit `voice_analysis_events` tablosu ile uygulanabilir.
- Function output'u server tarafinda sanitize edilir; title/aciklama uzunluklari kesilir.

### Kategori Esleme

Function aktif kategorileri DB'den okur:

```sql
select id, name, slug
from public.categories
where is_active = true
order by sort_order, name;
```

LLM sadece verilen kategori slug'larindan birini secebilir. Donen slug server tarafinda kategori listesine tekrar map edilir. Eslesme yoksa `category_id = null` donulur.

### Prompt Ilkeleri

- Cevap dili Turkce.
- Baslik 80 karakteri gecmez.
- Aciklama 280 karakteri gecmez.
- Kategori sadece saglanan listeden secilir.
- Butce yoksa tahmin uretilmez.
- Belirsiz kategori veya butcede dusuk confidence donulur.
- Kullanicinin soyledigi hassas/ilgisiz bilgiler aciklamaya tasinmaz.

## Hata Durumlari

| Durum | Kullanici Mesaji | Davranis |
|---|---|---|
| Mikrofon izni reddedildi | Mikrofon izni olmadan sesli talep olusturulamaz. | Form manuel kullanilabilir kalir |
| Kayit cok kisa | Talebi algilamak icin biraz daha uzun anlatin. | Tekrar kayit onerilir |
| Dosya cok buyuk | Ses kaydi cok uzun. Lutfen daha kisa anlatin. | Kayit sifirlanir |
| Transcription basarisiz | Ses anlasilamadi. Manuel doldurabilir veya tekrar deneyebilirsiniz. | Form korunur |
| LLM parse basarisiz | Talep analiz edilemedi. Lutfen manuel doldurun. | Form korunur |
| Kategori dusuk guven | Kategori net algilanamadi, lutfen kontrol edin. | Kategori secimi zorunlu kalir |
| Butce yok | Lutfen butce girin. | Submit disabled |

## Test Plani

### Unit Test

- `EmergencyVoiceAnalysis.fromJson` tum alanlari dogru parse eder.
- `EmergencyRequestController.applyVoiceAnalysis` title, description, kategori ve butceyi state'e yazar.
- Butce yoksa `canSubmit` false kalir.
- Butce varsa ve diger zorunlu alanlar doluysa `canSubmit` true olur.
- Dusuk kategori guveni varsa `categoryNeedsConfirmation` true olur.
- `submit()` payload'ina `budget_min` / `budget_max` eklenir.

### Widget Test

- Mikrofon idle/recording/analyzing durumlari dogru render edilir.
- Analiz sonucu geldikten sonra text field'lar dolu gorunur.
- Butce alanina sesli analizden gelen deger yazilir.
- Hata banner'i transcribe/parse hatalarini Turkce gosterir.
- Submit butonu butce olmadan disabled kalir.

### Repository Test

- `analyzeVoiceRequest()` Authorization header ile function'a multipart request gonderir.
- Basarili response `EmergencyVoiceAnalysis` modeline map edilir.
- 401/413/500 gibi hatalar `RepositoryException` veya mevcut error mapper davranisina uygun normalize edilir.

### Edge Function Manuel Test

```bash
supabase functions serve analyze-emergency-voice --env-file supabase/.env.local
```

Ornek cagrilar:

- "Lavabonun altindan su akiyor, tesisatci lazim, butcem 1500 lira."
- "Elektrik panosundan koku geliyor, acil elektrikci lazim."
- "Kapida kaldim, cilingir gerekiyor, 1000 liraya kadar olur."
- Gurultulu/eksik ses kaydi.
- Kategorisi belirsiz talep.

### Regresyon

- Mevcut manuel acil talep olusturma akisi calismaya devam eder.
- Provider acil is listesi ve kabul akisi degismez.
- `flutter analyze` 0 hata/uyari.
- `flutter test` yesil.
- Model/freezed degisikligi varsa `dart run build_runner build --delete-conflicting-outputs` calistirilir.

## Uygulama Fazlari

### Faz 1 - Temel Form ve State

- `EmergencyRequestState` icine butce alanlarini ekle.
- `EmergencyRequestController.setBudget()` ve submit payload'ini guncelle.
- `EmergencyRequestScreen` icine butce input'u ekle.
- `canSubmit` icin butce zorunlulugunu netlestir.
- Controller/widget testlerini guncelle.

### Faz 2 - Voice Analysis Model ve Repository

- `EmergencyVoiceAnalysis` domain modelini ekle.
- `EmergencyRepository.analyzeVoiceRequest()` methodunu ekle.
- Multipart request ve error mapping testlerini yaz.

### Faz 3 - Edge Function

- `supabase/functions/analyze-emergency-voice/index.ts` ekle.
- Auth, file validation, kategori okuma, transcription ve structured extraction adimlarini uygula.
- Environment variable dokumantasyonunu `.env.example` veya setup dokumanina ekle.
- Manuel curl testlerini hazirla.

### Faz 4 - UI Kayit Deneyimi

- `record` ve gerekli permission paketlerini ekle.
- Android/iOS mikrofon izinlerini ekle.
- Mikrofon butonu, recording/analyzing UI state'leri ve iptal akisini ekle.
- Analiz sonucunu forma uygula.
- Transcript ve warning UI'larini ekle.

### Faz 5 - Kalite ve Sertlestirme

- Rate limit veya analiz event tablosu ekle.
- Edge Function output sanitization testlerini tamamla.
- Hata mesajlarini Turkce ve aksiyon odakli hale getir.
- `flutter analyze`, `flutter test`, gerekiyorsa `supabase functions serve` manuel kontrollerini tamamla.

## Kabul Kriterleri

- Kullanici sesli komutla acil talep formundaki baslik, aciklama ve kategori alanlarini otomatik doldurabilir.
- Kullanici sesli komutta butce soylediyse butce alani otomatik dolar.
- Kullanici butce soylemediyse butce girmeden acil cagri baslatamaz.
- Kullanici AI sonucunu gondermeden once duzenleyebilir.
- Kategori guveni dusukse kullanici kategori secmeye yonlendirilir.
- OpenAI API key ve Supabase service role key client tarafina cikmaz.
- Mevcut manuel acil cagri olusturma akisi korunur.
- `create_job` RPC'sine `budget_min` / `budget_max` dogru payload ile gider.
- Unit/widget testleri ve `flutter analyze` basarili olur.

## Riskler ve Onlemler

| Risk | Etki | Onlem |
|---|---|---|
| Gurultulu ses yanlis analiz edilir | Yanlis kategori/baslik | Guven skoru, kullanici onayi, manuel duzenleme |
| Kategori hallucination | Gecersiz kategori | LLM'e sadece aktif slug listesi, server-side map kontrolu |
| API maliyeti artar | Operasyonel maliyet | Sure/dosya limiti, rate limit, kisa prompt |
| Network zayif | Analiz gecikir | Manuel form akisini her zaman aktif tut |
| Mikrofon izinleri eksik | Ozellik kullanilamaz | Platform izinlerini release oncesi kontrol et |
| Butce yanlis parse edilir | Yanlis beklenti | Butce alanini editable tut, confidence dusukse warning goster |

## Acik Kararlar

- UI tek butce alani mi gosterecek, yoksa min/max araligi mi? Oneri: MVP'de tek `Butce` alani gosterip `budget_max` olarak kaydetmek.
- Kayit suresi limiti kac saniye olacak? Oneri: 30 saniye.
- Rate limit ilk fazda gerekli mi? Oneri: Edge Function deploy ile birlikte basit kullanici bazli gunluk/dakikalik limit eklemek.
- LLM model isimleri hangi config isimleriyle yonetilecek? Oneri: `OPENAI_TRANSCRIBE_MODEL` ve `OPENAI_EXTRACT_MODEL`.
