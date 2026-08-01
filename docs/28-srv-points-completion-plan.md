# SRV Points Completion Plan

Kaynak dokumanlar:

- `docs/Servio Puan Sistemi SRV.docx`
- `docs/19-srv-points-integration-plan.md`
- `docs/24-provider-campaign-module-plan.md`

Bu planin amaci, mevcut SRV altyapisinda kalan eksikleri kapatip plan uygulandiginda SRV puan sistemini uc uca tamamen entegre hale getirmektir.

## Hedef

Plan tamamlandiginda:

- Musteri hizmeti dogruladiginda +10 SRV kazanir.
- Hizmet veren memnuniyete gore +5 / 0 / -5 SRV alir.
- Musteri teklif uzerinden 40 SRV ile %10 indirim talep eder.
- Hizmet veren gelen SRV indirim talebini kabul veya reddeder.
- Kabul edilen indirim hizmet tamamlanip dogrulaninca hizmet verene aktarilir.
- Iptal, ret veya uygun olmayan durumda bekleyen SRV musteriye iade edilir.
- Musteri ve hizmet veren kendi dogru SRV cuzdanini ve gecmisini gorur.
- Hizmet veren 20 SRV / gun kuralıyla profilini one cikarir.
- Hizmet veren kampanya olusturur, duzenler, duraklatir ve SRV ile one cikarir.
- Musteri aktif kampanyalari gorur ve kampanya baglamiyla talep olusturabilir.
- Sadakat indirimi sadece gorunen bir bilgi degil, teklif/talep akisinda uygulanabilir bir hak olur.
- Admin SRV hareketlerini, supheli islemleri, cuzdanlari, kampanyalari ve one cikarmalari yonetebilir.
- SRV'nin nakde cevrilemeyecegi tum ilgili kullanici yuzeylerinde acikca gorunur.

## Mevcut Durum Ozeti

Hazir olanlar:

- Supabase tarafinda SRV wallet, transaction, discount request, loyalty, campaign ve promotion tablolari var.
- Ana RPC'ler var: `confirm_service_completion`, `request_srv_discount`, `respond_srv_discount_request`, `purchase_provider_promotion`, `create_campaign`, `boost_campaign_with_srv`.
- Hizmet tamamlaninca SRV kazanma ekrani appointment detayindan aciliyor.
- Kampanya listeleme, detay, provider kampanya yonetimi ve profil one cikarma ekranlari var.
- Admin web tarafinda SRV hareketleri, cuzdanlar, kampanyalar, promotion kayitlari ve supheli islem sayfalari var.
- SRV islemleri icin temel unit/widget testleri baslamis durumda.

Kritik eksikler:

- `SrvWalletScreen` provider rolunde bile `customerWalletProvider` okuyor.
- `SrvTransactionsScreen` provider rolunde bile `customerTransactionsProvider` okuyor.
- Transaction filtreleri DB'deki `transaction_type` degerleriyle uyumlu degil.
- Provider'in gelen SRV indirim taleplerini kabul/ret edecegi mobil ekran veya offer detay entegrasyonu yok.
- Musterinin indirim talebi status karti offer/job detaylarinda uc uca gorunmuyor.
- Sadakat indirimi takip ediliyor ancak teklif/talep fiyat akisinda kullanilmiyor.
- Kampanya baglamiyla talep olusturma route parametresi var, fakat job create akisi kampanya indirimi/baglantisini veri modeline islemiyor.
- Profil one cikarma kaydi olusuyor, fakat provider listeleme/siralama yuzeylerinde etkisi garanti edilmeli.
- Acil servis siralamasinda promotion etkisinin sinirli kalacagi kurallar testle korunmali.
- Bildirim tipleri var, fakat SRV olaylarinin notification uretimi uc uca dogrulanmali.
- Admin aksiyonlari var, fakat tum DB RPC'leri ile admin web aksiyonlari arasindaki kapsama eslestirmesi tamamlanmali.

## Faz 1 - Rol Bazli Cuzdan ve Gecmis Hatalarini Duzelt

### 1.1 Wallet provider secimi

Dosyalar:

- `lib/features/srv_points/presentation/screens/srv_wallet_screen.dart`
- `lib/features/srv_points/presentation/controllers/srv_providers.dart`

Yapilacaklar:

- `SrvWalletScreen` icinde rol `provider` ise `providerWalletProvider`, musteri ise `customerWalletProvider` izlenmeli.
- Retry aksiyonu aktif role gore dogru provider'i invalidate etmeli.
- Provider wallet bos donerse "Henüz bir SRV cüzdanınız bulunmuyor" yerine provider icin daha net mesaj gosterilmeli.
- Cuzdan ekrani role gore su metrikleri gostermeli:
  - Musteri: toplam, kullanilabilir, bekleyen, gonderilen/harcanan.
  - Provider: toplam, kullanilabilir, bekleyen, harcanan, dondurulan.

Kabul kriterleri:

- Musteri hesabinda sadece musteri wallet verisi gorunur.
- Hizmet veren hesabinda provider wallet verisi gorunur.
- Provider profilinden `SRV Cüzdanım` acildiginda musteri wallet sorgusu atilmaz.

### 1.2 Transaction gecmisi role gore calismali

Dosyalar:

- `lib/features/srv_points/presentation/screens/srv_transactions_screen.dart`
- `lib/features/srv_points/presentation/controllers/srv_providers.dart`
- `lib/features/srv_points/data/srv_points_repository.dart`

Yapilacaklar:

- `SrvTransactionsScreen` role gore `customerTransactionsProvider` veya `providerTransactionsProvider` kullanmali.
- Filtreler `earning`, `sent`, `spending`, `pending` gibi sanal degerleri direkt DB'ye gondermemeli.
- Repository seviyesinde filtre modeli eklenmeli:
  - `all`
  - `earned`
  - `sent`
  - `spent`
  - `pending`
  - `underReview`
- Bu filtreler role gore transaction type/status listelerine cevrilmeli.

Onerilen esleme:

| Filtre | Customer | Provider |
|---|---|---|
| `earned` | `service_reward`, `discount_transfer_refund`, `admin_adjustment` | `provider_satisfaction_bonus`, `discount_transfer_release`, `admin_adjustment` |
| `sent` | `discount_transfer_hold`, `discount_transfer_release` | yok veya bos |
| `spent` | yok veya `discount_transfer_release` gorunumu | `ad_spend`, `campaign_boost`, `provider_dissatisfaction_penalty` |
| `pending` | `status = pending` | `status = pending` |
| `underReview` | `status = under_review` | `status = under_review` |

Kabul kriterleri:

- Filtre secildiginde DB'de olmayan `transaction_type = earning` gibi sorgular atilmaz.
- Provider kendi promotion/campaign harcamalarini gecmiste gorur.
- Musteri bekleyen indirim transferini gecmiste gorur.

## Faz 2 - SRV Indirim Talebi Akisini Tamamla

### 2.1 Musteri teklif detayindan indirim talep edebilmeli

Dosyalar:

- `lib/features/offers/presentation/screens/offer_detail_screen.dart`
- `lib/features/offers/presentation/widgets/**`
- `lib/core/constants/route_paths.dart`
- `lib/core/router/routes_srv_points.dart`
- `lib/features/srv_points/presentation/screens/srv_discount_request_screen.dart`

Yapilacaklar:

- Musteri, pending veya accepted teklifte `SRV ile %10 indirim talep et` CTA'sini gormeli.
- CTA sadece:
  - current user job customer ise,
  - offer status `pending` veya `accepted` ise,
  - mevcut aktif/pending discount request yoksa,
  - customer wallet `available_points >= 40` ise aktif olmali.
- Yetersiz bakiye varsa disabled CTA ve bakiye aciklamasi gosterilmeli.
- Talep olustuktan sonra offer detayinda status karti gorunmeli:
  - `Beklemede`
  - `Kabul edildi`
  - `Reddedildi`
  - `Hizmet tamamlanınca aktarılacak`
  - `İade edildi`

Kabul kriterleri:

- Musteri ayni offer icin ikinci aktif indirim talebi olusturamaz.
- Talep sonrasi 40 SRV available'dan dusup pending'e gider.
- Talep ekrani kullaniciyi sadece offer id ile degil, teklif/provider/fiyat ozetiyle bilgilendirir.

### 2.2 Provider gelen indirim taleplerini kabul/ret edebilmeli

Dosyalar:

- `lib/features/srv_points/presentation/screens/provider_srv_discount_requests_screen.dart` yeni dosya
- `lib/features/srv_points/presentation/widgets/srv_widgets.dart`
- `lib/features/srv_points/presentation/controllers/srv_providers.dart`
- `lib/features/profile/presentation/widgets/profile_tab_provider_body.dart`
- `lib/features/catalog/presentation/screens/provider_home_screen.dart`
- `lib/core/constants/route_paths.dart`
- `lib/core/router/routes_srv_points.dart`

Yapilacaklar:

- Yeni route ekle: `/provider/srv-discount-requests`.
- Provider profilinde ve provider home'da `Gelen SRV İndirimleri` menusu/karti ekle.
- `providerIncomingTransfersProvider` ile provider'a gelen talepler listelensin.
- Her talep kartinda:
  - musteri adi,
  - job/offer bilgisi,
  - 40 SRV,
  - %10 indirim,
  - status,
  - tarih,
  - kabul/ret aksiyonlari yer almali.
- Kabul/ret aksiyonlari `respondSrvDiscountRequest` kullanmali.
- Kabul/ret sonrasi ilgili providerlar invalidate edilmeli:
  - `providerIncomingTransfersProvider`
  - `providerWalletProvider`
  - `providerTransactionsProvider`
  - offer/detail providerlari, varsa.

Kabul kriterleri:

- Provider sadece kendi provider id'sine gelen talepleri gorur.
- Kabul edilen talep `accepted` olur ve musterinin puani hizmet tamamlanana kadar pending kalir.
- Reddedilen talepte hold transaction `cancelled` olur ve 40 SRV musteriye geri doner.

### 2.3 Indirim transfer release/refund senaryolari garanti altina alinmali

Dosyalar:

- `supabase/migrations/<timestamp>_complete_srv_discount_lifecycle.sql`
- `supabase/migrations/20260627000000_srv_points_campaigns_promotions.sql` referans alinacak, mevcut migration degistirilmeyecek.

Yapilacaklar:

- `release_srv_discount_transfer` sadece `accepted` status icin calismali.
- Completion confirmation trigger'i tekrar calisirsa idempotent olmali.
- Offer/job/appointment iptali durumunda `refund_srv_discount_transfer` tetiklenmeli.
- Accepted offer iptal edilirse pending SRV iade edilmeli.
- Appointment `cancelled` olursa pending SRV iade edilmeli.
- Job cancelled/disputed akisi varsa pending/released SRV icin net kural uygulanmali:
  - completion oncesi: musteriye iade.
  - release sonrasi itiraz: admin incelemesine alin veya refund RPC.

Kabul kriterleri:

- Tamamlanan ve dogrulanan hizmette accepted transfer provider wallet'a aktarilir.
- Reddedilen/iptal edilen istekte musteri bakiyesi eski haline doner.
- Trigger/RPC tekrar cagrilirsa cift aktarim olmaz.

## Faz 3 - Sadakat Indirimini Gercek Akisa Bagla

### 3.1 Loyalty kuralini netlestir

Kaynak dokumanda kural:

- Ayni hizmet verenden 5 tamamlanmis hizmet alan musteri, 6. hizmette 1 kez %10 indirim kazanir.

Yapilacak urun karari:

- UI metinlerinde "6 hizmet aldığınızda" yerine "5 hizmet tamamlayınca 6. hizmette" dili kullanilmali.
- `completed_count >= 5` ve `reward_available = true` ise kullanilabilir hak var kabul edilmeli.

### 3.2 Loyalty reward kullanma RPC'si ekle

Yeni RPC onerisi:

- `apply_srv_loyalty_reward(p_offer_id uuid)`
- Alternatif: `apply_srv_loyalty_reward_to_job(p_job_id uuid, p_provider_id uuid)`

Backend kurallari:

- Cagiran kullanici job customer olmali.
- Offer provider'i loyalty provider ile eslesmeli.
- `reward_available = true` olmali.
- Hak daha once kullanilmamis olmali.
- Offer pending veya accepted uygun status'te olmali.
- Kullanildiginda:
  - `reward_available = false`
  - `reward_used_at = now()`
  - yeni cycle icin `completed_count = 0` veya mevcut sayac urun kararina gore devam etmeli.
  - `srv_points_transactions` icine 0 puan yazilamayacagi icin ayrica `srv_loyalty_usages` tablosu veya audit event tablosu eklenmeli.

Onerilen yeni tablo:

```sql
create table public.srv_loyalty_usages (
  id uuid primary key default gen_random_uuid(),
  loyalty_reward_id uuid not null references public.srv_loyalty_rewards(id),
  job_id uuid references public.jobs(id),
  offer_id uuid references public.offers(id),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  discount_rate numeric(4,2) not null default 10.00,
  status text not null check (status in ('applied', 'cancelled', 'completed')) default 'applied',
  created_at timestamptz default now(),
  completed_at timestamptz
);
```

Kabul kriterleri:

- Musteri sadakat hakkini teklif uzerinden uygulayabilir.
- Ayni hak ikinci kez kullanilamaz.
- Iptal durumunda hak urun kararina gore iade edilir veya kullanilmis sayilir; MVP icin iptalde iade onerilir.

### 3.3 UI entegrasyonu

Dosyalar:

- `lib/features/srv_points/presentation/screens/srv_loyalty_screen.dart`
- `lib/features/srv_points/presentation/screens/srv_loyalty_detail_screen.dart`
- `lib/features/offers/presentation/screens/offer_detail_screen.dart`
- `lib/features/providers/presentation/**` veya mevcut provider detail dosyasi

Yapilacaklar:

- Loyalty detail ekraninda aktif hak varsa "Bu hizmet verenden tekliflerde %10 sadakat indirimi kullan" CTA'si eklenmeli.
- Offer detail ekraninda provider/customer eslesmesine gore sadakat hak karti gosterilmeli.
- Sadakat indirimi, SRV transfer indirimiyle ayni anda kullanilacak mi netlestirilmeli.
- MVP onerisi: ayni offer uzerinde sadece bir indirim tipi kullanilsin.

Kabul kriterleri:

- Sadakat hakki sadece ayni provider icin gorunur.
- Kullanilan sadakat indirimi offer/job detayinda gorunur.

## Faz 4 - Kampanya Baglamini Talep ve Teklif Akisina Bagla

### 4.1 Job create kampanya parametresini okumali

Dosyalar:

- `lib/features/jobs/presentation/screens/job_create_screen.dart`
- `lib/features/jobs/data/job_repository.dart`
- `lib/features/jobs/domain/job.dart`
- `supabase/migrations/<timestamp>_link_campaigns_to_jobs.sql`

Yapilacaklar:

- `campaignId` query parametresi `JobCreateScreen` tarafinda okunmali.
- Campaign detail'deki `Bu kampanyayla talep oluştur` CTA'si bu parametreyi zaten tasiyor; job create bunu gorunur kampanya ozeti olarak gostermeli.
- `jobs` tablosuna `campaign_id` eklenmeli veya job-campaign relation tablosu olusturulmali.
- Kampanya provider'i belli ise talep ilgili provider'a yonlenecek mi, yoksa genel talep olarak mi acilacak netlestirilmeli.
- MVP onerisi: kampanya detail'den gelen talep provider baglamlidir ve ilgili provider'a teklif/mesaj akisini kolaylastirir.

Kabul kriterleri:

- Kampanyadan talep olusturuldugunda job kaydinda campaign reference bulunur.
- Kampanya indirimi job/offer detayinda gorunur.

### 4.2 Kampanya indirimini teklif ekranlarinda goster

Dosyalar:

- `lib/features/offers/presentation/screens/offer_create_screen.dart`
- `lib/features/offers/presentation/screens/offer_detail_screen.dart`
- `lib/features/jobs/presentation/screens/job_detail_screen.dart`

Yapilacaklar:

- Provider teklif verirken job kampanyadan geldiyse kampanya bilgisi gosterilmeli.
- Musteri teklif detayinda kampanya indirimi bilgisini gormeli.
- Kampanya indirimi, SRV transfer indirimi ve sadakat indirimi cakisma kurali uygulanmali.

MVP cakisma kurali:

- En fazla bir indirim uygulanir.
- Oncelik sirası:
  1. Kampanya indirimi
  2. Sadakat indirimi
  3. SRV transfer indirimi
- Alternatif urun karari istenirse bu kisim degistirilebilir.

## Faz 5 - Promotion ve Siralama Etkisini Tamamla

### 5.1 Profil one cikarma etkisi listelemelere yansimali

Dosyalar:

- `lib/features/catalog/data/**`
- `lib/features/catalog/presentation/screens/provider_search_screen.dart`
- `lib/features/catalog/presentation/screens/customer_home_screen.dart`
- ilgili Supabase RPC/query migrationlari

Yapilacaklar:

- Aktif `provider_promotions` kaydi olan provider'lar normal provider listelerinde sinirli avantaj alir.
- Siralama onerisi:
  - aktif uygunluk / verification
  - kategori ve lokasyon uyumu
  - boosted status
  - avg_rating
  - completed job count
  - created_at veya distance
- Kartta "Öne Çıkan" etiketi gorunmeli.
- Promotion expired kayitlari scheduled job veya query filtresiyle etkisiz hale gelmeli.

Kabul kriterleri:

- Provider 20 SRV harcayinca active promotion olusur.
- Active promotion provider listesinde gorunur etki yapar.
- Sure dolunca provider one cikmis gibi gorunmez.

### 5.2 Acil servis siralamasinda promotion sinirli etki etmeli

Dosyalar:

- `lib/features/emergency/**`
- `supabase/migrations/**nearby_available_jobs**` veya emergency RPC'leri

Yapilacaklar:

- Acil servis/yol yardim akisinda siralama onceligi dokumana uygun korunmali:
  - yakinlik
  - musaitlik
  - hizli donus
  - SRV puani
  - memnuniyet
  - tamamlanan is
- Promotion acil akista sadece etiket veya esitlik bozucu dusuk agirlik olmali.

Kabul kriterleri:

- Uzak ama boosted provider, yakin ve uygun provider'in onune gecmez.
- Testlerde boosted provider'in yalnizca esit kosullarda avantaj aldigi dogrulanir.

## Faz 6 - Admin SRV Kapsamini Tamamla

### 6.1 Admin aksiyon kapsami

Dosyalar:

- `admin-web/src/lib/data/srv.ts`
- `admin-web/src/actions/srv-actions.ts`
- `admin-web/src/app/admin/srv/**`
- `supabase/migrations/<timestamp>_complete_srv_admin_rpcs.sql`

Yapilacaklar:

- Admin web aksiyonlari su DB RPC'leriyle birebir eslesmeli:
  - approve transaction
  - cancel transaction
  - mark under review
  - freeze wallet
  - unfreeze wallet
  - remove campaign
  - cancel promotion
  - add admin adjustment
- Eksikse `admin_adjust_srv_wallet` RPC'si eklenmeli:
  - pozitif/negatif adjustment
  - zorunlu admin note
  - transaction kaydi
  - wallet update
- Campaign status yonetimi admin web'de `active`, `rejected`, `removed`, `paused` icin tamamlanmali.
- Promotion status admin web'de `cancelled`, `under_review`, `expired` icin tamamlanmali.

Kabul kriterleri:

- Admin her SRV hareketini gorebilir.
- Admin supheli islemi incelemeye alabilir, onaylayabilir veya iptal edebilir.
- Admin cuzdan dondurup acabilir.
- Admin kampanyayi yayindan kaldirabilir.
- Admin aksiyonlari transaction/admin note audit izi birakir.

### 6.2 Supheli islem kurallari

Yapilacaklar:

- `evaluate_srv_transaction_risk` su kurallari kapsayacak sekilde genisletilmeli:
  - ayni musteri ayni provider'a 30 gun icinde 3'ten fazla SRV transferi,
  - ayni provider'in kisa surede cok sayida yeni hesaptan SRV almasi,
  - dusuk tutarli islerde yuksek SRV transferi,
  - ayni IP/device sinyali varsa tekrarli hareket,
  - cok kisa surede olagan disi memnuniyet bonusu.
- MVP'de device/IP yoksa bu kurallar TODO olarak degil, nullable alanlarla hazir tasarim olarak eklenmeli.
- Riskli hareketler dogrudan available'a eklenmemeli; `under_review` veya `pending` kalmali.

Kabul kriterleri:

- Risk flag admin web suspicious sayfasinda gorunur.
- Riskli transaction kullanilabilir bakiyeye cift etkide bulunmaz.

## Faz 7 - Bildirim Entegrasyonu

Dosyalar:

- `lib/features/notifications/domain/notification_type.dart`
- `lib/features/notifications/**`
- `supabase/migrations/20260627000002_srv_seed_and_notifications.sql`
- ilgili notification RPC/trigger dosyalari

Yapilacaklar:

- Su olaylar notification uretmeli:
  - musteri +10 SRV kazandi,
  - provider +5 SRV kazandi,
  - provider -5 SRV kaybetti,
  - musteri indirim talep etti,
  - provider indirim talebini kabul etti,
  - provider indirim talebini reddetti,
  - SRV transferi hizmet tamamlaninca aktarildi,
  - SRV transferi iade edildi,
  - provider promotion baslatti,
  - kampanya yayina alindi,
  - kampanya SRV ile one cikarildi,
  - sadakat indirimi kazanildi,
  - SRV islemi incelemeye alindi.
- Notification payload'lari route hedefi tasimali:
  - wallet
  - transaction detail veya list
  - offer detail
  - campaign detail
  - provider incoming discount requests

Kabul kriterleri:

- Her kritik SRV olayi uygulama ici notification listesinde gorunur.
- Push token varsa push bildirimi gider.
- Bildirime tiklayinca ilgili ekrana gidilir.

## Faz 8 - Disclosure, Hukuki Metin ve UX Tutarliligi

Dosyalar:

- `lib/features/srv_points/presentation/widgets/srv_widgets.dart`
- `lib/features/srv_points/presentation/screens/**`
- `lib/features/profile/**`
- `docs/04-setup-guide.md` veya legal metinlerin bulundugu dosya

Yapilacaklar:

- Su ibare ilgili ekranlarda gorunmeli:
  - "SRV Puan nakde çevrilemez, banka hesabına aktarılamaz ve yalnızca Servio içinde indirim, reklam, kampanya ve görünürlük avantajları için kullanılabilir."
- Gosterilmesi gereken ekranlar:
  - SRV cuzdan
  - SRV indirim talebi
  - provider promotion satin alma
  - kampanya boost onayi
  - SRV transaction gecmisi
  - profil SRV kartlari
- UI string'leri Turkce olmali.
- Kod yorumlari, class ve dosya isimleri Ingilizce kalmali.

Kabul kriterleri:

- SRV'nin para/coin/token gibi algilanacagi bir metin kalmaz.
- Harcama onayi olan her ekranda SRV'nin geri donus ve kullanim kurali aciktir.

## Faz 9 - Test Plani

### 9.1 Flutter unit ve widget testleri

Eklenmesi/guncellenmesi gereken testler:

- `test/features/srv_points/data/srv_points_repository_test.dart`
  - `respondSrvDiscountRequest`
  - provider/customer transaction filtering
  - provider wallet read
- `test/features/srv_points/presentation/screens/srv_wallet_screen_test.dart`
  - customer role customer wallet gosterir
  - provider role provider wallet gosterir
- `test/features/srv_points/presentation/screens/srv_transactions_screen_test.dart`
  - role bazli provider secimi
  - filtrelerin dogru query modeline cevrilmesi
- `test/features/srv_points/presentation/screens/provider_srv_discount_requests_screen_test.dart`
  - pending talep listelenir
  - kabul/ret aksiyonlari repo metodunu cagirir
- `test/features/offers/presentation/screens/offer_detail_screen_test.dart`
  - SRV discount CTA gorunurlugu
  - yetersiz bakiye disabled state
  - mevcut talep status karti
- `test/features/srv_points/presentation/screens/srv_loyalty_screen_test.dart`
  - aktif sadakat hakki
  - hak kullanildiktan sonra state
- `test/features/srv_points/presentation/screens/provider_promotion_screen_test.dart`
  - 20 SRV/gun harcama onayi
  - yetersiz bakiye state
- `test/features/srv_points/presentation/screens/provider_campaigns_screen_test.dart`
  - kampanya boost
  - pause/edit

### 9.2 Supabase SQL/RPC testleri

Supabase local test veya SQL smoke senaryolari:

- Customer service confirmation:
  - appointment completed degilse hata.
  - sadece customer confirm edebilir.
  - ikinci confirm cift puan vermez.
- Provider satisfaction:
  - satisfied +5.
  - neutral 0 ve bakiye degismez.
  - dissatisfied -5 ve bakiye negatif olmaz.
- Discount transfer:
  - request 40 SRV hold.
  - insufficient balance hata.
  - provider accept.
  - provider reject refund.
  - completion release.
  - cancellation refund.
  - retry idempotency.
- Loyalty:
  - 5 tamamlamada reward available.
  - 6. hizmette apply.
  - tekrar apply engellenir.
- Promotion:
  - 20 SRV/gun.
  - active promotion extend.
  - insufficient balance hata.
  - expiry.
- Campaign:
  - create/update/pause.
  - boost 20 SRV/gun.
  - public read only active/date-valid.
- Admin:
  - non-admin RPC access denied.
  - approve/cancel/freeze/unfreeze.

### 9.3 Integration ve manual test senaryolari

`docs/18-app-improvements-manual-test-scenarios.md` icine SRV bolumu eklenmeli:

1. Musteri hizmet alir, appointment completed olur, musteri hizmeti dogrular.
2. Musteri +10 SRV kazanir, provider memnuniyete gore +5 alir.
3. Musteri yeni teklifte 40 SRV ile %10 indirim talep eder.
4. Provider gelen talebi reddeder; musteri bakiyesi iade olur.
5. Musteri tekrar talep eder; provider kabul eder.
6. Hizmet tamamlanip dogrulanir; 40 SRV provider'a aktarilir.
7. Provider 20 SRV ile profilini one cikarir.
8. Provider kampanya olusturur ve 20 SRV ile one cikarir.
9. Musteri kampanyadan talep olusturur.
10. Ayni provider ile 5 tamamlanan hizmet sonrasi sadakat hakki kazanilir.
11. 6. hizmette sadakat indirimi uygulanir.
12. Admin supheli SRV islemini incelemeye alir, onaylar veya iptal eder.
13. Admin wallet dondurur ve tekrar acar.

## Faz 10 - Verification Komutlari

Kod degisiklikleri tamamlandiktan sonra:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test --coverage
```

Supabase degisiklikleri varsa:

```bash
supabase start
supabase db reset
supabase db push
```

Admin web degisiklikleri varsa:

```bash
cd admin-web
npm install
npm run lint
npm run build
```

## Uygulama Sirasi

1. Rol bazli wallet ve transaction bug'larini duzelt.
2. Transaction filtre modelini duzelt.
3. Provider gelen SRV indirim talepleri ekranini ekle.
4. Offer detail icine musteri indirim talebi ve status kartlarini bagla.
5. Discount lifecycle refund/release idempotency migration'ini ekle.
6. Sadakat indirimi apply RPC ve UI akisini ekle.
7. Kampanya -> job/offer baglamini veri modeline bagla.
8. Promotion etkisini provider listeleme ve emergency kurallarina bagla.
9. Admin eksik aksiyonlarini tamamla.
10. Bildirimleri SRV olaylarina bagla.
11. Disclosure metinlerini tum ilgili ekranlara yerlestir.
12. Unit, widget, SQL ve manual testleri tamamla.

## Tamamlanma Tanimi

SRV sistemi ancak su kosullarin hepsi saglaninca tamamlanmis sayilir:

- Musteri ve provider tarafinda tum SRV kazanma, harcama, transfer, iade ve gecmis akislari calisir.
- Her SRV hareketi `srv_points_transactions` icinde audit edilebilir.
- Cuzdan toplam/kullanilabilir/bekleyen/harcanan/dondurulan degerleri cift yazim veya negatif bakiye uretmez.
- Serbest SRV transferi yoktur; tum transferler job/offer/appointment baglamina baglidir.
- Provider indirim talebini mobil uygulamadan kabul/ret edebilir.
- Sadakat indirimi gercek teklif/talep akisinda kullanilabilir.
- Kampanya ve promotion harcamalari provider bakiyesini dusurur ve kullanici yuzeylerinde gorunur etki yapar.
- Acil servis siralamasi reklamla manipule edilemez.
- Admin tum SRV risk ve mudahale ihtiyaclarini panelden yonetebilir.
- `flutter analyze` ve `flutter test` temiz gecer.
- Admin web lint/build temiz gecer.
- Manual SRV senaryolari tamamlanir.
