# Veritabanı Şeması (Supabase/PostgreSQL)

## Tablo Listesi

| # | Tablo | Açıklama |
|---|---|---|
| 1 | profiles | Kullanıcı profilleri |
| 2 | categories | Hizmet kategorileri |
| 3 | provider_profiles | Hizmet veren detayları |
| 4 | portfolio_items | Hizmet veren portfolyo |
| 5 | jobs | İş talepleri |
| 6 | offers | Teklifler |
| 7 | appointments | Randevular |
| 8 | conversations | Mesajlaşma odaları |
| 9 | messages | Mesajlar |
| 10 | reviews | Değerlendirmeler |
| 11 | notification_tokens | FCM token'ları |
| 12 | notifications | Bildirimler |
| 13 | provider_sub_merchants | İyzico alt işletme kayıtları |
| 14 | transactions | Ödeme işlemleri |
| 15 | payout_requests | Hizmet veren ödeme talepleri |
| 16 | refund_requests | İade talepleri |
| 17 | media_files | Cloudflare R2 medya metadata kayıtları |
| 18 | legal_consents | KVKK ve sözleşme onay kayıtları |
| 19 | corporate_profiles | Kurumsal kullanıcı firma profilleri |
| 20 | provider_payment_details | Opsiyonel hassas ödeme bilgileri |
| 21 | provider_documents | Hizmet veren evrak/onboarding kayıtları |
| 22 | live_locations | Acil servis/canlı konum paylaşımı |
| 23 | disputes | İtiraz/anlaşmazlık yönetimi |
| 24 | commission_rules | Kategori/kullanıcı bazlı komisyon kuralları |
| 25 | cities | Hizmet verilen şehir referansları |
| 26 | districts | Şehre bağlı ilçe referansları |
| 27 | service_regions | Aktif servis bölgesi tanımları |
| 28 | provider_document_types | Hizmet veren belge türü referansları |

---

## Tam SQL Şeması

```sql
-- ============================================================
-- 1. PROFILES (Kullanıcı Profilleri)
-- auth.users tablosu ile 1:1 ilişkili
-- ============================================================
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  phone TEXT UNIQUE NOT NULL,
  email TEXT,
  full_name TEXT NOT NULL,
  avatar_url TEXT,
  role TEXT NOT NULL CHECK (role IN ('customer', 'provider', 'admin')) DEFAULT 'customer',
  customer_type TEXT CHECK (customer_type IN ('individual', 'corporate')),
  address TEXT,
  preferred_category_ids UUID[] DEFAULT '{}',
  district TEXT,
  city TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  preferred_language TEXT NOT NULL DEFAULT 'tr' CHECK (preferred_language IN ('tr', 'en')),
  is_profile_completed BOOLEAN DEFAULT false,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_profiles_role ON public.profiles(role);
CREATE UNIQUE INDEX idx_profiles_email_unique
  ON public.profiles(LOWER(email))
  WHERE email IS NOT NULL;

-- ============================================================
-- 2. CATEGORIES (Hizmet Kategorileri)
-- İç içe kategori desteği (parent_id)
-- ============================================================
CREATE TABLE public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  icon TEXT,
  image_url TEXT,
  audience_scope TEXT NOT NULL CHECK (audience_scope IN ('individual', 'corporate', 'both')) DEFAULT 'both',
  parent_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 3. PROVIDER_PROFILES (Hizmet Veren Detayları)
-- profiles tablosu ile 1:1 ilişkili
-- ============================================================
CREATE TABLE public.provider_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_id UUID NOT NULL REFERENCES public.categories(id),
  title TEXT NOT NULL,
  description TEXT,
  experience_years INT DEFAULT 0,
  emergency_service BOOLEAN DEFAULT false,
  emergency_radius_km NUMERIC(5,2) DEFAULT 5.00,
  is_verified BOOLEAN DEFAULT false,
  verification_status TEXT NOT NULL CHECK (verification_status IN ('pending', 'approved', 'needs_revision', 'rejected')) DEFAULT 'pending',
  verification_note TEXT,
  verified_at TIMESTAMPTZ,
  verified_by UUID REFERENCES public.profiles(id),
  avg_rating NUMERIC(3,2) DEFAULT 0,
  total_jobs INT DEFAULT 0,
  total_reviews INT DEFAULT 0,
  is_available BOOLEAN DEFAULT true,
  working_districts TEXT[], -- Çalıştığı ilçeler dizisi
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_provider_profiles_category_id ON public.provider_profiles(category_id);

-- ============================================================
-- 4. PORTFOLIO_ITEMS (Hizmet Veren Portfolyo)
-- ============================================================
CREATE TABLE public.portfolio_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  title TEXT,
  description TEXT,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 5. JOBS (İş Talepleri)
-- ============================================================
CREATE TABLE public.jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  category_id UUID NOT NULL REFERENCES public.categories(id),
  title TEXT NOT NULL,
  description TEXT,
  image_urls TEXT[] DEFAULT '{}',
  district TEXT,
  city TEXT,
  address TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  status TEXT NOT NULL CHECK (status IN (
    'pending',     -- Hizmet veren bekleniyor
    'offered',     -- Teklif(ler) geldi
    'accepted',    -- Teklif onaylandı, randevu oluştu
    'in_progress', -- İş devam ediyor
    'completed',   -- Tamamlandı
    'cancelled'    -- İptal edildi
  )) DEFAULT 'pending',
  preferred_date DATE,
  budget_min NUMERIC(10,2),
  budget_max NUMERIC(10,2),
  is_urgent BOOLEAN DEFAULT false,
  emergency_radius_km NUMERIC(5,2) DEFAULT 5.00,
  live_location_enabled BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Full-text search index for jobs
CREATE INDEX idx_jobs_title_search ON public.jobs USING gin(to_tsvector('turkish', title || ' ' || COALESCE(description, '')));
CREATE INDEX idx_jobs_status ON public.jobs(status);
CREATE INDEX idx_jobs_category_id ON public.jobs(category_id);
CREATE INDEX idx_jobs_customer_id ON public.jobs(customer_id);
CREATE INDEX idx_jobs_urgent_status ON public.jobs(is_urgent, status);

-- ============================================================
-- 6. OFFERS (Teklifler)
-- ============================================================
CREATE TABLE public.offers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  price NUMERIC(10,2) NOT NULL,
  description TEXT,
  estimated_duration TEXT, -- "2 saat", "1 gün" gibi
  status TEXT NOT NULL CHECK (status IN (
    'pending',
    'accepted',
    'rejected',
    'cancelled'
  )) DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_offers_job_id ON public.offers(job_id);
CREATE INDEX idx_offers_provider_id ON public.offers(provider_id);

-- ============================================================
-- 7. APPOINTMENTS (Randevular)
-- ============================================================
CREATE TABLE public.appointments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  offer_id UUID NOT NULL REFERENCES public.offers(id),
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  scheduled_at TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL CHECK (status IN (
    'scheduled',
    'in_progress',
    'completed',
    'cancelled'
  )) DEFAULT 'scheduled',
  address TEXT,
  note TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_appointments_customer_id ON public.appointments(customer_id);
CREATE INDEX idx_appointments_provider_id ON public.appointments(provider_id);
CREATE INDEX idx_appointments_scheduled_at ON public.appointments(scheduled_at);

-- ============================================================
-- 8. CONVERSATIONS (Mesajlaşma Odaları)
-- ============================================================
CREATE TABLE public.conversations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID REFERENCES public.jobs(id) ON DELETE SET NULL,
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  last_message_text TEXT,
  last_message_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_conversations_customer_id ON public.conversations(customer_id);
CREATE INDEX idx_conversations_provider_id ON public.conversations(provider_id);

-- ============================================================
-- 9. MESSAGES (Mesajlar)
-- ============================================================
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.profiles(id),
  text TEXT,
  image_url TEXT,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_messages_conversation_id ON public.messages(conversation_id, created_at);

-- ============================================================
-- 10. REVIEWS (Değerlendirmeler)
-- ============================================================
CREATE TABLE public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  reviewer_id UUID NOT NULL REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_reviews_provider_id ON public.reviews(provider_id);

-- ============================================================
-- 11. NOTIFICATION_TOKENS (FCM Token'ları)
-- ============================================================
CREATE TABLE public.notification_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  fcm_token TEXT NOT NULL,
  platform TEXT NOT NULL CHECK (platform IN ('ios', 'android')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(profile_id, fcm_token)
);

-- ============================================================
-- 12. NOTIFICATIONS (Bildirimler)
-- ============================================================
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  data JSONB DEFAULT '{}',
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_profile_id ON public.notifications(profile_id, created_at DESC);

-- ============================================================
-- 13. PROVIDER_SUB_MERCHANTS (İyzico Alt İşletme Kayıtları)
-- ============================================================
CREATE TABLE public.provider_sub_merchants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id) UNIQUE,
  sub_merchant_key TEXT UNIQUE NOT NULL,
  sub_merchant_status TEXT CHECK (sub_merchant_status IN ('pending', 'active', 'suspended', 'rejected')) DEFAULT 'pending',
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  gsm_number TEXT NOT NULL,
  iban TEXT NOT NULL,
  tax_office TEXT,
  tax_number TEXT,
  identity_number TEXT,
  legal_company_title TEXT,
  address TEXT,
  district TEXT,
  city TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 14. TRANSACTIONS (Ödeme İşlemleri - İyzico)
-- ============================================================
CREATE TABLE public.transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  offer_id UUID NOT NULL REFERENCES public.offers(id),
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  amount NUMERIC(10,2) NOT NULL,
  commission_rate NUMERIC(4,2) DEFAULT 15.00,
  commission_amount NUMERIC(10,2) GENERATED ALWAYS AS (amount * commission_rate / 100) STORED,
  provider_amount NUMERIC(10,2) GENERATED ALWAYS AS (amount * (100 - commission_rate) / 100) STORED,
  payment_id TEXT UNIQUE,
  payment_transaction_id TEXT UNIQUE,
  sub_merchant_key TEXT,
  sub_merchant_price NUMERIC(10,2),
  sub_merchant_payout_rate NUMERIC(4,2) DEFAULT 85.00,
  sub_merchant_payout_amount NUMERIC(10,2),
  payment_status TEXT NOT NULL CHECK (payment_status IN ('pending', 'paid', 'transferred', 'refunded', 'partially_refunded', 'failed')) DEFAULT 'pending',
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
-- 15. PAYOUT_REQUESTS (Hizmet Veren Ödeme Talepleri)
-- ============================================================
CREATE TABLE public.payout_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id),
  transaction_id UUID NOT NULL REFERENCES public.transactions(id),
  amount NUMERIC(10,2) NOT NULL,
  iban TEXT NOT NULL,
  status TEXT CHECK (status IN ('pending', 'processing', 'completed', 'failed')) DEFAULT 'pending',
  iyzico_payout_id TEXT,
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
  iyzico_refund_id TEXT,
  processed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 17. MEDIA_FILES (Cloudflare R2 Medya Metadata)
-- ============================================================
CREATE TABLE public.media_files (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL CHECK (entity_type IN ('avatar', 'job', 'portfolio', 'chat', 'review')),
  entity_id UUID NOT NULL,
  object_key TEXT UNIQUE NOT NULL,
  url TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  size_bytes BIGINT NOT NULL CHECK (size_bytes > 0),
  width INT,
  height INT,
  duration_seconds INT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_media_files_owner_id ON public.media_files(owner_id);
CREATE INDEX idx_media_files_entity ON public.media_files(entity_type, entity_id);
CREATE INDEX idx_media_files_created_at ON public.media_files(created_at DESC);

-- ============================================================
-- 18. LEGAL_CONSENTS (KVKK ve Sözleşme Onayları)
-- ============================================================
CREATE TABLE public.legal_consents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  consent_type TEXT NOT NULL CHECK (consent_type IN ('kvkk', 'user_agreement', 'marketing')),
  accepted BOOLEAN NOT NULL DEFAULT false,
  document_version TEXT NOT NULL DEFAULT '1.0',
  accepted_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, consent_type)
);

-- ============================================================
-- 19. CORPORATE_PROFILES (Kurumsal Kullanıcı Profili)
-- ============================================================
CREATE TABLE public.corporate_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  company_name TEXT NOT NULL,
  tax_office TEXT,
  tax_number TEXT,
  sector TEXT,
  authorized_person_name TEXT,
  authorized_person_title TEXT,
  address TEXT,
  district TEXT,
  city TEXT,
  is_verified BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 20. PROVIDER_PAYMENT_DETAILS (Opsiyonel Ödeme Bilgileri)
-- Hassas alanlar public profil tablolarında tutulmaz.
-- ============================================================
CREATE TABLE public.provider_payment_details (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  provider_profile_id UUID UNIQUE REFERENCES public.provider_profiles(id) ON DELETE CASCADE,
  account_holder_name TEXT,
  iban TEXT,
  identity_number TEXT,
  tax_number TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 21A. PROVIDER_DOCUMENT_TYPES (Hizmet Veren Belge Türleri)
-- Admin tarafından yönetilir, client tarafından okunur.
-- ============================================================
CREATE TABLE public.provider_document_types (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  icon TEXT,
  is_required BOOLEAN DEFAULT true,
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 21B. PROVIDER_DOCUMENTS (Hizmet Veren Evrakları)
-- ============================================================
CREATE TABLE public.provider_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id UUID NOT NULL REFERENCES public.provider_profiles(id) ON DELETE CASCADE,
  document_type_id UUID REFERENCES public.provider_document_types(id) ON DELETE SET NULL,
  document_type TEXT,
  file_url TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
  admin_note TEXT,
  reviewed_by UUID REFERENCES public.profiles(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CHECK (document_type_id IS NOT NULL OR document_type IS NOT NULL)
);

-- ============================================================
-- 21C. SERVICE GEOGRAPHY (Şehir / İlçe / Servis Bölgeleri)
-- Admin tarafından yönetilir, client tarafından okunur.
-- ============================================================
CREATE TABLE public.cities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  plate_code TEXT,
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE public.districts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  city_id UUID NOT NULL REFERENCES public.cities(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  slug TEXT NOT NULL,
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(city_id, slug)
);

CREATE TABLE public.service_regions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  city_id UUID NOT NULL REFERENCES public.cities(id) ON DELETE CASCADE,
  district_id UUID REFERENCES public.districts(id) ON DELETE CASCADE,
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(city_id, district_id)
);

-- ============================================================
-- 22. LIVE_LOCATIONS (Acil Servis / Canlı Konum)
-- ============================================================
CREATE TABLE public.live_locations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  heading DOUBLE PRECISION,
  speed DOUBLE PRECISION,
  accuracy DOUBLE PRECISION,
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_live_locations_job_id ON public.live_locations(job_id, created_at DESC);
CREATE INDEX idx_live_locations_expires_at ON public.live_locations(expires_at);

-- ============================================================
-- 22. DISPUTES (İtiraz / Anlaşmazlık Yönetimi)
-- ============================================================
CREATE TABLE public.disputes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id),
  transaction_id UUID REFERENCES public.transactions(id),
  opened_by UUID NOT NULL REFERENCES public.profiles(id),
  reason TEXT NOT NULL,
  description TEXT,
  status TEXT NOT NULL CHECK (status IN ('open', 'under_review', 'resolved', 'rejected', 'cancelled')) DEFAULT 'open',
  resolution TEXT,
  admin_note TEXT,
  resolved_by UUID REFERENCES public.profiles(id),
  resolved_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 23. COMMISSION_RULES (Dinamik Komisyon Kuralları)
-- ============================================================
CREATE TABLE public.commission_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID REFERENCES public.categories(id) ON DELETE CASCADE,
  profile_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  rate NUMERIC(4,2) NOT NULL CHECK (rate >= 0 AND rate <= 100),
  min_commission NUMERIC(10,2),
  is_active BOOLEAN DEFAULT true,
  starts_at TIMESTAMPTZ DEFAULT NOW(),
  ends_at TIMESTAMPTZ,
  created_by UUID REFERENCES public.profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  CHECK (category_id IS NOT NULL OR profile_id IS NOT NULL)
);
```

---

## Trigger: `updated_at` Otomatik Güncelleme

```sql
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Güncellenmesi gereken tablolar
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_provider_profiles_updated_at BEFORE UPDATE ON public.provider_profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_jobs_updated_at BEFORE UPDATE ON public.jobs
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_offers_updated_at BEFORE UPDATE ON public.offers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_appointments_updated_at BEFORE UPDATE ON public.appointments
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON public.transactions
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_provider_sub_merchants_updated_at BEFORE UPDATE ON public.provider_sub_merchants
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_corporate_profiles_updated_at BEFORE UPDATE ON public.corporate_profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_disputes_updated_at BEFORE UPDATE ON public.disputes
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
```

## Trigger: Randevu Oluşunca İş Durumu Güncelleme

```sql
CREATE OR REPLACE FUNCTION public.handle_appointment_created()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.jobs SET status = 'accepted' WHERE id = NEW.job_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_appointment_created AFTER INSERT ON public.appointments
  FOR EACH ROW EXECUTE FUNCTION public.handle_appointment_created();
```

## Trigger: İş Tamamlanınca Hizmet Veren İstatistik Güncelleme

```sql
CREATE OR REPLACE FUNCTION public.handle_job_completed()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    UPDATE public.provider_profiles
    SET total_jobs = total_jobs + 1
    WHERE id IN (
      SELECT provider_id FROM public.offers
      WHERE job_id = NEW.id AND status = 'accepted'
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_job_completed AFTER UPDATE ON public.jobs
  FOR EACH ROW EXECUTE FUNCTION public.handle_job_completed();
```

## Trigger: Yeni Değerlendirme → Ortalama Puan Güncelleme

```sql
CREATE OR REPLACE FUNCTION public.update_provider_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.provider_profiles
  SET
    avg_rating = (
      SELECT ROUND(AVG(rating)::numeric, 2)
      FROM public.reviews
      WHERE provider_id = NEW.provider_id
    ),
    total_reviews = (
      SELECT COUNT(*) FROM public.reviews
      WHERE provider_id = NEW.provider_id
    )
  WHERE id = NEW.provider_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_review_created AFTER INSERT ON public.reviews
  FOR EACH ROW EXECUTE FUNCTION public.update_provider_rating();
```

## Seed Data: Kategoriler

```sql
INSERT INTO public.categories (name, slug, icon, sort_order) VALUES
  ('Elektrik', 'elektrik', 'bolt', 1),
  ('Su Tesisatı', 'su-tesisati', 'water_drop', 2),
  ('Klima', 'klima', 'ac_unit', 3),
  ('Kombi & Isıtma', 'kombi-isitma', 'fireplace', 4),
  ('Boyacı', 'boyaci', 'format_paint', 5),
  ('Mobilya & Montaj', 'mobilya-montaj', 'carpenter', 6),
  ('Çilingir', 'cilingir', 'key', 7),
  ('Camcı', 'camci', 'window', 8),
  ('Tadilat', 'tadilat', 'construction', 9),
  ('Bahçe', 'bahce', 'yard', 10),
  ('Temizlik', 'temizlik', 'cleaning_services', 11),
  ('Nakliye', 'nakliye', 'local_shipping', 12),
  ('Elektronik Tamiri', 'elektronik-tamiri', 'devices', 13),
  ('Beyaz Eşya', 'beyaz-esya', 'kitchen', 14),
  ('Bilgisayar & IT', 'bilgisayar-it', 'computer', 15);
```

## Medya Storage (Cloudflare R2)

```sql
-- Dosyalar Supabase Storage'da değil Cloudflare R2'de tutulur.
-- Supabase PostgreSQL tarafında sadece public/signed URL veya object key saklanır.
-- R2 bucket/prefix planı:
-- 1. avatars/       - Profil fotoğrafları
-- 2. job-images/    - Talep fotoğrafları
-- 3. portfolio/     - Portfolyo görselleri
-- 4. chat-images/   - Sohbet görselleri
-- 5. review-images/ - Değerlendirme görselleri
```

## Sıralama/İndeks Stratejisi

| İndeks | Amaç |
|---|---|
| `idx_jobs_title_search` | Full-text arama (Türkçe) |
| `idx_jobs_status` | Duruma göre filtreleme |
| `idx_jobs_category_id` | Kategori bazlı listeleme |
| `idx_offers_job_id` | Talebe gelen teklifleri listeleme |
| `idx_appointments_scheduled_at` | Tarihe göre randevu sıralama |
| `idx_messages_conversation_id` | Sohbet mesajlarını zaman sıralı getirme |
| `idx_notifications_profile_id` | Kullanıcı bildirimlerini listeleme |
