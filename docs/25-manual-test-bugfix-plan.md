# Manual Test Bugfix Plan

Branch hedefi: `fix/manual-test-regressions`

Bu plan, 2026-06-29 manuel Android/iOS testinde görülen hataları fazlara ayırır. Amaç önce crash, veri kaybı ve temel akış blokajlarını kapatmak; sonra bildirim, admin görünürlük ve UI iyileştirmelerini tamamlamaktır.

## Uygulama Durumu

Son güncelleme: 2026-06-29

| Madde | Durum | Not |
|---|---|---|
| iOS bildirim izni uygulama başında istenmemeli | Done | iOS local notification init permission istemeyecek şekilde ayarlandı; izin profil bildirim CTA'sına bırakıldı. |
| Profil setup GPS dönüşü profil türü ekranına gitmemeli | Done | Setup tamamlanmadan `locationPicker/locationView` route'larına izin verildi. |
| Hizmet bölgesi il/ilçe datası genişletilmeli | Partial | 81 il ve ana ilçeler migration ile eklendi, `service_regions` dolduruluyor. Tüm resmi ilçeler gerekiyorsa data kapsamı ayrıca genişletilmeli. |
| IBAN TR prefix ve sadece rakam | Done | Formatter TR prefix'i koruyor, TR sonrası 24 rakamla sınırlıyor. |
| Admin başvuru belgelerini görebilmeli | Done | Admin provider detayında belge linki, durum ve yüklenme zamanı gösteriliyor. |
| Başvuru onay/red/revizyon bildirimi | Done | Admin action `send-notification` Edge Function'ı çağırıyor; function service role ile admin event kabul ediyor, in-app ve FCM gönderimini tek yerden yapıyor. Bildirim hatası admin UI'da info toast olarak gösteriliyor. |
| Provider talepler sayfası DB hatası | Partial | Client RPC response parse toleransı eklendi. RPC/RLS contract staging üzerinde ayrıca doğrulanmalı. |
| Acil talep Taleplerim sayfasına hemen düşmeli | Done | Emergency success sonrası ilgili provider'lar invalidate ediliyor; `MyJobsScreen` state temizlenince yeniden yüklüyor. |
| Android mesaj/teklif bildirimleri | Partial | Android default channel ve local notification channels eklendi. Staging FCM payload/log doğrulaması gerekli. |
| Yeni teklif bildirimi duplicate olmamalı | Done | Teklif bildirimi repository katmanında tek kaynak olarak bırakıldı. |
| Android profil crash | Done | Profil hero layout sabit constraint ile sınırlandı. |
| Profil tasarım iyileştirmesi | Partial | Crash odaklı profil shell düzenlendi; kapsamlı UX revizyonu ayrı iterasyon olarak kalabilir. |
| Yakınındakiler yatay liste | Done | Müşteri ana sayfası yakın provider listesi yatay scroll'a çevrildi. |
| Randevu detayında canlı takip devre dışı | Done | Canlı takip butonu randevu detayından kaldırıldı. |

### Kalan Doğrulama

- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] `cd admin-web && npm run lint`
- [ ] `cd admin-web && npm run typecheck`
- [ ] Staging `supabase db push`
- [ ] `send-notification` Edge Function deploy ve provider approval push log doğrulaması
- [ ] Android/iOS gerçek cihaz manuel regresyon

## Kapsam ve Öncelik

| Öncelik | Alan | Neden |
|---|---|---|
| P0 | Crash, başvuru belgeleri, provider talepleri, acil talebin listeye düşmemesi | Temel kullanım ve operasyon bloke oluyor |
| P1 | Bildirim izin zamanı, FCM kanal/push, teklif/onay bildirimleri | İki taraflı marketplace akışını etkiliyor |
| P1 | GPS route dönüşü, IBAN formatı, il/ilçe datası | Onboarding ve başvuru tamamlamayı etkiliyor |
| P2 | Profil tasarımı, Yakınındakiler yatay liste, canlı takip devre dışı | UX ve ürün kararı |

## Genel Teknik Bulgular

- iOS bildirim izni `FcmInitializer.initState()` içinde uygulama açılışında tetikleniyor olabilir. `FcmService.initialize()` izin istemiyor ama `FlutterLocalNotificationsPlugin.initialize` ve iOS notification lifecycle davranışı ile birlikte erken izin deneyimi oluşuyor. İzin isteme yalnızca profil/bildirim ayarı CTA'sına taşınmalı.
- Profil setup içindeki GPS seçimi `LocationPickerTile` üzerinden genel `RoutePaths.locationPicker` route'una gidiyor. Setup tamamlanmamış kullanıcıda route guard veya redirect tekrar profil türü/setup ekranına döndürebiliyor. Setup içi konum seçiminde guarded route yerine setup'a özel return flow kullanılmalı.
- Hizmet bölgesi seed'i yalnızca İstanbul ilçelerini içeriyor. `cities`, `districts`, `service_regions` tablolarına Türkiye il/ilçe datası migration ile eklenmeli.
- IBAN formatter harf/rakam kabul ediyor ve kullanıcıdan `TR` yazmasını bekliyor. Ürün kararı: `TR` otomatik prefix, kalan 24 karakter yalnızca rakam.
- Admin provider detayında `getProviderDocuments()` var ancak belge görünürlüğü UI veya `file_url` alanı eşleşmesi nedeniyle bozuk. Admin sadece "incelemede" görüyor, dosya linki/önizleme yok.
- Provider talepleri `JobRepository.getNearbyAvailableJobs()` RPC'sine bağlı. Kullanıcı mesajı "veritabanı işlemi tamamlanamadı" muhtemelen RPC/RLS/parametre veya function return shape hatası.
- Android profil crash'i `BoxConstraints forces an infinite ...` tipinde. Profil sayfasındaki bazı kart/row widget'ları `ListView` içinde `double.infinity`, `Expanded`, `Row` ve unbounded layout kombinasyonu ile crash üretiyor olabilir. Profil UI sadeleştirme ile birlikte layout constraints düzeltilmeli.
- Müşteri ana sayfası `Yakınındakiler` alanı `Column` ile alt alta render ediliyor. iOS'ta beklenen yatay liste için `SizedBox(height) + ListView.separated(scrollDirection: Axis.horizontal)` kullanılmalı.
- Acil talep oluşturma sonrası `EmergencyRequestScreen` sadece controller reset edip home'a gidiyor. `jobControllerProvider` ve ilgili müşteri job listesi invalidate/load edilmediği için `Taleplerim` ekranı restart sonrası güncelleniyor.
- Android logu background mesajın geldiğini gösteriyor: `FCM: Background message received`. Ancak notification channel metadata yok ve analytics uyarısı var. Channel metadata eksikliği foreground/background gösterim davranışını bozabilir. Mesaj gelmiş ama kullanıcıya banner çıkmamış olabilir.
- Yeni teklif bildirimleri için edge function/trigger dosyası docs'ta var ama repo `supabase/functions/send-offer-notification` içermiyor. Trigger veya function eksikliği muhtemel.
- Canlı takip şimdilik ürün dışı bırakılacak. Randevu detayındaki canlı takip butonu ve route entry güvenli şekilde devre dışı bırakılmalı.

---

## Faz 0 - Reprodüksiyon, Log ve Güvenlik Kontrolleri

### Amaç

Her hatayı başlamadan önce doğru katmana bağlamak ve env/secret sızıntısı olmadan test komutlarını hazırlamak.

### İşler

- `flutter analyze` ve mevcut unit test durumunu değişiklik öncesi kaydet.
- Android profil crash için cihaz logundan tam stack trace al:
  - `flutter run --dart-define=...`
  - Profil tabına girildiği anda `BoxConstraints` stack'inde geçen widget dosyasını not et.
- Provider talepleri hatası için Supabase RPC hata mesajını yakala:
  - `JobRepository.getNearbyAvailableJobs`
  - RPC: `get_nearby_available_jobs`
  - Migration: `supabase/migrations/20260627000010_nearby_available_jobs_rpc.sql`
  - Fix migration: `supabase/migrations/20260627000012_fix_nearby_available_jobs_fallback.sql`
- Bildirimler için DB kontrolü yap:
  - `notification_tokens`: Android/iOS token var mı?
  - `notifications`: provider approval, offer created ve message insert sonrası in-app kayıt oluşuyor mu?
  - Edge Function logs: message notification, emergency notification, offer notification.

### Doğrulama

- Her bug için "client", "admin-web", "migration/RPC", "edge function" etiketi netleşmiş olacak.
- `.env.local` veya service role key hiçbir dokümana/loga eklenmeyecek.

---

## Faz 1 - Onboarding ve Başvuru Akışı

### 1.1 iOS Bildirim İzni Uygulama Başında İstenmemeli

Kullanıcı hatası:

- Bildirim izni uygulama başında istiyor (iOS).

Plan:

- `lib/core/services/fcm_initializer.dart`
  - App açılışında token alma ve izin isteme davranışını ayır.
  - `FcmService.initialize()` sadece message listener, notification tap ve foreground local notification kanal kurulumunu yapsın.
  - iOS'ta izin isteme yalnızca açık kullanıcı aksiyonunda çalışsın.
- `lib/core/services/fcm_service.dart`
  - `requestPermissionAndGetToken()` korunacak; bu metot sadece profil bildirim izin kartı gibi CTA'lardan çağrılacak.
  - `initialize()` içinde APNs/FCM token alma sadece permission `authorized/provisional` ise yapılmaya devam edecek.
- `lib/features/profile/presentation/widgets/profile_tab_notification_permission_section.dart`
  - Kullanıcı "Bildirimleri Aç" dediğinde izin iste, token al ve `notification_tokens` kaydı yap.
  - İzin kapalıysa ayarlara yönlendirme metni göster.

Dosyalar:

- `lib/core/services/fcm_initializer.dart`
- `lib/core/services/fcm_service.dart`
- `lib/features/profile/presentation/widgets/profile_tab_notification_permission_section.dart`
- Test: `test/core/services` veya uygun controller/widget testi eklenebilir.

Doğrulama:

- iOS temiz kurulumda splash/login/onboarding sırasında sistem izin dialogu çıkmaz.
- Profilde bildirim CTA'sına basınca izin dialogu çıkar.
- İzin verilince `notification_tokens` kaydı oluşur.

### 1.2 Profil Setup GPS Seçimi Profil Türü Sayfasına Dönmemeli

Kullanıcı hatası:

- Profil seçiminde GPS seç'e basınca tekrar Profil Tür seçim sayfasına gidiyor (iOS).

Plan:

- `LocationPickerTile` route kullanımını setup context için özelleştir.
- Customer setup için `pickerRoute` olarak setup izinli bir route kullan veya genel route guard'ı profile setup sırasında `RoutePaths.locationPicker` için geçici izinli kabul et.
- En güvenli yaklaşım:
  - `RouteGuards.isProfileSetupRoute` benzeri bir allowed set'e `RoutePaths.locationPicker` ekleme değil; bu route tüm authenticated kullanıcılara ait.
  - `RouteGuards` redirect mantığında profil setup tamamlanmamış kullanıcı `RoutePaths.locationPicker` veya `RoutePaths.locationView` içindeyse redirect etmesin.
- `lib/shared/widgets/location_picker_tile.dart`
  - `context.push` sonrası result gelmezse parent state korunmalı.
- `lib/features/profile/presentation/widgets/customer_setup_location_step.dart`
  - Location picker'dan döndüğünde controller alanları ve draft state kalıcı güncellenmeli.

Dosyalar:

- `lib/core/router/app_router.dart`
- `lib/core/router/route_guards.dart`
- `lib/shared/widgets/location_picker_tile.dart`
- `lib/features/profile/presentation/widgets/customer_setup_location_step.dart`
- Test: `test/core/router/route_guards_test.dart`

Doğrulama:

- iOS customer setup konum seçimi haritaya gider.
- Konum seçilip geri dönünce profil türü ekranına değil setup formuna döner.
- Android aynı akışta regresyon olmaz.

### 1.3 Hizmet Bölgesi Tüm İl/İlçeleri İçermeli

Kullanıcı hatası:

- Hizmet veren profil kurulumunda hizmet bölgesi manuel seçiliyor; bu iyi olabilir. Diğer tüm iller ve ilçeleri de ekle.

Plan:

- Mevcut manuel seçim korunacak.
- `supabase/migrations/20260606120000_profile_setup_reference_data.sql` sadece İstanbul seed'i içeriyor; yeni migration eklenecek:
  - `supabase/migrations/YYYYMMDDHHMMSS_seed_turkey_cities_districts.sql`
  - 81 il ve tüm ilçeler `cities`, `districts`, `service_regions` tablolarına upsert edilecek.
  - Slug normalization Türkçe karakterleri tutarlı üretmeli.
  - `service_regions` tüm ilçe kayıtları için aktif oluşturulacak.
- `lib/features/profile/presentation/widgets/provider_setup_service_areas_step.dart`
  - Varsayılan `_selectedCity = 'İstanbul'` yerine ilk aktif city veya kullanıcının profil şehri seçilecek.
  - Büyük data için şehir dropdown ve ilçe listesi performansı kontrol edilecek.

Dosyalar:

- Yeni migration: `supabase/migrations/*_seed_turkey_cities_districts.sql`
- `lib/features/profile/presentation/widgets/provider_setup_service_areas_step.dart`
- `lib/features/profile/data/profile_setup_metadata_repository.dart`

Doğrulama:

- Hizmet şehri dropdown'ında 81 il görünür.
- Seçilen ile bağlı ilçeler görünür.
- Kaydedilen `city`, `district`, `working_districts` DB'de doğru.

### 1.4 IBAN TR Prefix ve Sadece Rakam Girişi

Kullanıcı hatası:

- IBAN kısmında TR otomatik gelsin, geriye kalan değerler sadece number olsun.

Plan:

- `lib/core/formatters/iban_input_formatters.dart`
  - `trIban()` formatter'ını `TR` prefix'i silinmeyecek şekilde değiştir.
  - Kullanıcı paste ile `TR...`, `tr...` veya sadece rakam girse sonuç `TR00 0000 ...` formatına normalize edilmeli.
  - `TR` sonrası maksimum 24 rakam kabul edilmeli.
  - Harf girişi yok sayılmalı.
- `lib/features/profile/presentation/widgets/provider_setup_payment_info_step.dart`
  - `_ibanCtrl` init sırasında boşsa `TR` veya `TR ` ile başlat.
  - Keyboard type number olabilir; prefix text veya formatter yaklaşımı seçilecek.
  - Submit öncesi DB'ye boşlukları temizlenmiş `TR + 24 digits` yaz.
- `lib/core/validators/validators.dart`
  - Mevcut checksum korunacak.

Dosyalar:

- `lib/core/formatters/iban_input_formatters.dart`
- `lib/features/profile/presentation/widgets/provider_setup_payment_info_step.dart`
- Test: `test/core/formatters/iban_input_formatters_test.dart`, `test/core/validators/validators_test.dart`

Doğrulama:

- Boş alanda TR otomatik görünür.
- Harf yazılamaz, paste normalize edilir.
- 24 rakam tamamlanmadan validasyon hata verir.
- Geçerli IBAN validasyondan geçer.

---

## Faz 2 - Admin Başvuru Belgeleri ve Provider Onayı

### 2.1 Admin Panelde Belgeler Görünmeli

Kullanıcı hatası:

- Başvuruda eklenen belgeleri admin göremiyor panelde. Sadece incelemede yazıyor.

Plan:

- Admin data katmanı:
  - `admin-web/src/lib/data/providers.ts`
  - `getProviderDocuments(providerId)` şu an `provider_documents.file_url` seçiyor.
  - DB ve Edge Function gerçek alanını doğrula: `create-provider-document` hangi kolonları yazıyor? `file_url`, `media_file_id`, `storage_path`, `object_key` farkı olabilir.
  - Eğer dosya R2 public URL veya signed view URL gerektiriyorsa admin data fonksiyonunda dosya URL resolver ekle.
- Admin detay UI:
  - `admin-web/src/app/admin/providers/[id]/page.tsx`
  - `admin-web/src/app/admin/providers/[id]/provider-actions.tsx`
  - Belge listesinde her belge türü için:
    - durum rozeti
    - dosya adı/türü
    - "Görüntüle" linki
    - gerekirse "İndir" linki
  - Pending belge "İncelemede" yazabilir ama yanında dosya linki görünmeli.
- Backend:
  - RLS admin client/service role ile okunuyorsa sorun yok.
  - Eğer `file_url` null ise `provider_documents` ile `media_files` ilişkisi üzerinden resolve edilmeli.

Dosyalar:

- `admin-web/src/lib/data/providers.ts`
- `admin-web/src/app/admin/providers/[id]/page.tsx`
- `admin-web/src/app/admin/providers/[id]/provider-actions.tsx`
- `supabase/functions/create-provider-document/index.ts`
- `lib/features/profile/presentation/widgets/provider_setup_documents_step.dart`

Doğrulama:

- Başvuru sırasında yüklenen belge admin detayında dosya linkiyle görünür.
- Link yeni sekmede/indirilebilir şekilde çalışır.
- Eksik belge ayrı, yüklenmiş ama onay bekleyen belge ayrı görünür.

### 2.2 Başvuru Onaylanınca Bildirim Gitmeli

Kullanıcı hatası:

- Başvuru onaylanınca bildirim gitmedi (Android).

Plan:

- Admin action provider approval sadece `provider_profiles` update ediyor. Bildirim tetikleme yok.
- `admin-web/src/actions/provider-actions.ts`
  - `approveProvider`, `rejectProvider`, `requestRevisionProvider` sonrası ortak notification helper çağır.
  - In-app notification insert:
    - recipient profile id: provider profile'ın `profile_id` alanı
    - type: provider approval/revision/rejection için uygun enum/string
    - related id: provider profile id
  - Push için mevcut generic edge function kullanılabilir:
    - `supabase/functions/send-notification/index.ts` veya yeni `send-provider-application-notification`
  - Service role key client'a çıkmamalı; admin-web server action içinde server-side çalışmalı.
- `lib/core/router/notification_router.dart`
  - Provider approval notification tap route'u provider home/status sayfasına gitmeli.

Dosyalar:

- `admin-web/src/actions/provider-actions.ts`
- `supabase/functions/send-notification/index.ts` veya yeni edge function
- `lib/features/notifications/domain/notification_type.dart`
- `lib/core/router/notification_router.dart`

Doğrulama:

- Android provider cihazında onay push'u gelir.
- Uygulama içinde bildirim listesinde görünür.
- Bildirime basınca doğru ekrana gider.

---

## Faz 3 - İş/Talep Listeleri ve Veri Refresh

### 3.1 Hizmet Veren Talepler Sayfası DB Hatası

Kullanıcı hatası:

- Hizmet veren sayfasında talepler sayfasında "veritabanı işlemi tamamlanamadı" diyor.

Plan:

- Client:
  - `lib/features/jobs/presentation/screens/provider_available_jobs_screen.dart`
  - `lib/features/jobs/presentation/controllers/provider_available_jobs_controller.dart`
  - `lib/features/jobs/data/job_repository.dart`
- Backend:
  - `supabase/migrations/20260627000010_nearby_available_jobs_rpc.sql`
  - `supabase/migrations/20260627000012_fix_nearby_available_jobs_fallback.sql`
- Kontrol edilecekler:
  - RPC return kolonları `Job.fromJson` beklediği tüm alanları içeriyor mu?
  - `p_provider_id` olarak provider profile id mi, auth user id mi bekleniyor?
  - Onaylı provider için category id null mu?
  - RLS/RPC grant `authenticated` için verilmiş mi?
  - `.rpc()` dönüşü `List<dynamic>` değil PostgREST map/error döndürüyor mu?
- Fix yaklaşımı:
  - RPC contract'ı `JobRepository._jobColumns` ile birebir uyumlu hale getir.
  - `security definer` + explicit access checks ile RLS recursion/permission hatasını kaldır.
  - Client error mesajını teknik olmayan Türkçe fallback ile göster, debug logda gerçek hata kalsın.

Dosyalar:

- `lib/features/jobs/data/job_repository.dart`
- `lib/features/jobs/presentation/controllers/provider_available_jobs_controller.dart`
- Yeni migration: `supabase/migrations/*_fix_provider_available_jobs_rpc.sql`
- Test: `test/features/jobs/data/job_repository_test.dart`

Doğrulama:

- Onaylı provider talepler sayfasında uygun talepleri görür.
- Uygun talep yoksa boş state görünür.
- DB error kullanıcıya teknik metinle çıkmaz.

### 3.2 Acil Talep Taleplerim Sayfasına Hemen Düşmeli

Kullanıcı hatası:

- Bireyselde acil talep oluşturdum ama işlerim sayfasına hemen düşmedi. Restart gerekti.

Plan:

- `lib/features/emergency/presentation/screens/emergency_request_screen.dart`
  - Başarılı submit listener'ında:
    - `jobControllerProvider` state'ine created job append et veya invalidate edip current customer jobs reload et.
    - `customerHomeDataProvider` invalidate et.
    - `profileViewProvider(currentUserId)` invalidate et, stats güncellensin.
  - `context.go(RoutePaths.myJobs)` ürün kararı değerlendirilebilir. En azından home'a dönse bile "Taleplerim" açılınca data taze olmalı.
- `lib/features/jobs/presentation/controllers/job_providers.dart`
  - `JobController.createJob` append yapıyor; emergency controller ayrı repository kullandığı için ortak append/invalidate helper eklenebilir.
- `lib/features/emergency/data/emergency_repository.dart`
  - Oluşan job tam `Job` modelini dönüyorsa listeye direkt eklenebilir.

Dosyalar:

- `lib/features/emergency/presentation/screens/emergency_request_screen.dart`
- `lib/features/emergency/presentation/controllers/emergency_request_controller.dart`
- `lib/features/jobs/presentation/controllers/job_providers.dart`
- `lib/features/catalog/presentation/controllers/customer_home_provider.dart`

Doğrulama:

- Acil çağrı sonrası Taleplerim ekranında restart gerekmeden yeni iş görünür.
- Pull-to-refresh aynı kaydı duplicate göstermeden korur.

---

## Faz 4 - Bildirim Altyapısı

### 4.1 Android Mesaj Bildirimi Görünmüyor

Kullanıcı hatası ve log:

- Android cihaza mesaj bildirimi gitmedi.
- Log: `FCM: Background message received`
- Log: `Missing Default Notification Channel metadata in AndroidManifest. Default value will be used.`
- Log: `analytics library is missing`

Plan:

- `android/app/src/main/AndroidManifest.xml`
  - Default notification channel metadata ekle:
    - `com.google.firebase.messaging.default_notification_channel_id`
    - channel id uygulamadaki foreground channel ile aynı veya ayrı: `servio_messages`
  - Default icon/color metadata değerlendir.
- `lib/core/services/fcm_initializer.dart`
  - Android local notification channel create işlemi explicit yapılmalı:
    - `AndroidFlutterLocalNotificationsPlugin.createNotificationChannel`
    - channel id server payload ile uyumlu olmalı.
  - Foreground channel `servio_fg` yerine kalıcı ürün channel'ları:
    - `servio_messages`
    - `servio_offers`
    - `servio_general`
- `supabase/functions/send-message-notification/index.ts`
  - Android payload'a `android.notification.channel_id` ekle.
  - `notification` + `data` ikisi birlikte gönderilmeli.
  - Receiver token platform bilgisine göre APNs/Android config ayrılabilir.
- Analytics warning kritik değil; `firebase_analytics` eklenmeyecekse ignore edilebilir.

Dosyalar:

- `android/app/src/main/AndroidManifest.xml`
- `lib/core/services/fcm_initializer.dart`
- `supabase/functions/send-message-notification/index.ts`

Doğrulama:

- Android app background/terminated iken mesaj bildirimi sistem tray'de görünür.
- Bildirime basınca chat detail açılır.
- Foreground iken local notification veya in-app davranış ürün kuralına uygun çalışır.

### 4.2 Yeni Teklif Bildirimleri Gelmiyor

Kullanıcı hatası:

- Yeni teklif bildirimleri gelmiyor.

Plan:

- Repo'da `supabase/functions/send-offer-notification` yok. Docs'ta var ama fonksiyon implementasyonu eksik görünüyor.
- Backend ekle:
  - `supabase/functions/send-offer-notification/index.ts`
  - Yeni teklif oluşturulduğunda müşteri profilini bul.
  - `notifications` tablosuna in-app kayıt ekle.
  - Customer `notification_tokens` kayıtlarına FCM gönder.
  - Payload:
    - `type=offer_created`
    - `job_id`
    - `offer_id`
    - route için yeterli data
- DB trigger ekle:
  - `offers` insert sonrası edge function çağrısı.
  - Alternatif: teklif create repository submit sonrası client edge function invoke; güvenilirlik için DB trigger tercih edilmeli.
- `lib/core/router/notification_router.dart`
  - `offer_created` payload'ı job/offer detail route'una map edilmeli.
- `lib/features/notifications/domain/notification_type.dart`
  - Type enum/string desteği varsa ekle.

Dosyalar:

- Yeni: `supabase/functions/send-offer-notification/index.ts`
- Yeni migration: `supabase/migrations/*_offer_notification_trigger.sql`
- `lib/core/router/notification_router.dart`
- `lib/features/notifications/domain/notification_type.dart`
- `docs/07-edge-functions.md` gerekirse güncelle.

Doğrulama:

- Provider teklif verince müşteri app background'da push alır.
- In-app bildirim listesinde kayıt görünür.
- Bildirime basınca ilgili talep/teklif ekranı açılır.

---

## Faz 5 - Profil Ekranı Stabilizasyon ve Tasarım

### 5.1 Android Profil Crash

Kullanıcı hatası:

- Android profil sayfasına gidince crash verdi (`BoxConstraints infinity` benzeri hata).

Plan:

- Tam stack trace ile kesin widget bulunacak.
- Şüpheli alanlar:
  - `lib/features/profile/presentation/widgets/profile_tab_shared_shell.dart`
  - `HeroBase` içinde `Positioned.fill(top: top)` + `Column(mainAxisSize: min)` kombinasyonu.
  - `CustomerHero` benzer layout.
  - `StatsRow`, `ProfileSection`, `InfoRow`, `MenuRow` içindeki `Row/Expanded` kullanımları.
  - `AppCachedImage` unbounded parent içinde kalıyorsa avatar/portfolio alanları.
- Fix yaklaşımı:
  - Hero yüksekliğini sabit `SizedBox(height: ...)` ile sınırla.
  - `Positioned.fill` yerine `Positioned(left/right/top/bottom)` veya `SizedBox` içinde `Align` kullan.
  - Row içindeki uzun trailing text'leri `Flexible` ile sınırla.
  - Portfolio/gallery yatay listelerinde sabit height/width ver.

Dosyalar:

- `lib/features/profile/presentation/widgets/profile_tab_shared_shell.dart`
- `lib/features/profile/presentation/widgets/profile_tab_customer_body.dart`
- `lib/features/profile/presentation/widgets/profile_tab_provider_body.dart`
- `lib/features/profile/presentation/widgets/profile_tab_stats.dart`
- `lib/features/profile/presentation/widgets/profile_tab_section.dart`
- Test: profil widget smoke tests, küçük ekran pump.

Doğrulama:

- Android profil tab crash vermez.
- Küçük ekran ve büyük fontta overflow/crash yok.

### 5.2 Profil Sayfası Tasarım İyileştirmesi

Kullanıcı hatası:

- Profil sayfası tasarımı çok kötü.

Plan:

- Tasarımı operasyonel, sade ve taranabilir yap:
  - Hero alanını küçült, gereksiz gradient ağırlığını azalt.
  - Ana aksiyonlar üstte: Profili Düzenle, Bildirimler, Çıkış.
  - Stats kartlarını tek satır, sabit ölçülü ve taşmayan hale getir.
  - Customer:
    - Taleplerim
    - Favorilerim
    - Ödemelerim
    - SRV Cüzdanım
  - Provider:
    - Müsaitlik
    - Başvuru/onay durumu
    - Hizmet bölgesi ve kategori
    - Finansal bilgiler
    - Portfolyo
  - Kart içinde kart kullanılmayacak; mevcut `ProfileSection`'lar sade list section olmalı.
- Mevcut tema renkleri kullanılacak, yeni ağır palet eklenmeyecek.

Dosyalar:

- `lib/features/profile/presentation/widgets/profile_tab_shared_shell.dart`
- `lib/features/profile/presentation/widgets/profile_tab_customer_body.dart`
- `lib/features/profile/presentation/widgets/profile_tab_provider_body.dart`
- `lib/features/profile/presentation/widgets/profile_tab_buttons.dart`
- `lib/features/profile/presentation/widgets/profile_tab_section.dart`

Doğrulama:

- Android/iOS profil ekranları görsel olarak tutarlı.
- Text overflow yok.
- Profil düzenle, favoriler, bildirim ayarı gibi temel aksiyonlar erişilebilir.

---

## Faz 6 - Müşteri Ana Sayfası ve Canlı Takip Ürün Kararı

### 6.1 Yakınındakiler iOS'ta Yan Yana Sıralanmalı

Kullanıcı hatası:

- Müşteri > Yakınındakiler iOS'ta alt alta sıralanmış. Yan yana sıralanmalı.

Plan:

- `lib/features/catalog/presentation/screens/customer_home_screen.dart`
  - `_NearbyProviders` içindeki `Column` yapısını yatay listeye çevir.
  - `SizedBox(height: ...)` içinde `ListView.separated(scrollDirection: Axis.horizontal)`.
  - Kart genişliği responsive:
    - küçük cihaz: `min(screenWidth * 0.72, 280)`
    - tablet: `280`
  - Liste başında/sonunda padding.
- `lib/features/catalog/presentation/widgets/home_service_card.dart`
  - Kartın sabit height içinde taşmaması için text maxLines/overflow kontrolü.

Dosyalar:

- `lib/features/catalog/presentation/screens/customer_home_screen.dart`
- `lib/features/catalog/presentation/widgets/home_service_card.dart`
- Test: `test/features/catalog/presentation/screens/provider_home_screen_test.dart` benzeri home widget testi eklenebilir.

Doğrulama:

- iOS ve Android'de Yakınındakiler yatay scroll olur.
- 1 provider varsa düzgün tek kart görünür.
- Boş state korunur.

### 6.2 Randevu Detayında Canlı Takip Devre Dışı

Kullanıcı kararı:

- Canlı takip kısmını şimdilik kaldıralım/devre dışı bırakalım. Randevu detay sayfasında.

Plan:

- `lib/features/appointments/presentation/screens/appointment_detail_screen.dart`
  - `_buildTrackingButton` çağrısını kapat.
  - Acil iş olsa bile canlı takip butonu görünmeyecek.
  - `Yola Çıktım` aksiyonu kalacak mı? Ürün kararı: sadece canlı takip kaldırılacaksa status aksiyonu kalabilir; route'a giden buton kaldırılır.
- `lib/core/router/routes_emergency.dart`
  - Route tamamen silinmeyecekse hidden kalabilir. Deep link gelirse güvenli fallback gösterilebilir.
- `lib/core/constants/route_paths.dart`
  - `emergencyLiveTracking` constant kalabilir; kullanılmayan route cleanup sonraki faz.
- Test:
  - Appointment detail urgent job için canlı takip butonu görünmez.

Dosyalar:

- `lib/features/appointments/presentation/screens/appointment_detail_screen.dart`
- `test/features/appointments/presentation/screens/appointment_detail_screen_test.dart`

Doğrulama:

- Randevu detayında canlı takip butonu yok.
- Provider iş durumunu yine ilerletebilir.
- Deep link/notification eski canlı takip route'u crash üretmez.

---

## Faz 7 - Test ve Release Kontrolü

### Otomatik Testler

Her faz sonunda:

```bash
flutter analyze
flutter test
```

Admin değişiklikleri sonrası:

```bash
cd admin-web
npm run lint
npm run typecheck
npm run build
```

Migration/Edge Function sonrası:

```bash
supabase db push
supabase functions deploy send-message-notification
supabase functions deploy send-offer-notification
supabase functions deploy send-notification
```

### Manuel Regresyon

- iOS temiz kurulum:
  - App açılışında bildirim izni istememeli.
  - Profil setup GPS dönüşü doğru olmalı.
- Android:
  - Profil tab crash vermemeli.
  - Mesaj push notification sistem tray'de görünmeli.
- Admin:
  - Provider belgeleri dosya linkiyle görünmeli.
  - Provider onayında Android cihaza bildirim gitmeli.
- Customer:
  - Acil talep sonrası Taleplerim anında güncellenmeli.
  - Yakınındakiler yatay görünmeli.
- Provider:
  - Talepler ekranı DB hatası vermemeli.
  - Hizmet bölgesi tüm il/ilçe datasını sunmalı.
- Randevu:
  - Canlı takip butonu görünmemeli.

## Önerilen Uygulama Sırası

1. Faz 0 log/reprodüksiyon.
2. Faz 1.2 GPS route ve Faz 1.4 IBAN.
3. Faz 2.1 admin belgeleri.
4. Faz 3.1 provider talepleri ve Faz 3.2 acil talep refresh.
5. Faz 5.1 crash fix.
6. Faz 4 bildirimler.
7. Faz 1.3 Türkiye il/ilçe seed.
8. Faz 5.2 profil tasarım ve Faz 6 UI/ürün kararları.

## Riskler

- Türkiye il/ilçe seed'i büyük migration yaratacak; slug ve duplicate yönetimi dikkatli yapılmalı.
- Push notification fixleri hem Edge Function hem Android/iOS native config gerektirir; sadece client değişikliği yeterli olmayabilir.
- Provider talepleri RPC fix'i RLS ve security definer içerirse güvenlik testleri şart.
- Profil tasarım değişikliği crash'i çözerken mevcut provider/customer bilgi görünürlüğünü düşürmemeli.
