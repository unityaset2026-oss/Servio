# App Improvements Integration Plan

Branch: `refactor/app-improvements`

Bu doküman, genel uygulama düzenleme maddelerini modül yakınlığına göre fazlara ayırır. Amaç, her fazın bağımsız doğrulanabilmesi ve riskli veri/akış değişikliklerinin kontrollü ilerlemesidir.

## Kesinleşen Ürün Kararları

- Kurumsal profil uygulamanın her yerinden kaldırılacak: UI, route, onboarding/profile setup, profile edit/tab yüzeyleri, kullanılmayan domain/data bağlantıları ve test yüzeyleri temizlenecek.
- Mesaj silme soft delete olarak uygulanacak; mesaj kaydı korunacak, kullanıcıya silinmiş mesaj placeholder'ı gösterilecek.
- Reddedilen hizmet veren başvurularında kullanıcı yeniden başvuru akışına alınmayacak; ret nedeni/admin notu gösterilecek ve destekle iletişime geçmesi istenecek.
- Müşteri ana sayfasındaki `Yakınındakiler` bölümü yakındaki hizmet verenleri gösterecek.
- Aynı hizmet veren aynı talebe yalnızca kendi teklifini iptal ettiyse yeniden teklif verebilir. `rejected` dahil diğer durumlarda tekrar teklif engellenecek.

## Faz 0 - Ön Hazırlık ve Mevcut Durum Denetimi

### Kapsam

- İlgili Flutter ve admin-web akışlarının mevcut davranışını netleştir.
- Supabase şema, RPC, RLS ve Edge Function gereksinimlerini değişiklik başlamadan doğrula.
- `pubspec.lock` dosyasındaki mevcut değişikliğin kaynağını kontrol et; ilgisizse bu çalışma kapsamına dahil etme.

### İncelenecek alanlar

- Flutter:
  - `lib/features/chat/**`
  - `lib/features/offers/**`
  - `lib/features/jobs/**`
  - `lib/features/emergency/**`
  - `lib/features/catalog/**`
  - `lib/features/profile/**`
  - `lib/features/auth/**`
- Admin:
  - `admin-web/src/app/admin/categories/**`
  - `admin-web/src/actions/category-actions.ts`
- Backend:
  - `supabase/migrations/**`
  - `supabase/functions/create-provider-document/index.ts`
  - Acil çağrı, teklif, chat ve provider document RPC/policy tanımları.

### Çıktı

- Hangi maddelerin yalnızca client değişikliği, hangilerinin migration/RPC/RLS gerektirdiği netleşmiş olur.
- Sonraki fazlarda gerekli migration listesi çıkar.

### Doğrulama

- `flutter analyze`
- `flutter test`
- Admin değişiklikleri başladığında ayrıca `npm run lint` ve varsa admin test komutları.

## Faz 1 - Kimlik, Profil Tipi ve Başvuru Akışları

### Kapsam

- Profil türünü ikiye düşür: yalnızca `Hizmet Veren` ve `Bireysel`.
- Kurumsal profili uygulama yüzeyinden tamamen kaldır.
- Giriş sayfasındaki `Hizmet Alan` / `Hizmet Veren` tablarını kaldır.
- Başvuru reddedilme akışını netleştir.
- Belge ekleme sorununu çöz.

### İlgili maddeler

- [ ] Profil Türü ikiye düşürülecek. Sadece “Hizmet Veren” ve “Bireysel” olmalı. Kurumsal profili tamamen kaldırılacak uygulamadan
- [ ] Giriş sayfasında Hizmet alan ve Hizmet Veren tabları var. Onları kaldırıcaz.
- [ ] Başvuru reddedilme akışını netleştir.
- [ ] Belge ekleme kısmı sorunlu. bunu çöz.

### Uygulama planı

1. Auth login rol seçimini kaldır:
   - `lib/features/auth/presentation/screens/login_screen.dart` içinden `AuthSegmentedTabs<UserRole>` kullanımını kaldır.
   - `LoginHintCard(isProvider: ...)` rol bağımlılığını gözden geçir; gerekirse genel giriş yardım metnine çevir.
   - `AuthController.signInWithEmail`, `requestPhoneOtp`, `verifyPhoneOtp`, `signInWithOAuth` çağrılarında seçili role bağımlı davranış var mı doğrula. Login sonrası gerçek rol profil/session üzerinden belirlenmeli.
   - `AuthController.selectedRole` kayıt ve onboarding dışında gerekiyorsa korunur; giriş ekranı bu state'i değiştirmez.

2. Profil tipi seçiminden kurumsalı kaldır:
   - `ProfileSetupSelectScreen` içinde `Kurumsal Kullanıcı` kartını kaldır.
   - `AccountType` enum değerlerinden `corporate` kullanımını aşamalı temizle veya sadece backward-compatible internal değer olarak bırakma kararını ver.
   - `CustomerHomeScreen` gibi `customerType == 'corporate'` gösterimlerini `Bireysel` olacak şekilde sadeleştir.
   - `corporate_profile_screen.dart`, `customer_setup_corporate_step.dart`, `profile_tab_corporate_body.dart`, `profile_edit_corporate.dart` gibi kurumsal UI entry point'lerini routing ve navigation yüzeyinden kaldır.
   - `routes_profile.dart`, `route_paths.dart`, profile tabları ve edit ekranındaki kurumsal linkleri temizle.

3. Kurumsal profil kalıntılarını temizle:
   - Kurumsal profile ait UI, route, onboarding/profile setup, profile edit/tab bağlantıları kaldırılır.
   - `corporate_profile_screen.dart`, `customer_setup_corporate_step.dart`, `profile_tab_corporate_body.dart`, `profile_edit_corporate.dart` ve bunların testleri kaldırılır veya bireysel akışa uyarlanır.
   - `CorporateProfile`, `CorporateProfileDraft`, `SupabaseCorporateProfileRepository` ve repository interface metotları kullanılmıyorsa kaldırılır.
   - `customer_type` için yeni kayıt akışında yalnızca `individual` yazılır.
   - DB tarafında geçmiş kurumsal veriler için migration stratejisi belirlenir: mümkünse kurumsal tablo/ilişkiler kaldırılır; üretim verisi etkisi varsa önce read/write yüzeyi kapatılır, sonra ayrı migration ile temizlenir.

4. Başvuru reddedilme akışını netleştir:
   - `ProviderApplicationStatusScreen` içinde `rejected` ve `needsRevision` ayrımını kullanıcıya net göster.
   - Rejected durumunda:
     - Admin notu varsa görünür olmalı.
     - "Başvuruyu Güncelle" butonu gösterilmemeli.
     - Kullanıcı destekle iletişime geçmeye yönlendirilmeli.
     - Hizmet veren işlemleri kapalı kalmalı.
   - Needs revision durumunda:
     - Eksik/hatalı alan ve belge bilgisi görünmeli.
     - Kullanıcı ilgili adıma yönlendirilmeli.
   - Admin panelindeki provider review status değerleriyle Flutter status enumları uyumlu olmalı.

5. Belge ekleme akışını düzelt:
   - `ProfileSetupController.uploadDocument` içinde provider id çözümleme, upload rollback ve state güncelleme davranışını test et.
   - `supabase/functions/create-provider-document/index.ts` içinde:
     - Kullanıcının sadece kendi provider profile'ına belge ekleyebildiğini koru.
     - Aynı `provider_id + document_type_id` için duplicate davranışını netleştir. Gerekiyorsa insert yerine upsert kullan.
     - Hata mesajlarını client'ta gösterilebilir hale getir.
   - `provider_documents` RLS, storage/R2 upload ve `media_files` kayıt ilişkisini doğrula.
   - Belge yükleme step'inde yükleme, başarı, hata, tekrar yükleme ve dosya tipi limitleri net UI state olarak gösterilmeli.

### Test planı

- `test/features/auth/presentation/screens/login_screen_test.dart` ekle/güncelle:
  - Login ekranında rol tabları görünmez.
  - Giriş başarılı olunca `AuthRedirector` rol/profil durumuna göre yönlendirir.
- `test/features/profile/presentation/screens/customer_profile_setup_screen_test.dart`:
  - Kurumsal seçenek görünmez.
  - Bireysel seçim müşteri setup'a gider.
- `test/features/profile/presentation/controllers/profile_setup_controller_test.dart`:
  - Belge upload success.
  - Edge Function failure durumunda R2/media rollback çağrısı.
  - Rejected/needsRevision state ayrımı.
- Manual:
  - Yeni bireysel kayıt.
  - Yeni hizmet veren başvurusu.
  - Rejected başvuru görüntüleme ve yeniden düzenleme.
  - Belge ekleme, aynı belgeyi tekrar ekleme, hatalı dosya senaryosu.

## Faz 2 - Teklif ve Talep Detay Akışları

### Kapsam

- Aynı hizmet verenin aktif teklif varken aynı talebe tekrar teklif vermesini engelle.
- Yalnızca teklif iptal edilirse yeniden teklif verilebilsin.
- Talep detay sayfasındaki teklif listesinde hizmet veren bilgisi göster.

### İlgili maddeler

- [ ] Teklif verdiğin bir talebe tekrar teklif vereme. (Sadece teklifi iptal ederse yeniden verebilsin.)
- [ ] Talep Detay sayfasında teklif kısmında hizmet veren bilgisi de yazmalı

### Uygulama planı

1. Backend kuralını ana kaynak yap:
   - `create_offer` RPC ve doğrudan `offers` insert yollarını incele.
   - Aynı `job_id + provider_id` için `pending`, `accepted`, `rejected` gibi aktif/geçmiş durumlarda yeni teklif engellenmeli.
   - Sadece `cancelled` durumundaki son teklif sonrası yeni teklif serbest olmalı.
   - Gerekiyorsa partial unique index veya RPC içinde transaction-level kontrol ekle.
   - Doğrudan client insert yapılabilen `createOffer` / `createOfferFromMap` yolları RPC'ye yönlendirilmeli veya aynı kuralı ihlal edemeyecek hale getirilmeli.

2. Client state'i kullanıcıya doğru yansıt:
   - `OfferRepository.getProviderOfferForJob` iptal edilmiş ve aktif teklif ayrımını dönecek şekilde değerlendir.
   - `OfferCreateController` ve `OfferCreateScreen` içinde:
     - Aktif teklif varsa form kapalı, mevcut teklif durumu gösterilir.
     - Teklif iptal edilmişse "Yeniden Teklif Ver" akışı açılır.
   - Kullanıcı tekrar teklif denediğinde backend hata mesajı Türkçe ve anlaşılır gösterilmeli.

3. Talep detay teklif kartlarına hizmet veren bilgisini ekle:
   - `Offer` domain modeline `providerProfile` veya minimal provider display data eklenir.
   - `OfferRepository.getOffersForJob` select sorgusu `provider_profiles` ve ilişkili `profiles` alanlarını çekmeli:
     - provider profile id
     - title
     - avg_rating / total_reviews
     - profile full_name
     - avatar_url
     - city / district
   - `OfferCard` içinde hizmet veren adı/unvanı, puan ve konum kompakt gösterilir.
   - RLS nedeniyle müşteri teklif veren provider bilgisini göremiyorsa policy veya SECURITY DEFINER RPC gerekir.

### Test planı

- `test/features/offers/data/offer_repository_test.dart`:
  - Aktif teklif varken create engellenir.
  - Cancelled teklif sonrası create serbest.
  - `getOffersForJob` provider bilgisi parse eder.
- `test/features/offers/presentation/controllers/offer_create_controller_test.dart`:
  - Aktif teklif state'i formu kapatır.
  - Cancelled state yeniden teklif akışını açar.
- `test/features/jobs/presentation/widgets/job_detail_offers_section_test.dart`:
  - Teklif kartında hizmet veren bilgisi görünür.
- Manual:
  - Provider A aynı talebe iki kez teklif vermeyi dener.
  - Provider A teklifini iptal eder ve tekrar teklif verir.
  - Müşteri talep detayında provider bilgili teklifleri görür.

## Faz 3 - İş Görünürlüğü, Acil Çağrılar, Aktif İşler ve Ana Sayfa Verileri

### Kapsam

- Acil çağrıların hizmet veren paneline düşmesini sağla.
- Aktif işler bölümünü gerçek veriye bağla.
- Aktif iş yoksa bilgilendirme göster.
- Ana sayfa verilerini mock/sabit listelerden çıkarıp DB'den getir.

### İlgili maddeler

- [ ] Acil çağrılar şu an Hizmet veren paneline düşmüyor.
- [ ] Aktif işler kısmında gerçek veriler olmalı. Eğer aktif iş yok ise gerekli bilgilendirme yazılmalı
- [ ] Ana sayfa verileri gerçek veriler olmalı. db'den gelmeliler.

### Uygulama planı

1. Provider home mock verilerini kaldır:
   - `ProviderHomeScreen` içindeki `_activeJobs`, `_nearbyRequests`, `_recentOffers` sabitlerini kaldır.
   - Riverpod provider'lar üzerinden gerçek data okunur:
     - aktif işler
     - yakındaki/uygun talepler
     - son teklifler
     - istatistikler
   - Boş state metinleri:
     - Aktif işler: `Şu anda aktif işiniz yok.`
     - Yakındaki talepler: `Uygun talep bulunmuyor.`
     - Son teklifler: `Henüz teklif vermediniz.`

2. Repository/RPC ihtiyaçlarını tanımla:
   - Provider aktif işleri için yeni repository metodu:
     - Provider'ın accepted offer üzerinden bağlı olduğu jobs.
     - Status filtreleri: `accepted`, `in_progress`, varsa `provider_en_route`, appointment ilişkili aktif durumlar.
   - Provider home istatistikleri için mevcut RPC varsa kullan, yoksa `get_provider_dashboard_stats` benzeri RPC ekle.
   - Yakındaki talepler için mevcut `JobRepository.getAvailableJobs` kullanılabilir; acil çağrı kriterleri ayrı ele alınmalı.

3. Acil çağrı görünürlüğünü düzelt:
   - `EmergencyRepository.getNearbyEmergencyJobs` ve `ProviderEmergencyJobsScreen` entegrasyonunu kontrol et.
   - Hizmet veren ana panelindeki acil banner/listenin gerçek acil işleri göstermesi sağlanır.
   - `get_nearby_emergency_jobs` RPC filtreleri:
     - provider category eşleşmesi
     - provider `emergency_service = true`
     - provider location veya profile location mevcut olmalı
     - job `is_urgent = true`
     - job status `pending`/`offered`
     - radius filtresi
   - Eğer acil işler normal `getAvailableJobs` içinde de görünmeli ise `urgentOnly` filtresi ve status/RLS uyumu kontrol edilir.

4. Customer home gerçek verileri:
   - `CustomerHomeScreen` içindeki sabit kategori/popüler hizmet/yakındaki işler blokları DB provider'larına bağlanır.
   - Kategoriler için mevcut `CatalogRepository.getCategories` kullanılmalı.
   - Popüler hizmetler için kategori veya provider aggregate gerekiyorsa yeni repository/RPC eklenir.
   - "Yakınındakiler" müşteri açısından gerçekten neyi ifade ediyor netleştirilmeli:
     - Yakındaki hizmet verenler gösterilecek.
     - `CatalogRepository.searchProviders` müşteri profilindeki şehir/ilçe ve gerekirse konuma göre kullanılacak.
     - Bölüm kartları provider adı, kategori, puan, ilçe ve favori/incele aksiyonlarını gösterecek.

5. Refresh ve cache davranışı:
   - `RefreshIndicator` artık delay yerine provider invalidation yapmalı.
   - Loading, error, empty state her section için ayrı ele alınmalı.

### Test planı

- `test/features/catalog/presentation/screens/provider_home_screen_test.dart`:
  - Gerçek provider state mockları ile aktif işler görünür.
  - Aktif iş yoksa boş state görünür.
  - Son teklifler ve yakındaki talepler boş/dolu state.
- `test/features/jobs/presentation/controllers/provider_available_jobs_controller_test.dart`:
  - Acil filtreleri ve uygun talepler state'i.
- `test/features/emergency/data/emergency_repository_test.dart`:
  - `getNearbyEmergencyJobs` parametreleri doğru RPC'ye gider.
- Integration/manual:
  - Acil talep oluştur.
  - Emergency service açık provider ile panelde görünmesini doğrula.
  - Aktif iş oluşturmak için teklif kabul et; provider home aktif işte görünür.
  - Veri yokken tüm home section boş state gösterir.

## Faz 4 - Mesaj CRUD İşlemleri

### Kapsam

- Mesajlarda CRUD işlemleri olmalı.
- Mevcut chat akışı yalnızca create/read yapıyor; update/delete eksik.

### İlgili maddeler

- [ ] Mesajlarda CRUD işlemleri olmalı

### Uygulama planı

1. CRUD kapsamını netleştir:
   - Create: mevcut `sendChatMessage`.
   - Read: mevcut `getMessages`, `streamMessages`, `markConversationRead`.
   - Update: mesaj metnini düzenleme.
   - Delete: soft delete uygulanır; hard delete yapılmaz, audit ve conversation consistency korunur.

2. Database modelini genişlet:
   - `messages` tablosuna gerekirse alanlar ekle:
     - `edited_at timestamptz`
     - `deleted_at timestamptz`
     - `deleted_by uuid`
   - Soft-deleted mesajlarda `text`/`image_url` görünürlüğü:
     - Client'ta "Bu mesaj silindi." gösterilebilir.
     - Ya da RPC response masked data döndürür.

3. RLS/RPC:
   - `update_chat_message(p_message_id, p_text)` RPC:
     - Sadece mesaj sahibi düzenleyebilir.
     - Silinmiş mesaj düzenlenemez.
     - Boş text engellenir.
   - `delete_chat_message(p_message_id)` RPC:
     - Sadece mesaj sahibi silebilir.
     - Conversation katılımcılığı doğrulanır.
   - Read sorguları deleted mesajları nasıl göstereceğini tutarlı uygulamalı.

4. Repository/controller:
   - `ChatRepository.updateMessage`
   - `ChatRepository.deleteMessage`
   - `ChatController.updateMessage`
   - `ChatController.deleteMessage`
   - Realtime stream update/delete değişikliklerini otomatik yansıtmalı.

5. UI:
   - `MessageBubble` üzerinde kendi mesajları için aksiyon menüsü:
     - Düzenle
     - Sil
   - Düzenleme için inline edit veya bottom sheet.
   - Silme için confirm dialog.
   - Edited/deleted durumları için Türkçe UI stringleri.

### Test planı

- `test/features/chat/domain/message_test.dart`:
  - `editedAt`, `deletedAt`, `deletedBy` parse.
- `test/features/chat/data/chat_repository_test.dart`:
  - update RPC parametreleri.
  - delete RPC parametreleri.
- `test/features/chat/presentation/controllers/chat_providers_test.dart`:
  - update/delete state ve hata akışı.
- Widget/manual:
  - Kendi mesajında aksiyon menüsü var.
  - Başkasının mesajında aksiyon menüsü yok.
  - Düzenlenen mesaj realtime güncellenir.
  - Silinen mesaj doğru placeholder gösterir.

## Faz 5 - Admin Panel Kategori Slug Otomasyonu

### Kapsam

- Admin panelinde kategori eklerken otomatik slug üretimi.

### İlgili madde

- [ ] Admin panelinde Kategori eklerken otomatik slug üretimi

### Uygulama planı

1. Client-side slug üretimi:
   - `admin-web/src/app/admin/categories/category-table.tsx` içinde `CategoryForm` name değişiminde slug otomatik üretir.
   - Kullanıcı slug alanına manuel müdahale ederse otomatik güncelleme durmalı.
   - Türkçe karakter dönüşümü desteklenmeli:
     - `ç -> c`, `ğ -> g`, `ı -> i`, `ö -> o`, `ş -> s`, `ü -> u`
   - Boşluk ve özel karakterler `-` ile normalize edilmeli.

2. Server-side garanti:
   - `admin-web/src/actions/category-actions.ts` içinde `createCategory` slug boş gelirse name'den üretir.
   - Slug unique değilse anlaşılır hata döndürülür.
   - İsteğe bağlı: duplicate slug için `-2`, `-3` suffix üretimi server action'da yapılabilir. Ürün kararı verilmezse unique constraint hatası kullanıcıya gösterilir.

3. Edit davranışı:
   - Mevcut kategori düzenlerken slug otomatik değişmemeli.
   - Edit formunda slug manuel düzenlenebilir kalmalı.

### Test planı

- Admin unit/component test altyapısı varsa:
  - `Ev Temizliği` -> `ev-temizligi`
  - `Klima & Kombi` -> `klima-kombi`
  - Manuel slug değiştirildikten sonra name değişince slug korunur.
- Manual:
  - Yeni kategori oluştur.
  - Slug alanının otomatik dolduğunu doğrula.
  - Aynı slug ile hata mesajını doğrula.
- `cd admin-web && npm run lint`

## Faz 6 - Entegrasyon, Regresyon ve Yayına Hazırlık

### Kapsam

- Tüm fazların birlikte davranışını doğrula.
- Generated dosyalar, migration sırası ve test kapsamını toparla.

### Uygulama planı

1. Code generation:
   - Domain model değiştiyse:
     - `dart run build_runner build --delete-conflicting-outputs`
   - Generated dosyalar commit kapsamına alınır; elle düzenlenmez.

2. Flutter kalite kontrol:
   - `flutter analyze`
   - `flutter test`
   - Riskli akışlar için gerekirse `flutter test --coverage`

3. Admin kalite kontrol:
   - `cd admin-web && npm run lint`
   - Varsa build/test:
     - `cd admin-web && npm run build`
     - `cd admin-web && npm test`

4. Supabase doğrulama:
   - Migration'lar lokal sırayla uygulanır.
   - RLS policy testleri veya manual SQL kontrolleri yapılır.
   - Edge Function değiştiyse lokal invoke veya staging deploy doğrulanır.

5. Manuel uçtan uca senaryolar:
   - Bireysel kullanıcı kayıt olur, talep oluşturur.
   - Hizmet veren başvurur, belge ekler, admin onay/red/needs revision verir.
   - Hizmet veren uygun talep ve acil çağrıyı panelde görür.
   - Hizmet veren teklif verir, aynı talebe tekrar teklif veremez.
   - Teklif iptal edilince yeniden teklif verebilir.
   - Müşteri talep detayında hizmet veren bilgili teklif görür.
   - Teklif kabul edilince provider home aktif işler gerçek veriyle güncellenir.
   - Chat mesaj gönderme, düzenleme, silme çalışır.
   - Admin kategori eklerken slug otomatik oluşur.

## Önerilen Uygulama Sırası

1. Faz 1: Kimlik/profil/başvuru/belge
2. Faz 2: Teklif ve talep detay kuralları
3. Faz 3: Home, aktif işler ve acil çağrılar
4. Faz 4: Chat CRUD
5. Faz 5: Admin kategori slug
6. Faz 6: Entegrasyon ve regresyon

Bu sırada önce kullanıcı kimliği ve profil yüzeyi sadeleşir; ardından teklif ve iş görünürlüğü gibi bu profile bağlı akışlar daha az belirsizlikle düzenlenir. Chat CRUD ve admin slug daha izole olduğu için sonraya bırakılabilir.

## Migration/RLS Risk Listesi

- Teklif tekrarını engelleme sadece client kontrolüyle bırakılmamalı; RPC veya DB constraint zorunlu.
- Mesaj update/delete için RLS/RPC şart; client doğrudan update/delete yaparsa yetki açıkları oluşabilir.
- Provider document upload Edge Function service role kullandığı için provider ownership kontrolü korunmalı.
- Acil çağrı görünürlüğünde radius/category/location filtreleri RPC içinde olmalı; client filtreleri güvenlik kuralı sayılmamalı.
- Kurumsal profil DB'den kaldırılacaksa veri migration ve foreign key etkisi ayrıca planlanmalı. İlk uygulamada uygulama yüzeyinden kaldırma daha düşük riskli adımdır.
