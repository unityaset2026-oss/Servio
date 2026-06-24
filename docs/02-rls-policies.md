# Row Level Security (RLS) Politikaları

## Genel Prensip

Tüm tablolarda RLS aktif. Her kullanıcı sadece kendi verilerini veya rolüne uygun verileri görebilir.

---

## 1. profiles

```sql
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Herkes kendi profilini okuyabilir
CREATE POLICY "Users can read own profile" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

-- Herkes kendi profilini güncelleyebilir
CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Kayıt sırasında profil oluşturma. Client admin profili oluşturamaz.
CREATE POLICY "Users can insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (
    auth.uid() = id
    AND role IN ('customer', 'provider')
  );

-- Hizmet veren profillerini herkes görebilir (arama için gerekli)
CREATE POLICY "Anyone can view provider profiles" ON public.profiles
  FOR SELECT USING (role = 'provider');

-- Admin tüm profilleri görebilir
CREATE POLICY "Admin can view all profiles" ON public.profiles
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 2. categories

```sql
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- Herkes kategorileri okuyabilir
CREATE POLICY "Anyone can read categories" ON public.categories
  FOR SELECT USING (true);

-- Sadece admin yönetebilir
CREATE POLICY "Admin can insert categories" ON public.categories
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Admin can update categories" ON public.categories
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );

CREATE POLICY "Admin can delete categories" ON public.categories
  FOR DELETE USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 2A. setup reference data

```sql
ALTER TABLE public.cities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.districts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_regions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provider_document_types ENABLE ROW LEVEL SECURITY;

-- Client uygulaması aktif şehir/ilçe/servis bölgesi ve belge türü listelerini okuyabilir.
CREATE POLICY "Anyone can read cities" ON public.cities
  FOR SELECT USING (true);

CREATE POLICY "Anyone can read districts" ON public.districts
  FOR SELECT USING (true);

CREATE POLICY "Anyone can read service regions" ON public.service_regions
  FOR SELECT USING (true);

CREATE POLICY "Anyone can read provider document types" ON public.provider_document_types
  FOR SELECT USING (true);

-- Referans veri değişiklikleri sadece admin tarafından yapılır.
-- Admin insert/update/delete politikaları migration içinde public.is_admin() ile tanımlanır.
```

## 3. provider_profiles

```sql
ALTER TABLE public.provider_profiles ENABLE ROW LEVEL SECURITY;

-- Herkes sadece onaylı hizmet veren profillerini okuyabilir.
-- Hizmet veren kendi pending/revizyon/red profilini, admin tüm profilleri okuyabilir.
CREATE POLICY "Anyone can read provider profiles" ON public.provider_profiles
  FOR SELECT USING (
    verification_status = 'approved'
    OR profile_id = auth.uid()
    OR is_admin()
  );

-- Hizmet veren kendi profilini oluşturabilir
CREATE POLICY "Provider can insert own profile" ON public.provider_profiles
  FOR INSERT WITH CHECK (profile_id = auth.uid());

-- Hizmet veren kendi profilini güncelleyebilir
CREATE POLICY "Provider can update own profile" ON public.provider_profiles
  FOR UPDATE USING (profile_id = auth.uid());

-- Admin yönetebilir
CREATE POLICY "Admin full access" ON public.provider_profiles
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 4. portfolio_items

```sql
ALTER TABLE public.portfolio_items ENABLE ROW LEVEL SECURITY;

-- Herkes portfolyoları görebilir
CREATE POLICY "Anyone can read portfolio" ON public.portfolio_items
  FOR SELECT USING (true);

-- Hizmet veren kendi portfolyosunu yönetebilir
CREATE POLICY "Provider can insert own portfolio" ON public.portfolio_items
  FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM public.provider_profiles WHERE id = provider_id AND profile_id = auth.uid())
  );

CREATE POLICY "Provider can update own portfolio" ON public.portfolio_items
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM public.provider_profiles WHERE id = provider_id AND profile_id = auth.uid())
  );

CREATE POLICY "Provider can delete own portfolio" ON public.portfolio_items
  FOR DELETE USING (
    EXISTS (SELECT 1 FROM public.provider_profiles WHERE id = provider_id AND profile_id = auth.uid())
  );
```

## 5. jobs

```sql
ALTER TABLE public.jobs ENABLE ROW LEVEL SECURITY;

-- Müşteri kendi taleplerini görebilir
CREATE POLICY "Customer can read own jobs" ON public.jobs
  FOR SELECT USING (customer_id = auth.uid());

-- Sadece onaylı hizmet verenler kendi kategorisindeki açık talepleri görebilir
CREATE POLICY "Providers can read relevant jobs" ON public.jobs
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.provider_profiles pp
      WHERE pp.profile_id = auth.uid()
      AND pp.category_id = jobs.category_id
      AND pp.verification_status = 'approved'
    )
    AND status IN ('pending', 'offered')
  );

-- Müşteri talep oluşturabilir
CREATE POLICY "Customer can insert jobs" ON public.jobs
  FOR INSERT WITH CHECK (
    customer_id = auth.uid()
    AND EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'customer')
  );

-- Müşteri kendi talebini güncelleyebilir (sadece pending durumunda)
CREATE POLICY "Customer can update own pending jobs" ON public.jobs
  FOR UPDATE USING (customer_id = auth.uid() AND status = 'pending');

-- Admin tüm talepleri görebilir
CREATE POLICY "Admin can view all jobs" ON public.jobs
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 6. offers

```sql
ALTER TABLE public.offers ENABLE ROW LEVEL SECURITY;

-- Müşteri kendi talebine gelen teklifleri görebilir
CREATE POLICY "Customer can read offers for own jobs" ON public.offers
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.jobs WHERE id = job_id AND customer_id = auth.uid())
  );

-- Hizmet veren kendi tekliflerini görebilir
CREATE POLICY "Provider can read own offers" ON public.offers
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.provider_profiles WHERE id = provider_id AND profile_id = auth.uid())
  );

-- Sadece onaylı hizmet veren teklif verebilir
CREATE POLICY "Provider can insert offers" ON public.offers
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.provider_profiles pp
      JOIN public.jobs j ON j.id = offers.job_id
      WHERE pp.id = offers.provider_id
      AND pp.profile_id = auth.uid()
      AND pp.verification_status = 'approved'
      AND pp.category_id = j.category_id
      AND j.status IN ('pending', 'offered')
    )
  );

-- Teklif oluşturma client tarafında offers insert + jobs update olarak iki ayrı
-- işlemle yapılmaz. Provider'ın jobs update yetkisi yoktur ve işlem atomik
-- olmalıdır. create_offer RPC provider/job/category/status kontrollerini yapar,
-- teklifi insert eder ve gerekirse job status değerini pending -> offered yapar.
-- Teklif kabulü de çoklu update içerdiği için accept_offer RPC ile yapılır.

-- Müşteri kendi talebine gelen teklifin durumunu güncelleyebilir (accept/reject)
CREATE POLICY "Customer can update offer status on own jobs" ON public.offers
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM public.jobs WHERE id = job_id AND customer_id = auth.uid())
  );

-- Admin
CREATE POLICY "Admin can view all offers" ON public.offers
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 7. appointments

```sql
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

-- Müşteri kendi randevularını görebilir
CREATE POLICY "Customer can read own appointments" ON public.appointments
  FOR SELECT USING (customer_id = auth.uid());

-- Hizmet veren kendi randevularını görebilir
CREATE POLICY "Provider can read own appointments" ON public.appointments
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.provider_profiles WHERE id = provider_id AND profile_id = auth.uid())
  );

-- Her iki taraf randevu durumunu güncelleyebilir
CREATE POLICY "Both parties can update appointment status" ON public.appointments
  FOR UPDATE USING (customer_id = auth.uid() OR provider_id IN (
    SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
  ));
```

## 8. conversations

```sql
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;

-- Katılımcılar kendi konuşmalarını görebilir
CREATE POLICY "Participants can read own conversations" ON public.conversations
  FOR SELECT USING (customer_id = auth.uid() OR provider_id IN (
    SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
  ));

-- Teklif onaylandıktan sonra konuşma başlatılabilir
CREATE POLICY "Participants can create conversations" ON public.conversations
  FOR INSERT WITH CHECK (customer_id = auth.uid() OR provider_id IN (
    SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
  ));
```

## 9. messages

```sql
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Konuşma katılımcıları mesajları görebilir
CREATE POLICY "Participants can read messages" ON public.messages
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.conversations c
      WHERE c.id = conversation_id
      AND (c.customer_id = auth.uid() OR c.provider_id IN (
        SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
      ))
    )
  );

-- Konuşma katılımcıları mesaj gönderebilir
CREATE POLICY "Participants can insert messages" ON public.messages
  FOR INSERT WITH CHECK (
    sender_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.conversations c
      WHERE c.id = conversation_id
      AND (c.customer_id = auth.uid() OR c.provider_id IN (
        SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
      ))
    )
  );

-- Mesaj sahibi mesajını güncelleyebilir (sadece is_read)
CREATE POLICY "Sender can update own message read status" ON public.messages
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM public.conversations c
      WHERE c.id = conversation_id
      AND (c.customer_id = auth.uid() OR c.provider_id IN (
        SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()
      ))
    )
  );
```

## 10. reviews

```sql
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- Herkes değerlendirmeleri okuyabilir
CREATE POLICY "Anyone can read reviews" ON public.reviews
  FOR SELECT USING (true);

-- Sadece işi yaptıran müşteri değerlendirme yazabilir
CREATE POLICY "Customer can insert review for own completed job" ON public.reviews
  FOR INSERT WITH CHECK (
    reviewer_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.jobs
      WHERE id = job_id
      AND customer_id = auth.uid()
      AND status = 'completed'
    )
  );

-- Admin uygunsuz yorumları silebilir
CREATE POLICY "Admin can delete reviews" ON public.reviews
  FOR DELETE USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin')
  );
```

## 11. notification_tokens

```sql
ALTER TABLE public.notification_tokens ENABLE ROW LEVEL SECURITY;

-- Kullanıcı kendi token'larını yönetebilir
CREATE POLICY "Users can manage own tokens" ON public.notification_tokens
  FOR ALL USING (profile_id = auth.uid());

-- Admin tüm notification token kayıtlarını yönetebilir
CREATE POLICY "Admin can manage all notification tokens" ON public.notification_tokens
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

## 12. notifications

```sql
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Kullanıcı kendi bildirimlerini görebilir
CREATE POLICY "Users can read own notifications" ON public.notifications
  FOR SELECT USING (profile_id = auth.uid());

-- Kullanıcı bildirimlerini okundu işaretleyebilir
CREATE POLICY "Users can update own notifications" ON public.notifications
  FOR UPDATE USING (profile_id = auth.uid());

```

> Bildirim insert işlemleri client'a açık değildir. Edge Function service role ile RLS'i bypass ederek sistem bildirimi oluşturur.

## 13. payments, payout, refund, media

```sql
ALTER TABLE public.provider_sub_merchants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provider_payment_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payout_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.refund_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_files ENABLE ROW LEVEL SECURITY;

-- Provider kendi alt işletme kaydını, admin tüm kayıtları okuyabilir/yönetebilir.
CREATE POLICY "Provider can insert own sub merchant" ON public.provider_sub_merchants
  FOR INSERT WITH CHECK (
    sub_merchant_status = 'pending'
    AND EXISTS (
      SELECT 1 FROM public.provider_profiles
      WHERE id = provider_id
      AND profile_id = auth.uid()
    )
  );

-- Provider payment details sadece ilgili hizmet veren ve admin tarafından okunur/yönetilir.
-- Transaction kayıtlarını müşteri, hizmet veren ve admin okuyabilir.
-- Payout/refund kayıtları ilgili taraflar ve admin tarafından okunabilir.
-- Ödeme, transfer, refund ve bildirim insert/update işlemleri Edge Function service role ile yapılır.
-- R2 medya metadata kayıtlarında kullanıcı kendi dosyalarını yönetir, admin tümünü görebilir/silebilir.
```

## 14. PRD Kaynaklı Ek Tablolar

```sql
ALTER TABLE public.legal_consents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.corporate_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provider_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.commission_rules ENABLE ROW LEVEL SECURITY;

-- Legal consent kayıtları kullanıcı tarafından sadece kendi hesabı için insert/read yapılabilir.
-- Kullanıcı kendi kvkk/user_agreement/marketing consent kayıtlarını okuyabilir,
-- insert/update edebilir. Admin tüm consent kayıtlarını audit amaçlı yönetebilir.
CREATE POLICY "Users can read own legal consents" ON public.legal_consents
    FOR SELECT USING (user_id = auth.uid() OR is_admin());

CREATE POLICY "Users can insert own legal consents" ON public.legal_consents
    FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update own legal consents" ON public.legal_consents
    FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Kurumsal profil sadece ilgili profile sahibi ve admin tarafından okunur/yönetilir.

-- Provider documents sadece ilgili hizmet veren ve admin tarafından okunur.
-- Evrak onay/red işlemleri sadece admin tarafından yapılır.

-- Live locations sadece ilgili işin müşterisi, atanan hizmet vereni ve admin tarafından okunur.
-- Konum insert/update sadece işin tarafları tarafından, kısa expires_at ile yapılır.
-- Süresi dolmuş konum kayıtları client sorgularında gösterilmez.

-- Dispute kayıtları işin müşterisi, atanan hizmet vereni ve admin tarafından okunur.
-- Dispute açma işlemi iş taraflarına açıktır; çözüm/status güncellemesi admin yetkisindedir.

-- Commission rules sadece admin tarafından yönetilir.
-- Client tarafı geçerli komisyon oranını read-only RPC/repository metodu üzerinden kullanır.
```

---

## RLS Test Senaryoları

| # | Test | Beklenen Sonuç |
|---|---|---|
| 1 | Müşteri başkasının talebini güncellemeye çalışır | ❌ Reddedilir |
| 2 | Hizmet veren başkasının teklifini görmeye çalışır | ❌ Göremez |
| 3 | Müşteri kendi kategorisi dışındaki talepleri listeler | ❌ Listelenmez |
| 4 | Katılımcı olmayan bir konuşmanın mesajlarını okumaya çalışır | ❌ Göremez |
| 5 | Tamamlanmamış işe değerlendirme yazmaya çalışır | ❌ Reddedilir |
| 6 | Müşteri sadece kendi talebine gelen teklifleri görebilir | ✅ Sadece kendi teklifleri |
| 7 | Yakında olmayan hizmet veren acil çağrı listesini okumaya çalışır | ❌ Listelenmez |
| 8 | İş tarafı olmayan kullanıcı canlı konumları okumaya çalışır | ❌ Göremez |
| 9 | Hizmet veren kendi evrakını onaylamaya çalışır | ❌ Reddedilir |
| 10 | Admin komisyon kuralı oluşturur/günceller | ✅ İzin verilir |
