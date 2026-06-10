# İyzico Pazaryeri Ödeme Entegrasyonu

## Mimari: Neden Ara Katman Gerekli?

İyzico API anahtarları (apiKey, secretKey) istemci tarafında saklanamaz — APK/IPA'dan çıkarılabilir. Bu yüzden ödeme istekleri doğrudan Flutter'dan İyzico'ya gitmez.

```
┌──────────────┐      ┌─────────────────────┐      ┌──────────┐
│ Flutter App  │ ---> │ Supabase Edge Func.  │ ---> │  İyzico  │
│ (kart bilgi) │      │ (apiKey güvende)     │      │   API    │
└──────────────┘      └─────────────────────┘      └──────────┘
```

**Supabase Edge Functions** (Deno runtime), ayrı bir sunucu kurmadan bu ara katmanı sağlar. Projede zaten bildirimler için kullanılan Edge Function altyapısına İyzico istekleri eklenir.

### Akış

```
1. Flutter → kart bilgilerini al, Edge Function'a gönder
2. Edge Function → İyzico'ya ödeme isteği yap (3D Secure başlat)
3. Edge Function → 3D Secure HTML'ini Flutter'a döndür
4. Flutter → WebView'de 3D Secure göster
5. İyzico → callback URL'ine sonucu bildir
6. Edge Function → sonucu transactions tablosuna yaz
```

### Alternatif Mimari Karşılaştırması

| Yaklaşım | Artıları | Eksileri |
|---|---|---|
| **Supabase Edge Functions** | Mevcut stack'te, ayrı sunucu yok, otomatik ölçeklenir | Cold start (~1sn), Deno limitleri |
| Ayrı Node.js/Go backend | Tam kontrol, limitsiz | Ek sunucu maliyeti, DevOps yükü |
| Doğrudan Flutter'dan | Kod basit | **Güvenlik açığı: API key çalınır** |

### Komisyon Modeli

| İşlem | Oran |
|---|---|
| Varsayılan platform komisyonu | %15 |
| Varsayılan hizmet veren aktarımı | %85 |
| Acil servis varsayılan ek komisyonu | +%5 (toplam %20) |
| Minimum komisyon | 25 TL |

PRD gereği komisyon oranı admin panelden kategori veya kullanıcı bazlı değiştirilebilir.
Ödeme anında geçerli oran `commission_rules` tablosundan hesaplanır ve transaction kaydına
snapshot olarak yazılır. Öncelik sırası:

1. Kullanıcıya özel aktif komisyon kuralı
2. Kategoriye özel aktif komisyon kuralı
3. Acil servis varsayılan kuralı
4. Platform varsayılanı

---

## İyzico Başvuru Süreci

### Gereken Belgeler

1. **Şirket bilgileri:**
   - Vergi levhası
   - Ticaret sicil gazetesi
   - İmza sirküleri
   - Faaliyet belgesi

2. **Yetkili bilgileri:**
   - Kimlik fotokopisi (ön/arka)
   - İmza beyannamesi

3. **Web sitesi/uygulama:**
   - Gizlilik politikası URL'si
   - Kullanım koşulları URL'si
   - İade/iptal politikası URL'si
   - Uygulama ekran görüntüleri

4. **Banka hesabı:**
   - Platformun tahsilat yapacağı IBAN
   - Varsa alt işletme hesapları

### Başvuru Adımları

1. https://www.iyzico.com → "Hemen Başvur"
2. "Pazaryeri Çözümü" seç
3. Belgeleri yükle
4. Entegrasyon testi için sandbox bilgileri gelir (1-3 iş günü)
5. Canlıya geçiş onayı (1-2 hafta)

### Sandbox → Canlı Geçiş

```
Sandbox API: https://sandbox-api.iyzipay.com
Canlı API:   https://api.iyzipay.com

Sandbox test kartları:
- 5890040000000016 (Başarılı)
- 5526080000000006 (Başarısız)
- 4766620000000001 (3D Secure)
```

---

## Veritabanı Şeması (Ek Tablolar)

```sql
-- ============================================================
-- 13. TRANSACTIONS (Ödeme İşlemleri)
-- ============================================================
CREATE TABLE public.transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  offer_id UUID NOT NULL REFERENCES public.offers(id),
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),

  -- Ödeme detayları
  amount NUMERIC(10,2) NOT NULL,
  commission_rate NUMERIC(4,2) DEFAULT 15.00,
  commission_amount NUMERIC(10,2) GENERATED ALWAYS AS (amount * commission_rate / 100) STORED,
  provider_amount NUMERIC(10,2) GENERATED ALWAYS AS (amount * (100 - commission_rate) / 100) STORED,

  -- İyzico referansları
  payment_id TEXT UNIQUE,              -- İyzico ödeme ID (paymentId)
  payment_transaction_id TEXT UNIQUE,   -- İyzico işlem ID (paymentTransactionId)
  sub_merchant_key TEXT,               -- Alt işletme (hizmet veren) key
  sub_merchant_price NUMERIC(10,2),    -- Alt işletmeye aktarılan
  sub_merchant_payout_rate NUMERIC(4,2) DEFAULT 85.00,
  sub_merchant_payout_amount NUMERIC(10,2),

  -- Durum
  payment_status TEXT NOT NULL CHECK (payment_status IN (
    'pending',        -- Ödeme bekliyor
    'paid',           -- Ödeme yapıldı (platform havuzunda)
    'transferred',    -- Hizmet verene aktarıldı
    'refunded',       -- İade edildi
    'partially_refunded',
    'failed'          -- Başarısız
  )) DEFAULT 'pending',

  -- Zaman damgaları
  paid_at TIMESTAMPTZ,
  transferred_at TIMESTAMPTZ,
  refunded_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_transactions_job_id ON public.transactions(job_id);
CREATE INDEX idx_transactions_customer_id ON public.transactions(customer_id);
CREATE INDEX idx_transactions_payment_status ON public.transactions(payment_status);

-- ============================================================
-- 14. PROVIDER_SUB_MERCHANTS (Hizmet Veren Alt İşletme Kayıtları)
-- ============================================================
CREATE TABLE public.provider_sub_merchants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id) UNIQUE,

  -- İyzico alt işletme bilgileri
  sub_merchant_key TEXT UNIQUE NOT NULL,  -- İyzico tarafından atanır
  sub_merchant_status TEXT CHECK (sub_merchant_status IN (
    'pending', 'active', 'suspended', 'rejected'
  )) DEFAULT 'pending',

  -- Alt işletme detayları (İyzico'ya gönderilecek)
  name TEXT NOT NULL,                     -- İşletme adı (hizmet verenin adı)
  email TEXT NOT NULL,
  gsm_number TEXT NOT NULL,
  iban TEXT NOT NULL,
  tax_office TEXT,                        -- Vergi dairesi
  tax_number TEXT,                        -- TCKN/VKN
  identity_number TEXT,                   -- TC Kimlik No
  legal_company_title TEXT,               -- Yasal şirket unvanı
  address TEXT,
  district TEXT,
  city TEXT,

  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 15. PAYOUT_REQUESTS (Hizmet Veren Ödeme Talepleri)
-- İş tamamlandıktan sonra hizmet verenin parasını çekme kaydı
-- ============================================================
CREATE TABLE public.payout_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  transaction_id UUID NOT NULL REFERENCES public.transactions(id),
  amount NUMERIC(10,2) NOT NULL,
  iban TEXT NOT NULL,
  status TEXT CHECK (status IN ('pending', 'processing', 'completed', 'failed')) DEFAULT 'pending',
  iyzico_payout_id TEXT,                 -- İyzico payout referansı
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 16. REFUND_REQUESTS (İade Talepleri)
-- ============================================================
CREATE TABLE public.refund_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID NOT NULL REFERENCES public.transactions(id),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  requested_by UUID NOT NULL REFERENCES public.profiles(id),
  reason TEXT NOT NULL,
  amount NUMERIC(10,2) NOT NULL,
  status TEXT CHECK (status IN ('pending', 'approved', 'rejected', 'processed')) DEFAULT 'pending',
  admin_note TEXT,
  iyzico_refund_id TEXT,                 -- İyzico iade referansı
  processed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## İyzico Entegrasyonu (Flutter)

### pubspec.yaml'a Ekle

```yaml
dependencies:
  iyzico: ^1.0.0  # İyzico Dart SDK (veya HTTP istekleriyle manuel)
  http: ^1.2.0
  crypto: ^3.0.0  # İyzico imza için
```

### Yapılandırma

```dart
// lib/features/payments/data/iyzico_config.dart
class IyzicoConfig {
  // Sandbox
  static const String sandboxApiKey = 'sandbox-...';
  static const String sandboxSecretKey = 'sandbox-...';
  static const String sandboxBaseUrl = 'https://sandbox-api.iyzipay.com';

  // Canlı
  static const String apiKey = 'LIVE_API_KEY';
  static const String secretKey = 'LIVE_SECRET_KEY';
  static const String baseUrl = 'https://api.iyzipay.com';

  // Ortama göre seç
  static bool get isSandbox => true; // MVP'de sandbox

  static String get currentApiKey => isSandbox ? sandboxApiKey : apiKey;
  static String get currentSecretKey => isSandbox ? sandboxSecretKey : secretKey;
  static String get currentBaseUrl => isSandbox ? sandboxBaseUrl : baseUrl;
}
```

### PaymentRepository (Flutter Tarafı — Edge Function çağırır)

```dart
// lib/features/payments/data/payment_repository.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentRepository {
  final SupabaseClient _supabase;

  PaymentRepository(this._supabase);

  /// Kartla ödeme başlat (Edge Function üzerinden İyzico'ya gider)
  Future<Map<String, dynamic>> createPayment({
    required String jobId,
    required String offerId,
    required String customerId,
    required String providerId,
    required double amount,
    required String cardHolderName,
    required String cardNumber,
    required String expireMonth,
    required String expireYear,
    required String cvc,
  }) async {
    // Kart bilgilerini Edge Function'a gönder
    // Kart numarası Flutter'dan Edge Function'a şifreli gider,
    // Edge Function'da İyzico'ya iletilir — sunucuda saklanmaz
    final response = await _supabase.functions.invoke('iyzico-create-payment', body: {
      'jobId': jobId,
      'offerId': offerId,
      'customerId': customerId,
      'providerId': providerId,
      'amount': amount,
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      'expireMonth': expireMonth,
      'expireYear': expireYear,
      'cvc': cvc,
    });

    if (response.data['status'] == 'error') {
      throw Exception(response.data['message'] ?? 'Ödeme başarısız');
    }

    return response.data;
  }

  /// 3D Secure başlat (Edge Function HTML form döndürür)
  Future<String> initThreeDSPayment({
    required String jobId,
    required double amount,
    required String cardHolderName,
    required String cardNumber,
    required String expireMonth,
    required String expireYear,
    required String cvc,
    required String callbackUrl,
  }) async {
    final response = await _supabase.functions.invoke('iyzico-init-3ds', body: {
      'jobId': jobId,
      'amount': amount,
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      'expireMonth': expireMonth,
      'expireYear': expireYear,
      'cvc': cvc,
      'callbackUrl': callbackUrl,
    });

    // Edge Function, WebView'de gösterilecek 3D Secure HTML'i döndürür
    return response.data['htmlContent'];
  }

  /// Hizmet verene ödeme aktar (admin/iş tamamlanınca)
  Future<void> transferToProvider(String transactionId) async {
    await _supabase.functions.invoke('iyzico-transfer', body: {
      'transactionId': transactionId,
    });
  }

  /// Ödemeyi iade et
  Future<void> refundPayment({
    required String transactionId,
    required String reason,
  }) async {
    await _supabase.functions.invoke('iyzico-refund', body: {
      'transactionId': transactionId,
      'reason': reason,
    });
  }

  /// Alt işletme oluştur (hizmet veren kaydı sırasında)
  Future<Map<String, dynamic>> createSubMerchant({
    required String providerId,
    required String name,
    required String email,
    required String gsmNumber,
    required String iban,
    required String identityNumber,
    required String address,
  }) async {
    final response = await _supabase.functions.invoke('iyzico-create-sub-merchant', body: {
      'providerId': providerId,
      'name': name,
      'email': email,
      'gsmNumber': gsmNumber,
      'iban': iban,
      'identityNumber': identityNumber,
      'address': address,
    });
    return response.data;
  }

  // Veritabanı sorguları (doğrudan Supabase)

  Future<List<Transaction>> getTransactions(String userId, String role) async {
    final column = role == 'customer' ? 'customer_id' : 'provider_id';
    final data = await _supabase
        .from('transactions')
        .select()
        .eq(column, userId)
        .order('created_at', ascending: false);
    return data.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<Transaction?> getTransactionByJobId(String jobId) async {
    final data = await _supabase
        .from('transactions')
        .select()
        .eq('job_id', jobId)
        .maybeSingle();
    if (data == null) return null;
    return Transaction.fromJson(data);
  }
}
```

### Payment Provider (Riverpod)

```dart
// lib/features/payments/presentation/controllers/payment_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/transaction.dart';
import '../../data/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final supabase = ref.read(supabaseClientProvider);
  return PaymentRepository(supabase);
});

final createPaymentProvider = FutureProvider.family.autoDispose<
  Transaction,
  ({
    String jobId,
    String offerId,
    String customerId,
    String providerId,
    double amount,
    String cardHolderName,
    String cardNumber,
    String expireMonth,
    String expireYear,
    String cvc,
  })
>((ref, params) async {
  final repository = ref.read(paymentRepositoryProvider);
  return repository.createPayment(
    jobId: params.jobId,
    offerId: params.offerId,
    customerId: params.customerId,
    providerId: params.providerId,
    amount: params.amount,
    cardHolderName: params.cardHolderName,
    cardNumber: params.cardNumber,
    expireMonth: params.expireMonth,
    expireYear: params.expireYear,
    cvc: params.cvc,
  );
});

final jobTransactionProvider = FutureProvider.family<Transaction?, String>(
  (ref, jobId) async {
    final repository = ref.read(paymentRepositoryProvider);
    return repository.getTransactionByJobId(jobId);
  },
);

final myTransactionsProvider = FutureProvider.family<List<Transaction>, ({String userId, String role})>(
  (ref, params) async {
    final repository = ref.read(paymentRepositoryProvider);
    return repository.getTransactions(params.userId, params.role);
  },
);
```

### SubMerchant Provider

```dart
// lib/features/payments/presentation/controllers/sub_merchant_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/provider_sub_merchant.dart';
import '../../data/payment_repository.dart';

final subMerchantStatusProvider = FutureProvider.family<String?, String>(
  (ref, providerId) async {
    final data = await Supabase.instance.client
        .from('provider_sub_merchants')
        .select('sub_merchant_status, sub_merchant_key')
        .eq('provider_id', providerId)
        .maybeSingle();

    if (data == null) return null;
    return data['sub_merchant_status'];
  },
);

final createSubMerchantProvider = FutureProvider.family.autoDispose<
  ProviderSubMerchant,
  ({
    String providerId,
    String name,
    String email,
    String gsmNumber,
    String iban,
    String identityNumber,
    String address,
    String district,
    String city,
  })
>((ref, params) async {
  final repository = ref.read(paymentRepositoryProvider);
  return repository.createSubMerchant(
    providerId: params.providerId,
    name: params.name,
    email: params.email,
    gsmNumber: params.gsmNumber,
    iban: params.iban,
    identityNumber: params.identityNumber,
    address: params.address,
    district: params.district,
    city: params.city,
  );
});
```

---

## Ödeme Ekranları (Flutter)

```dart
// lib/features/payment/
// ├── payment_screen.dart            # Kart bilgileri + ödeme formu
// ├── payment_3d_secure_screen.dart  # 3D Secure WebView
// ├── payment_result_screen.dart     # Başarılı/başarısız sonuç ekranı
// ├── transactions_screen.dart       # Ödeme geçmişi
// ├── provider_earnings_screen.dart  # Hizmet veren kazançlarım
// └── sub_merchant_setup_screen.dart # Alt işletme kaydı
```

---

## Supabase Edge Functions (İyzico API Katmanı)

Tüm İyzico API istekleri bu Edge Function'larda yapılır. API anahtarları sadece burada bulunur.

### 1. Ödeme Oluşturma (3D Secure)

```typescript
// supabase/functions/iyzico-init-3ds/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createHash } from 'node:crypto';

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
);

const IYZICO_API_KEY = Deno.env.get('IYZICO_API_KEY')!;
const IYZICO_SECRET_KEY = Deno.env.get('IYZICO_SECRET_KEY')!;
const IYZICO_BASE_URL = Deno.env.get('IYZICO_BASE_URL')!; // sandbox veya canlı

function generatePKI(body: Record<string, unknown>): string {
  const sortedKeys = Object.keys(body).sort();
  const pkiString = sortedKeys.map(key => {
    const value = body[key];
    if (typeof value === 'object' && !Array.isArray(value) && value !== null) {
      const subKeys = Object.keys(value).sort();
      return `[${key}=[${subKeys.map(k => `${k}=${(value as any)[k]}`).join(', ')}]]`;
    }
    return `[${key}=${value}]`;
  }).join('');
  return btoa(createHash('sha1').update(pkiString).digest('hex'));
}

serve(async (req: Request) => {
  try {
    const { jobId, amount, cardNumber, cardHolderName, expireMonth, expireYear, cvc, callbackUrl } = await req.json();

    // İyzico 3D Secure başlatma isteği
    const conversationId = Date.now().toString();
    const body = {
      locale: 'tr',
      conversationId,
      price: amount.toString(),
      paidPrice: amount.toString(),
      currency: 'TRY',
      installment: '1',
      basketId: jobId,
      paymentChannel: 'MOBILE',
      paymentGroup: 'PRODUCT',
      callbackUrl,
      paymentCard: { cardHolderName, cardNumber, expireMonth, expireYear, cvc, registerCard: '0' },
      buyer: {
        id: 'CUSTOMER_ID',
        name: 'Musteri',
        surname: '',
        email: 'musteri@example.com',
        identityNumber: '11111111111',
        registrationAddress: 'Adres',
        city: 'Istanbul',
        country: 'Turkey',
        ip: '85.34.78.112',
      },
      shippingAddress: { contactName: 'Musteri', city: 'Istanbul', country: 'Turkey', address: 'Adres' },
      billingAddress: { contactName: 'Musteri', city: 'Istanbul', country: 'Turkey', address: 'Adres' },
      basketItems: [{
        id: jobId,
        name: 'Hizmet Bedeli',
        category1: 'Hizmet',
        itemType: 'VIRTUAL',
        price: amount.toString(),
      }],
    };

    const randomStr = Date.now().toString();
    const pki = generatePKI(body);
    const auth = btoa(`${IYZICO_API_KEY}:${IYZICO_SECRET_KEY}`);

    const iyzicoResp = await fetch(`${IYZICO_BASE_URL}/payment/iyzipos/checkoutform/initialize/auth/ecom`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Basic ${auth}`,
        'x-iyzi-rnd': randomStr,
        'x-iyzi-pki-string': pki,
      },
      body: JSON.stringify(body),
    });

    const iyzicoData = await iyzicoResp.json();

    if (iyzicoData.status === 'success') {
      // 3D Secure HTML content'ini Flutter'a döndür
      return new Response(JSON.stringify({
        status: 'success',
        htmlContent: iyzicoData.checkoutFormContent, // WebView'de gösterilecek
        token: iyzicoData.token,
      }), { headers: { 'Content-Type': 'application/json' } });
    }

    return new Response(JSON.stringify({
      status: 'error',
      message: iyzicoData.errorMessage || 'Ödeme başlatılamadı',
    }), { headers: { 'Content-Type': 'application/json' } });

  } catch (error) {
    return new Response(JSON.stringify({ status: 'error', message: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
```

### 2. 3D Secure Callback İşleme

```typescript
// supabase/functions/iyzico-3ds-callback/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
);

const IYZICO_API_KEY = Deno.env.get('IYZICO_API_KEY')!;
const IYZICO_SECRET_KEY = Deno.env.get('IYZICO_SECRET_KEY')!;
const IYZICO_BASE_URL = Deno.env.get('IYZICO_BASE_URL')!;

serve(async (req: Request) => {
  try {
    // İyzico 3D Secure'dan dönen callback (form post)
    const formData = await req.formData();
    const token = formData.get('token');

    // 3D Secure sonucunu İyzico'dan sorgula
    const body = { locale: 'tr', conversationId: Date.now().toString(), token };

    // ... (PKI ve auth hesapla, İyzico'ya istek at)

    const iyzicoResp = await fetch(`${IYZICO_BASE_URL}/payment/iyzipos/checkoutform/auth/ecom/detail`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', /* ... */ },
      body: JSON.stringify(body),
    });

    const data = await iyzicoResp.json();

    if (data.status === 'success' && data.paymentStatus === 'SUCCESS') {
      // Ödeme başarılı — transactions tablosuna kaydet
      const { error } = await supabase.from('transactions').insert({
        job_id: data.basketId,
        amount: parseFloat(data.price),
        commission_rate: 15.00,
        payment_id: data.paymentId,
        payment_transaction_id: data.paymentTransactions[0].paymentTransactionId,
        payment_status: 'paid',
        paid_at: new Date().toISOString(),
      });

      if (error) throw error;
    }

    // Kullanıcıyı uygulamaya yönlendir (deep link)
    return new Response(null, {
      status: 302,
      headers: {
        'Location': `teknikservis://payment-result?status=${data.paymentStatus}`,
      },
    });

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  }
});
```

### 3. Alt İşletme Oluşturma

```typescript
// supabase/functions/iyzico-create-sub-merchant/index.ts
serve(async (req: Request) => {
  const { providerId, name, email, gsmNumber, iban, identityNumber, address } = await req.json();

  const body = {
    locale: 'tr',
    conversationId: Date.now().toString(),
    name,
    email,
    gsmNumber,
    address,
    iban,
    identityNumber,
    legalCompanyTitle: name,
    subMerchantExternalId: providerId,
    subMerchantType: 'PERSONAL',
    taxOffice: 'Istanbul',
    taxNumber: identityNumber,
    contactName: name,
    contactSurname: '',
  };

  // İyzico'ya alt işletme oluşturma isteği
  const iyzicoResp = await fetch(`${IYZICO_BASE_URL}/payment/iyzipos/submerchant`, {
    method: 'POST',
    headers: { /* auth headers */ },
    body: JSON.stringify(body),
  });

  const data = await iyzicoResp.json();

  if (data.status === 'success') {
    // Veritabanına kaydet
    await supabase.from('provider_sub_merchants').insert({
      provider_id: providerId,
      sub_merchant_key: data.subMerchantKey,
      sub_merchant_status: 'pending',
      name, email, gsm_number: gsmNumber, iban, identity_number: identityNumber, address,
    });
  }

  return new Response(JSON.stringify(data));
});
```

### 4. Hizmet Verene Ödeme Aktarımı

```typescript
// supabase/functions/iyzico-transfer/index.ts
serve(async (req: Request) => {
  const { transactionId } = await req.json();

  // Transaction'ı getir
  const { data: tx } = await supabase.from('transactions')
    .select('payment_transaction_id, sub_merchant_key, sub_merchant_price')
    .eq('id', transactionId).single();

  // İyzico payout isteği
  const body = {
    locale: 'tr',
    conversationId: Date.now().toString(),
    subMerchantKey: tx.sub_merchant_key,
    subMerchantPrice: tx.sub_merchant_price.toString(),
    paymentTransactionId: tx.payment_transaction_id,
  };

  const iyzicoResp = await fetch(`${IYZICO_BASE_URL}/payment/iyzipos/payout`, {
    method: 'POST',
    headers: { /* auth headers */ },
    body: JSON.stringify(body),
  });

  const data = await iyzicoResp.json();

  if (data.status === 'success') {
    await supabase.from('transactions')
      .update({ payment_status: 'transferred', transferred_at: new Date().toISOString() })
      .eq('id', transactionId);
  }

  return new Response(JSON.stringify(data));
});
```

### 5. İade İşlemi

```typescript
// supabase/functions/iyzico-refund/index.ts
serve(async (req: Request) => {
  const { transactionId, reason } = await req.json();

  const { data: tx } = await supabase.from('transactions')
    .select('payment_transaction_id, amount')
    .eq('id', transactionId).single();

  const body = {
    locale: 'tr',
    conversationId: Date.now().toString(),
    paymentTransactionId: tx.payment_transaction_id,
    price: tx.amount.toString(),
  };

  const iyzicoResp = await fetch(`${IYZICO_BASE_URL}/payment/refund`, {
    method: 'POST',
    headers: { /* auth headers */ },
    body: JSON.stringify(body),
  });

  const data = await iyzicoResp.json();

  if (data.status === 'success') {
    await supabase.from('transactions')
      .update({ payment_status: 'refunded', refunded_at: new Date().toISOString() })
      .eq('id', transactionId);

    await supabase.from('refund_requests').insert({
      transaction_id: transactionId,
      reason,
      amount: tx.amount,
      status: 'processed',
      iyzico_refund_id: data.paymentTransactionId,
      processed_at: new Date().toISOString(),
    });
  }

  return new Response(JSON.stringify(data));
});
```

---

## İyzico Admin Paneli İşlemleri

İyzico'nun kendi panelinden yapılabilecekler:
- Alt işletme yönetimi (onay/red/dondur)
- Ödeme listesi ve filtreleme
- Manuel para aktarımı
- İade işlemleri
- Hesap özeti ve komisyon raporu

Admin panelimizden yapılacaklar:
- Hizmet veren alt işletme başvurularını görme
- Ödeme durumu takibi
- Manuel para aktarımını tetikleme (iş tamamlandı onayı)
- İade taleplerini yönetme
- Dispute/itiraz süreçlerinde iade veya ödeme aktarımı kararını uygulama
- Kategori/kullanıcı bazlı komisyon kurallarını yönetme
- Aylık komisyon raporu

---

## Güvenlik Notları

1. **API Key'ler:** Supabase Edge Function'da environment variable olarak saklanır, client'ta ASLA bulunmaz
2. **Kart bilgileri:** Doğrudan İyzico'ya iletilir, sunucumuzda saklanmaz
3. **3D Secure:** Tüm ödemelerde zorunlu (chargeback riskini azaltır)
4. **PCI DSS:** Kart bilgileri client'tan İyzico'ya gider, PCI kapsamı minimal
5. **Webhook doğrulama:** İyzico'dan gelen isteklerin gerçek olduğu doğrulanmalı

---

## Test Senaryoları

| # | Senaryo | Kart | Beklenen |
|---|---|---|---|
| 1 | Başarılı ödeme | 5890040000000016 | 3D Secure → Başarılı |
| 2 | Yetersiz bakiye | 5526080000000006 | Hata: Yetersiz bakiye |
| 3 | 3D Secure başarılı | 4766620000000001 | 3DS ekranı → Başarılı |
| 4 | Son kullanma geçmiş | Herhangi | Hata: Geçersiz kart |
| 5 | Alt işletme onaysız | - | Hata: SubMerchant not active |
| 6 | Kısmi iade | - | Tutar düşülür, kalan komisyonda |
| 7 | Tam iade | - | Tutar + komisyon iade |
