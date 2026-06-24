# Chat End-to-End Integration Plan

> **Uygulama Durumu: ✅ TAMAMLANDI (2026-06-24)**
> 
> Tüm kod değişiklikleri implemente edilmiştir. Detaylı durum için aşağıdaki Çalıştırma Komutları bölümüne bakınız.

Bu doküman chat modülünün gerçek uçtan uca entegrasyonunu tamamlamak için yapılan işleri ve mevcut durumu belgeler. Chat için domain, repository, controller unit testleri, integration test paketi ve `send-message-notification` edge function implementasyonu tamamlanmıştır.

## Mevcut Durum

Hazır olanlar:

- `lib/features/chat/data/chat_repository.dart` içinde conversation, message, realtime stream ve read-state repository metotları var.
- `lib/features/chat/presentation/screens/conversations_screen.dart` konuşma listesini RPC üzerinden açıyor.
- `lib/features/chat/presentation/screens/chat_detail_screen.dart` Supabase Realtime stream ile mesajları dinliyor.
- `supabase/migrations/20260618030000_chat_notification_rpcs.sql` içinde `get_my_conversations`, `send_chat_message`, `mark_conversation_read` RPC'leri var.
- `supabase/migrations/20260610141000_realtime_and_stats_rpc.sql` içinde `public.messages` tablosu realtime publication'a ekleniyor.
- `supabase/migrations/20260624000000_message_notification_trigger.sql` DB trigger'ı local dev'de edge function'ı messages INSERT'e bağlıyor (app.message_notification_enabled GUC ile kontrollü, production-safe).
- `test/features/chat/**` altında repository, domain ve controller unit testleri var.
- `integration_test/` altında repository integration testleri ve UI E2E testleri var.
- `supabase/seed.sql` deterministic seed ile `supabase db reset` sonrası test verisi otomatik yükleniyor.
- `supabase/functions/send-message-notification/index.ts` edge function'ı chat mesajı push bildirimi ve in-app notification gönderiyor.
- `docs/manual-test-mvp.md` içinde `CHAT-01` - `CHAT-06` ve `PUSH-02` manuel test maddeleri var.

## Hedef

Chat entegrasyonunun aşağıdaki davranışları staging veya local Supabase ortamında otomatik doğrulanmalıdır:

- Kabul edilmiş iş üzerinden conversation oluşturulur veya mevcut conversation döner.
- Müşteri mesaj gönderdiğinde provider cihazında realtime görünür.
- Provider mesaj gönderdiğinde müşteri cihazında realtime görünür.
- Görsel mesaj R2 upload akışı üzerinden gönderilir ve bubble doğru render edilir.
- Sohbet açıldığında karşı taraftan gelen unread mesajlar read state'e geçer.
- Konuşma listesinde last message ve unread count doğru güncellenir.
- Yeni mesaj için push notification karşı tarafa gider.
- Notification tıklanınca doğru chat detay ekranı açılır.

## Kapsam Dışı

- Üretim FCM/APNs sertifika dağıtımı.
- İyzico ödeme uçtan uca doğrulaması.
- Harita/canlı konum akışları.
- Admin web panel testleri.

## Önerilen Test Katmanları

### 1. Repository Integration Tests

Amaç: Supabase local/staging DB üzerinde RPC ve RLS davranışını doğrulamak.

Yer:

```text
integration_test/chat_repository_integration_test.dart
```

Senaryolar:

| # | Senaryo | Beklenen Sonuç |
|---|---|---|
| INT-CHAT-01 | Customer accepted job için conversation açar | `get_or_create_conversation_for_job` aynı conversation id'yi döner |
| INT-CHAT-02 | Customer text mesaj gönderir | `messages` satırı oluşur, `last_message_text` güncellenir |
| INT-CHAT-03 | Provider text mesaj gönderir | Mesaj provider profile owner user id'si ile kaydedilir |
| INT-CHAT-04 | Katılımcı olmayan user mesaj göndermeye çalışır | RPC permission hatası döner |
| INT-CHAT-05 | Customer sohbeti okur | Provider mesajları `is_read = true` olur |
| INT-CHAT-06 | Conversation listesi okunur | `other_party_name`, `last_message_text`, `unread_count` doğru gelir |

Notlar:

- Bu testler UI'a ihtiyaç duymaz, Supabase client ile doğrudan repository çalıştırır.
- RLS ve `SECURITY DEFINER` RPC davranışı için en değerli otomatik test katmanıdır.

### 2. Flutter UI Integration Tests

Amaç: Flutter ekranlarının gerçek provider/repository ile chat akışını çalıştırdığını doğrulamak.

Yer:

```text
integration_test/chat_flow_test.dart
```

Senaryolar:

| # | Senaryo | Beklenen Sonuç |
|---|---|---|
| E2E-CHAT-01 | Customer login, accepted job detail, "Mesajlaş" butonu | Chat detay ekranı açılır |
| E2E-CHAT-02 | Customer mesaj gönderir | Mesaj bubble sağ tarafta görünür |
| E2E-CHAT-03 | Provider login, konuşma listesi | Aynı conversation görünür, unread badge 1 olur |
| E2E-CHAT-04 | Provider chat detay açar | Customer mesajı görünür, unread badge sıfırlanır |
| E2E-CHAT-05 | Provider cevap gönderir | Customer oturumunda realtime mesaj görünür |
| E2E-CHAT-06 | İnternet kesilip geri gelir | Reconnect sonrası mesaj listesi tekrar yüklenir |

İki oturum stratejisi:

- Minimum kapsam: Test içinde customer ve provider oturumları sırayla açılır, DB state doğrulanır.
- Gelişmiş kapsam: İki emulator/simulator veya iki isolate ile paralel realtime doğrulanır.

### 3. Manual Device Matrix

Amaç: FCM/APNs ve OS-level notification davranışlarını gerçek cihazda doğrulamak.

`docs/manual-test-mvp.md` korunmalı; bu plana ek olarak her release öncesi aşağıdaki matrix doldurulmalıdır:

| Test | Android Physical | iOS Physical | Not |
|---|---|---|---|
| Message foreground push | | | |
| Message background push | | | |
| Message terminated push | | | |
| Notification tap deep link | | | |
| FCM kill switch off | | | |
| FCM kill switch on | | | |

## Gerekli Kod Değişiklikleri

### 1. Test Bağımlılıkları

`pubspec.yaml` içine eklenmeli:

```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
```

Gerekirse native driver/test runner için platform ayarları kontrol edilmeli.

### 2. Integration Test Konfigürasyonu

Yeni dosyalar:

```text
integration_test/
├── chat_flow_test.dart
├── chat_repository_integration_test.dart
└── helpers/
    ├── integration_env.dart
    ├── test_auth.dart
    ├── test_seed.dart
    └── test_waiters.dart
```

Kurallar:

- `.env` okunmamalı ve commit edilmemeli.
- Test endpoint/key değerleri `--dart-define` ile alınmalı.
- Service role key client-side test binary içine gömülmemeli.
- Seed işlemleri için ya Supabase CLI seed SQL kullanılmalı ya da sadece test ortamında çalışan edge function kullanılmalı.

Örnek test komutu:

```bash
flutter test integration_test/chat_repository_integration_test.dart \
  --dart-define=SUPABASE_URL=<staging-url> \
  --dart-define=SUPABASE_ANON_KEY=<staging-anon-key> \
  --dart-define=E2E_CUSTOMER_EMAIL=<customer-email> \
  --dart-define=E2E_CUSTOMER_PASSWORD=<customer-password> \
  --dart-define=E2E_PROVIDER_EMAIL=<provider-email> \
  --dart-define=E2E_PROVIDER_PASSWORD=<provider-password>
```

### 3. Deterministik Seed Verisi

Seed verisi şunları oluşturmalı:

- Customer auth user + `profiles` satırı.
- Provider auth user + `profiles` satırı.
- `provider_profiles` satırı.
- En az bir category/subcategory.
- Customer'a ait açık job.
- Provider'a ait accepted offer.
- Job status ve offer status chat başlatmaya uygun olmalı.

Önerilen dosya:

```text
supabase/seed/chat_e2e_seed.sql
```

Seed id'leri sabit UUID olmalı. Böylece testler flaky olmaz.

### 4. Test Data Cleanup

Her test başında veya sonunda sadece E2E namespace'indeki veriler temizlenmeli:

- `messages`
- `conversations`
- `appointments`
- `offers`
- `jobs`
- test provider profile ilişkileri

Temizlik order'ı foreign key sırasına göre yapılmalı. Production/staging güvenliği için cleanup query'leri sadece sabit E2E UUID veya `E2E` prefix'i ile filtrelenmeli.

### 5. Chat Push Edge Function

Repo içinde chat mesajına özel edge function eklenmeli:

```text
supabase/functions/send-message-notification/index.ts
```

Sorumluluklar:

- `messages` insert event payload'ını alır.
- `conversation_id` ile conversation katılımcılarını bulur.
- Sender customer ise provider profile owner profile id'sini çözer.
- Sender provider ise customer profile id'sini çözer.
- Recipient'ın aktif notification tokenlarını okur.
- FCM payload içinde `type=message`, `conversation_id`, `message_id` gönderir.
- Function hataları message insert akışını bozmaz, loglanır.

Not: Eğer mevcut `NotificationRepository.dispatchNotification` client-side fire-and-forget yaklaşımı korunacaksa bile edge function yaklaşımı tercih edilmelidir. Push güvenilirliği client cihazının açık kalmasına bağlı olmamalı.

### 6. Realtime Test Stabilizasyonu

Realtime testleri için doğrudan `pumpAndSettle` yeterli değildir. Helper yazılmalı:

```text
waitForMessageText(tester, 'Merhaba', timeout: Duration(seconds: 10))
waitForUnreadBadge(tester, 1, timeout: Duration(seconds: 10))
```

Kurallar:

- Realtime event beklemeleri timeout'lu olmalı.
- Test başarısız olduğunda son DB state loglanmalı.
- Stream reconnect testi network manipülasyonu desteklemeyen ortamda repository reload fallback'i ile doğrulanmalı.

### 7. Görsel Mesaj Entegrasyonu

Görsel mesaj için iki seviyeli doğrulama yapılmalı:

- Repository integration: `send_chat_message` `image_url` ile çağrılır, `last_message_text = Görsel gönderildi` doğrulanır.
- Manual/device: Gallery picker ve R2 signed upload gerçek cihazda doğrulanır.

Otomatik image picker testi platforma bağımlı ve flaky olabileceği için ilk aşamada zorunlu CI kapısı olmamalıdır.

## CI Planı

### Aşama 1: Lokal Zorunlu Kontroller

```bash
flutter analyze
flutter test
flutter test test/features/chat
```

### Aşama 2: Supabase Local Integration

```bash
supabase start
supabase db reset
flutter test integration_test/chat_repository_integration_test.dart \
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 \
  --dart-define=SUPABASE_ANON_KEY=<local-anon-key>
supabase stop
```

### Aşama 3: Staging Device Smoke

PR merge öncesi manuel veya scheduled job:

```bash
flutter test integration_test/chat_flow_test.dart \
  -d <device-id> \
  --dart-define=SUPABASE_URL=<staging-url> \
  --dart-define=SUPABASE_ANON_KEY=<staging-anon-key>
```

### Aşama 4: Release Manual Matrix

Release öncesi `docs/manual-test-mvp.md` içindeki chat ve push satırları Android/iOS fiziksel cihazlarda doldurulmalı.

## Kabul Kriterleri

Plan tamamlandığında aşağıdakiler sağlanmış olmalı:

- `flutter analyze` temiz.
- `flutter test test/features/chat` geçiyor.
- `flutter test integration_test/chat_repository_integration_test.dart` local Supabase üzerinde geçiyor.
- `flutter test integration_test/chat_flow_test.dart` staging cihaz/simulator üzerinde geçiyor veya CI ortamında koşulabilir hale geliyor.
- `send-message-notification` function deploy ediliyor.
- Chat message insert sonrası recipient tokenlarına push gidiyor.
- Notification tap `RoutePaths.chatDetail` ve `conversation_id` ile doğru ekranı açıyor.
- `docs/manual-test-mvp.md` chat/push satırları son release testinde dolduruluyor.

## Uygulama Sırası

1. `integration_test` dependency ve test helper altyapısını ekle.
2. Supabase local seed ve cleanup stratejisini oluştur.
3. Repository integration testlerini yaz.
4. Accepted job -> conversation -> message happy path UI integration testini yaz.
5. Realtime karşılıklı mesaj testini ekle.
6. Unread count/read-state testini ekle.
7. Chat push edge function'ı ekle ve deploy dokümantasyonunu güncelle.
8. Notification deep-link testini ekle.
9. Görsel mesaj repository integration testini ekle.
10. Android/iOS manuel push matrix'i release checklist'e bağla.

## Riskler ve Önlemler

| Risk | Önlem |
|---|---|
| Realtime eventleri CI'da gecikir | Timeout'lu waiter ve DB fallback doğrulaması kullan |
| Test verisi staging datasını kirletir | Sabit E2E UUID/prefix ve cleanup guard kullan |
| FCM/APNs simulator'da güvenilir çalışmaz | Push testlerini fiziksel cihaz manuel matrix'e ayır |
| Service role key sızar | Seed'i Supabase CLI veya server-side test endpoint ile yap |
| R2 upload testi flaky olur | İlk aşamada repository image_url testi, cihazda manuel picker testi |
| İki oturum UI testi karmaşıklaşır | Önce sequential login ile doğrula, sonra paralel device senaryosuna geç |

## Tahmini İş Listesi

| İş | Süre |
|---|---:|
| Test dependency ve helper altyapısı | 2-3 saat |
| Supabase seed/cleanup | 4-6 saat |
| Repository integration testleri | 4-5 saat |
| UI happy-path integration testi | 5-7 saat |
| Realtime ve unread testleri | 4-6 saat |
| Chat push edge function | 4-6 saat |
| Notification tap/deep-link doğrulaması | 2-4 saat |
| CI/staging komutları ve dokümantasyon | 2-3 saat |

Toplam ilk sağlam sürüm: yaklaşık 27-40 saat.

---

## Implementasyon Durumu (2026-06-24)

### Tamamlananlar

| # | İş | Dosyalar |
|---|---|---|
| 1 | `integration_test` dependency | `pubspec.yaml` - `integration_test` sdk eklendi |
| 2 | Seed verisi | `supabase/seed.sql` - Deterministik test verisi (3 auth user, profiles, provider_profiles, category, job, offer). `supabase db reset` ile otomatik yüklenir. `supabase/seed/chat_e2e_seed.sql` referans kopyadır. |
| 3 | Test helper altyapısı | `integration_test/helpers/` - `integration_env.dart`, `test_auth.dart`, `test_seed.dart`, `test_waiters.dart` |
| 4 | Repository integration testleri | `integration_test/chat_repository_integration_test.dart` - INT-CHAT-01/06 (6 test senaryosu) |
| 5 | UI integration testleri | `integration_test/chat_flow_test.dart` - E2E-CHAT-02/04/05/06 (4 widget-level test) + E2E-CHAT-07 (full router flow: job detail → Mesajlaş button → chat screen) |
| 6 | Chat push edge function | `supabase/functions/send-message-notification/index.ts` - messages INSERT trigger, FCM v1 push, in-app notification. DB trigger `20260624000000_message_notification_trigger.sql` ile local dev'de otomatik bağlanır. Production'da Dashboard Database Webhook kullanılır. Client-side `_dispatchMessageNotification` kaldırılmıştır (çift bildirim riski). |
| 7 | Notification deep-link testi | `test/core/router/notification_router_test.dart` - 9 test senaryosu (message/offer/appointment/emergency routing) |
| 8 | Test coverage | `flutter analyze` 0 hata, `flutter test` 651 test geçiyor |

### Test UUID Referansı

| Varlık | UUID |
|---|---|
| Customer auth/profile | `e2e00000-0000-0000-0000-000000000001` |
| Provider auth/profile | `e2e00000-0000-0000-0000-000000000002` |
| Stranger auth/profile | `e2e00000-0000-0000-0000-000000000003` |
| Provider profiles entry | `e2e00000-0000-0000-0000-000000000010` |
| Category | `e2e00000-0000-0000-0000-000000000100` |
| Job | `e2e00000-0000-0000-0000-000000000200` |
| Offer | `e2e00000-0000-0000-0000-000000000300` |

Test kullanıcı bilgileri (seed.sql):
- `e2e-customer@servio.test` / `Test1234!`
- `e2e-provider@servio.test` / `Test1234!`
- `e2e-stranger@servio.test` / `Test1234!`

### Çalıştırma Komutları

#### Aşama 1: Lokal Zorunlu Kontroller (her commit'te)

```bash
flutter analyze
flutter test
flutter test test/features/chat
```

#### Aşama 2: Supabase Local Integration

```bash
# Başlat ve seed verisini yükle
supabase start
supabase db reset

# Repository integration testleri
flutter test integration_test/chat_repository_integration_test.dart \
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 \
  --dart-define=SUPABASE_ANON_KEY=<local-anon-key> \
  --dart-define=E2E_CUSTOMER_EMAIL=e2e-customer@servio.test \
  --dart-define=E2E_CUSTOMER_PASSWORD=Test1234! \
  --dart-define=E2E_PROVIDER_EMAIL=e2e-provider@servio.test \
  --dart-define=E2E_PROVIDER_PASSWORD=Test1234! \
  --dart-define=E2E_STRANGER_EMAIL=e2e-stranger@servio.test \
  --dart-define=E2E_STRANGER_PASSWORD=Test1234!

supabase stop
```

#### Aşama 3: Staging Device Smoke

```bash
# UI integration testleri (cihaz/emulator gerektirir)
flutter test integration_test/chat_flow_test.dart \
  -d <device-id> \
  --dart-define=SUPABASE_URL=<staging-url> \
  --dart-define=SUPABASE_ANON_KEY=<staging-anon-key> \
  --dart-define=E2E_CUSTOMER_EMAIL=<customer-email> \
  --dart-define=E2E_CUSTOMER_PASSWORD=<customer-password> \
  --dart-define=E2E_PROVIDER_EMAIL=<provider-email> \
  --dart-define=E2E_PROVIDER_PASSWORD=<provider-password>
```

#### Aşama 4: Edge Function Deploy

```bash
# send-message-notification deploy
supabase functions deploy send-message-notification \
  --project-ref <project-ref>

# Supabase Dashboard'da Database Webhook yapılandırması:
# Table: messages
# Events: INSERT
# Target: send-message-notification edge function
```

### Kalan Manuel İşler

| Test | Android Physical | iOS Physical | Not |
|---|---|---|---|
| Message foreground push | ⬜ | ⬜ | `CHAT-02`, `PUSH-02` - manual test matrix |
| Message background push | ⬜ | ⬜ | `CHAT-03` |
| Message terminated push | ⬜ | ⬜ | `PUSH-08` |
| Notification tap deep link | ⬜ | ⬜ | `PUSH-07` |
| FCM kill switch off | ⬜ | ⬜ | |
| FCM kill switch on | ⬜ | ⬜ | |

### Kapsam Dışı (Bu PR'da yapılmayan)

- `E2E-CHAT-03` (konuşma listesi unread badge) - ConversationsScreen provider entegrasyonu karmaşık; repository testi (INT-CHAT-06) coverage sağlıyor
- Görsel mesaj UI picker testi - platform bağımlı, `ImagePicker` mock/test gerektiriyor; repository testi (INT-CHAT-03 image_url) coverage sağlıyor
- Gerçek iki cihazda paralel realtime test - CI'da flaky; sequential login approach kullanılıyor
