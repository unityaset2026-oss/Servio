# Bilingual Localization Integration Plan

Bu plan, Servio mobil uygulamasina Turkce ve Ingilizce dil destegi eklemek, kullanicinin profil sayfasindan dil tercihini degistirebilmesini saglamak ve bu tercihi kalici olarak Supabase uzerinde saklamak icin hazirlanmistir.

## Hedef

- Uygulama Turkce ve Ingilizce calisabilmeli.
- Varsayilan dil Turkce olmali.
- Kullanici profil sayfasindan dil tercihini degistirebilmeli.
- Dil tercihi `profiles` tablosunda saklanmali ve kullanici yeni cihazda oturum actiginda uygulanmali.
- Oturum acilmamis kullanicilar icin cihaz dili veya lokal cache fallback olarak kullanilmali.
- Mevcut feature-first + Clean Architecture yapisi korunmali.
- UI string'leri artik kod icinde sabit metin olarak buyumemeli; yeni string'ler localization dosyalarindan gelmeli.

## Mevcut Durum

- `lib/app.dart` icindeki `MaterialApp.router` henuz `locale`, `supportedLocales` veya `localizationsDelegates` almiyor.
- `pubspec.yaml` icinde `intl` var, ancak Flutter `gen_l10n` veya ARB tabanli localization yapisi yok.
- UI metinlerinin buyuk kismi widget dosyalarinda dogrudan Turkce string olarak duruyor.
- `Profile` domain modeli `lib/features/profile/domain/profile.dart` icinde tutuluyor ve `profiles` tablosu select kolonlari `SupabaseProfileRepository._profileColumns` uzerinden okunuyor.
- Profil tab ekranlarinda `Uygulama` bolumu mevcut; dil secimi bu bolume eklenebilir.
- `shared_preferences` ve Hive zaten projede mevcut. Dil tercihi icin Supabase ana kaynak, lokal cache hizli baslangic fallback'i olarak kullanilabilir.

## Kapsam

Dahil:

- Flutter localization altyapisi.
- `tr` ve `en` locale destegi.
- En azindan aktif kullanici yuzeylerinde gorunen UI string'lerinin ARB dosyalarina tasinmasi.
- Profil sayfasinda dil secim satiri/sheet'i.
- Dil tercihini Supabase `profiles.preferred_language` alanina kaydetme.
- Dil degisince uygulamanin yeniden baslatma gerektirmeden yeni locale ile render edilmesi.
- Repository, controller/provider ve test kapsamı.

Haric:

- Admin web paneli lokalizasyonu.
- Veritabanindaki kullanici uretimli iceriklerin cevirisi.
- Kategori/veri kataloglarinin cok dilli veri modeline tasinmasi. Bu is sonraki faz olarak planlanmali.
- Push notification metinlerinin tamamini iki dile tasima. Ilk fazda uygulama ici UI hedeflenir; notification/Edge Function metinleri ayri fazda ele alinmali.

## Dil ve Locale Kararlari

- Desteklenen diller:
  - `tr`: Turkce
  - `en`: English
- Varsayilan dil: `tr`
- Veritabaninda saklanacak degerler yalnizca `tr` ve `en` olmali.
- Flutter tarafinda locale kodu `Locale('tr')` ve `Locale('en')` olarak kullanilmali.
- Sistem dili destekleniyorsa ilk kurulumda sistem dili secilebilir; desteklenmiyorsa `tr` kullanilir.
- Kullanici profilinde tercih kaydi varsa sistem dilinin uzerine yazmali.

## Onerilen Dosya Yapisi

```text
lib/core/localization/
├── app_language.dart
├── locale_controller.dart
├── locale_providers.dart
└── l10n_extensions.dart

lib/l10n/
├── app_tr.arb
└── app_en.arb

lib/features/profile/presentation/widgets/
└── profile_language_selector.dart
```

`lib/l10n/` dosyalari Flutter `gen_l10n` tarafindan okunur. Uretilen `AppLocalizations` siniflari `flutter_gen/gen_l10n/` altindan import edilir.

## Asama 1: Flutter Localization Altyapisi

1. `pubspec.yaml` guncellenir:
   - `flutter_localizations` SDK dependency olarak eklenir.
   - `generate: true` eklenir.

2. Proje kokune `l10n.yaml` eklenir:

```yaml
arb-dir: lib/l10n
template-arb-file: app_tr.arb
output-localization-file: app_localizations.dart
nullable-getter: false
synthetic-package: true
```

3. ARB dosyalari olusturulur:
   - `lib/l10n/app_tr.arb`
   - `lib/l10n/app_en.arb`

4. `lib/app.dart` guncellenir:
   - `locale` Riverpod provider'dan okunur.
   - `supportedLocales` `AppLocalizations.supportedLocales` olur.
   - `localizationsDelegates` `AppLocalizations.localizationsDelegates` olur.
   - `localeResolutionCallback` veya controller fallback mantigi `tr` varsayilaniyla uyumlu olur.

5. Kisa extension eklenir:

```dart
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
```

Bu sayede widgetlarda `context.l10n.profileTitle` gibi kisa kullanim saglanir.

## Asama 2: Dil Domain Modeli ve Provider Tasarimi

1. `lib/core/localization/app_language.dart` eklenir:
   - `enum AppLanguage { tr, en }`
   - `Locale get locale`
   - `String get code`
   - `String get nativeName`
   - `static AppLanguage fromCode(String? code)`

2. `localeControllerProvider` eklenir:
   - Baslangicta lokal cache veya sistem dili okunur.
   - Authenticated kullanici profili yuklenince `profile.preferredLanguage` varsa state buna guncellenir.
   - Kullanici dil degistirince once state ve lokal cache guncellenir, sonra Supabase kaydi yapilir.

3. Lokal cache icin `SharedPreferences` kullanilir:
   - Key: `servio.preferred_language`
   - Sadece hizli baslangic ve guest fallback icin kullanilir.
   - Authenticated kullanicida Supabase degeri ana kaynak kabul edilir.

4. Riverpod invalidation:
   - Dil degisince `MaterialApp.router` rebuild olmali.
   - Profil cache'i `profileViewProvider(userId)` gerekiyorsa invalidate edilmeli.
   - `HiveCacheStore` icinde profile cache'i varsa `preferred_language` alani eski kalmasin diye cache yazimi guncellenmeli.

## Asama 3: Veritabani Degisikligi

Yeni migration dosyasi:

```text
supabase/migrations/<timestamp>_add_profile_preferred_language.sql
```

Onerilen SQL:

```sql
alter table public.profiles
  add column if not exists preferred_language text not null default 'tr';

alter table public.profiles
  add constraint profiles_preferred_language_check
  check (preferred_language in ('tr', 'en'));

create index if not exists idx_profiles_preferred_language
  on public.profiles(preferred_language);
```

Notlar:

- RLS policy degisikligi gerekmemeli; kullanici zaten kendi `profiles` kaydini update edebiliyorsa ayni policy bu alani da kapsar.
- Eger mevcut update policy kolon bazli kisitliyorsa `preferred_language` icin izin eklenmeli.
- `docs/01-database-schema.md` ve gerekirse `docs/02-rls-policies.md` guncellenmeli.

## Asama 4: Profile Domain ve Repository Degisiklikleri

1. `Profile` modeline alan eklenir:

```dart
@Default('tr') String preferredLanguage,
```

Alternatif olarak domain enum kullanilabilir, ancak Supabase JSON uyumu ve migration basitligi icin ilk fazda string alan yeterlidir. UI tarafinda `AppLanguage.fromCode(profile.preferredLanguage)` kullanilir.

2. Generated dosyalar yenilenir:

```bash
dart run build_runner build --delete-conflicting-outputs
```

3. `SupabaseProfileRepository._profileColumns` icine `preferred_language` eklenir.

4. `ProfileRepository` arayuzune dil guncelleme metodu eklenir:

```dart
Future<ProfileResult<Profile>> updatePreferredLanguage({
  required String userId,
  required String languageCode,
});
```

5. `SupabaseProfileRepository` implementasyonu:
   - `profiles` tablosunda sadece `preferred_language` update eder.
   - Donuste `_profileColumns` ile guncel `Profile` dondurur.
   - `ProfileResult` hata modelini korur.

6. `NotConfiguredProfileRepository` test/dummy implementasyonu guncellenir.

## Asama 5: Profil Sayfasinda Dil Secimi

1. `profile_language_selector.dart` widget'i eklenir:
   - Mevcut secili dili gosterir.
   - `MenuRow` stiliyle profil sayfasindaki `Uygulama` bolumune uyumlu olur.
   - Secim icin bottom sheet veya dialog kullanilir.
   - Secenekler:
     - `Turkce`
     - `English`

2. Musteri profilinde `ProfileSection(icon: Icons.settings_rounded, title: 'Uygulama')` altina eklenir.

3. Provider profilinde de ayni `Uygulama` veya uygun settings bolumune eklenir. Eger provider profilinde bu bolum yoksa tekrar eden layout yerine ortak `ProfileLanguageSelector` kullanilir.

4. UX davranisi:
   - Kullanici secim yapinca sheet kapanir.
   - Locale aninda degisir.
   - Kayit basarisiz olursa SnackBar ile Turkce/Ing mesaj gosterilir ve onceki dile rollback yapilir.
   - Offline durumda lokal secim korunabilir, ancak Supabase update basarisizsa kullaniciya net hata verilir.

5. UI stringleri localization dosyasindan gelmeli:
   - `language`
   - `turkish`
   - `english`
   - `languageUpdated`
   - `languageUpdateFailed`
   - `appSettings`

## Asama 6: UI String Tasima Stratejisi

Tum uygulamadaki string'leri tek PR'da tasimak riskli ve buyuk olur. Onerilen parcalama:

1. Localization altyapisi + profil dil secimi.
2. Auth ve onboarding/profile setup stringleri.
3. Customer home, provider home, catalog ve search stringleri.
4. Jobs, offers, appointments ve chat stringleri.
5. SRV points, campaigns, reviews ve notifications stringleri.
6. Emergency flow stringleri.
7. Error/validation mesajlari ve ortak widget stringleri.

Kurallar:

- Yeni UI string'i dogrudan widget icine yazilmaz.
- Var olan string tasinirken key isimleri anlamli ve feature odakli olmali.
- ARB key'leri camelCase olmali:
  - `profileTitle`
  - `profileEditButton`
  - `jobStatusCompleted`
- Parametreli metinler ARB placeholder ile yazilmali:

```json
"reviewCount": "{count, plural, =0{No reviews yet} =1{1 review} other{{count} reviews}}"
```

- Turkce dosya kaynak kabul edilmeli; Ingilizce ceviri ayni key setini birebir tasimali.

## Asama 7: Tarih, Sayi ve Para Formatlari

Mevcut kodda `intl` dogrudan widgetlarda kullaniliyor. Dil destegiyle birlikte:

- `DateFormat(..., localeCode)` kullanilacak helper eklenmeli.
- Turkce icin `tr_TR`, Ingilizce icin `en_US` kullanilabilir.
- Para birimi ilk fazda TRY kalmali; sadece format dili degismeli.
- `initializeDateFormatting` su an splash tarafinda kullaniliyor; iki locale icin dogru baslatildigi kontrol edilmeli.

Onerilen helper:

```text
lib/core/formatters/localized_formatters.dart
```

Icerik:

- `formatDate(BuildContext context, DateTime value)`
- `formatDateTime(BuildContext context, DateTime value)`
- `formatCurrency(BuildContext context, num value)`

Bu helper tum ekrana yayilmadan once yeni localization fazlarinda kademeli kullanilmali.

## Asama 8: Backend, Edge Functions ve Notification Metinleri

Ilk faz UI odakli olsa da kalici dil tercihi backend tarafinda da kullanilabilir hale gelmeli.

Sonraki fazda:

- Edge Function'lar notification gonderirken `profiles.preferred_language` okuyabilir.
- Notification title/body sablonlari `tr` ve `en` map olarak tutulabilir.
- Chat, offer, appointment, emergency notification metinleri kullanici diline gore secilebilir.
- Netgsm SMS OTP gibi regule akislarda metin degisikligi ayri urun/onay surecinden gecmeli.

## Test Stratejisi

Unit testler:

- `AppLanguage.fromCode(null)` -> `tr`
- `AppLanguage.fromCode('en')` -> `en`
- Desteklenmeyen kod -> `tr`
- `LocaleController` baslangic ve update davranisi.
- `SupabaseProfileRepository.updatePreferredLanguage` basarili ve hatali durumlari.

Widget testler:

- `ServioApp` `tr` locale ile acilir.
- Locale `en` yapilinca Ingilizce string render edilir.
- Profil sayfasinda dil satiri gorunur.
- Dil secim sheet'i iki secenegi gosterir.
- Secim sonrasi controller metodu cagirilir.

Repository testleri:

- Update payload sadece `preferred_language` alanini gonderir.
- Donen JSON `Profile` modeline dogru parse edilir.
- Supabase hata durumunda `ProfileFailure` dogru map edilir.

Manuel testler:

- Yeni kurulumda varsayilan dil Turkce acilir.
- Profil > Dil > English secilince ekran metinleri aninda Ingilizce olur.
- Uygulamayi kapatip acinca secilen dil korunur.
- Ayni kullanici baska cihazda oturum acinca Supabase tercihi uygulanir.
- Oturum yokken sistem dili Ingilizce ise onboarding/splash davranisi kontrol edilir.
- Offline iken dil degistirme hata/rollback davranisi kontrol edilir.

## PR Bolme Plani

1. `feat: add localization foundation`
   - `flutter_localizations`, `l10n.yaml`, ARB dosyalari, `MaterialApp` locale baglantisi.

2. `feat: persist profile language preference`
   - Supabase migration, `Profile` modeli, repository metodu, build_runner.

3. `feat: add profile language selector`
   - Profil UI secici, controller/provider entegrasyonu, rollback/hata durumu.

4. `refactor: localize auth and profile strings`
   - Auth, onboarding, profile ekranlari ARB'ye tasinir.

5. `refactor: localize marketplace workflows`
   - Catalog, jobs, offers, appointments, chat, reviews ve SRV stringleri kademeli tasinir.

6. `test: cover localization preference flow`
   - Unit/widget/repository testleri tamamlanir.

## Basari Kriterleri

- `MaterialApp.router` `tr` ve `en` locale'lerini destekler.
- Kullanici profil sayfasindan dili degistirebilir.
- Dil tercihi `profiles.preferred_language` alanina kaydedilir.
- Uygulama tekrar acildiginda veya ayni kullanici baska cihazdan girdiginde tercih uygulanir.
- Profil ekraninda dil degisimi restart gerektirmez.
- Yeni eklenen UI stringleri ARB dosyalarindan gelir.
- `flutter analyze` temiz gecer.
- `flutter test` temiz gecer.
- `dart run build_runner build --delete-conflicting-outputs` sonrasi generated dosyalar tutarlidir.

## Riskler ve Dikkat Noktalari

- Tum stringleri tek seferde tasimak cok buyuk PR olusturur; kademeli ilerlenmeli.
- Cache eski `Profile` JSON'unda `preferred_language` olmayabilir. Model default'u `tr` oldugu icin geriye uyum korunmali.
- Dil degisince router state kaybolmamali; sadece `MaterialApp` locale guncellenmeli.
- Parametreli Turkce/Ing metinlerde pluralization kurallari farkli oldugu icin string birlestirme yerine ARB placeholder kullanilmali.
- Supabase RLS update policy'si kolon bazli kisitliysa migration sonrasi manuel kontrol gerekir.
- Bildirim ve Edge Function metinleri ilk fazda Turkce kalabilir; bu durum release notunda acik belirtilmeli.
