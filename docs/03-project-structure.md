# Flutter Proje Dizin Yapısı

Bu yapı **feature-first** mimari kullanır. Amaç: dosya bulmayı kolaylaştırmak, feature'ları birbirinden izole etmek ve Supabase/R2/Firebase gibi altyapı bağımlılıklarını UI'dan uzak tutmak.

```
teknik_servis_pazaryeri/
├── pubspec.yaml
├── analysis_options.yaml
├── android/
├── ios/
├── web/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   │
│   ├── core/                           # Uygulama geneli altyapı
│   │   ├── config/
│   │   │   ├── app_config.dart         # Ortam değişkenleri
│   │   │   ├── supabase_config.dart
│   │   │   ├── r2_config.dart
│   │   │   └── firebase_config.dart
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   └── route_paths.dart
│   │   ├── errors/
│   │   │   ├── app_exception.dart
│   │   │   └── error_mapper.dart
│   │   ├── router/
│   │   │   ├── app_router.dart
│   │   │   └── route_guards.dart       # Auth, rol ve admin guard
│   │   ├── services/
│   │   │   ├── supabase_provider.dart
│   │   │   ├── r2_upload_service.dart
│   │   │   └── fcm_service.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   └── app_colors.dart
│   │   └── utils/
│   │
│   ├── features/                       # İş modülleri
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   └── auth_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── auth_state.dart
│   │   │   │   └── user_role.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       │   └── auth_controller.dart
│   │   │       └── screens/
│   │   │           ├── login_screen.dart
│   │   │           ├── verify_phone_screen.dart
│   │   │           └── role_select_screen.dart
│   │   │
│   │   ├── profile/
│   │   │   ├── data/
│   │   │   │   └── profile_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── profile.dart
│   │   │   │   └── provider_profile.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── catalog/                    # Kategori, arama, keşif
│   │   │   ├── data/
│   │   │   │   └── catalog_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── category.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       │   ├── customer_home_screen.dart
│   │   │       │   ├── provider_home_screen.dart
│   │   │       │   ├── search_screen.dart
│   │   │       │   └── provider_detail_screen.dart
│   │   │       └── widgets/
│   │   │
│   │   ├── jobs/                       # Talep/ilan yönetimi
│   │   │   ├── data/
│   │   │   │   └── job_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── job.dart
│   │   │   │   └── job_status.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       │   ├── create_job_screen.dart
│   │   │       │   ├── my_jobs_screen.dart
│   │   │       │   ├── customer_job_detail_screen.dart
│   │   │       │   └── provider_job_detail_screen.dart
│   │   │       └── widgets/
│   │   │
│   │   ├── offers/
│   │   │   ├── data/
│   │   │   │   └── offer_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── offer.dart
│   │   │   │   └── offer_status.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── appointments/
│   │   │   ├── data/
│   │   │   │   └── appointment_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── appointment.dart
│   │   │   │   └── appointment_status.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       └── screens/
│   │   │
│   │   ├── chat/
│   │   │   ├── data/
│   │   │   │   └── chat_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── conversation.dart
│   │   │   │   └── message.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       │   ├── conversation_list_screen.dart
│   │   │       │   └── chat_screen.dart
│   │   │       └── widgets/
│   │   │
│   │   ├── media/                      # Cloudflare R2 upload ve metadata
│   │   │   ├── data/
│   │   │   │   └── media_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── media_file.dart
│   │   │   └── presentation/
│   │   │       └── widgets/
│   │   │
│   │   ├── payments/
│   │   │   ├── data/
│   │   │   │   └── payment_repository.dart
│   │   │   ├── domain/
│   │   │   │   ├── transaction.dart
│   │   │   │   ├── provider_sub_merchant.dart
│   │   │   │   ├── payout_request.dart
│   │   │   │   └── refund_request.dart
│   │   │   └── presentation/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── reviews/
│   │   │   ├── data/
│   │   │   │   └── review_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── review.dart
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── notifications/
│   │   │   ├── data/
│   │   │   │   └── notification_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── notification_item.dart
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── provider_portfolio/
│   │   │   ├── data/
│   │   │   │   └── portfolio_repository.dart
│   │   │   ├── domain/
│   │   │   │   └── portfolio_item.dart
│   │   │   └── presentation/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   └── admin/                      # Admin panel (Flutter Web)
│   │       ├── data/
│   │       │   └── admin_repository.dart
│   │       ├── domain/
│   │       │   └── admin_dashboard_stats.dart
│   │       └── presentation/
│   │           ├── admin_layout.dart
│   │           ├── screens/
│   │           │   ├── admin_dashboard_screen.dart
│   │           │   ├── users_management_screen.dart
│   │           │   ├── provider_verification_screen.dart
│   │           │   ├── jobs_management_screen.dart
│   │           │   ├── categories_management_screen.dart
│   │           │   ├── reviews_moderation_screen.dart
│   │           │   ├── payments_management_screen.dart
│   │           │   └── reports_screen.dart
│   │           └── widgets/
│   │
│   └── shared/                         # Feature bağımsız ortak UI
│       ├── layouts/
│       └── widgets/
│           ├── rating_stars.dart
│           ├── location_picker.dart
│           ├── image_uploader.dart
│           ├── status_badge.dart
│           ├── empty_state.dart
│           ├── error_state.dart
│           ├── loading_state.dart
│           ├── confirmation_dialog.dart
│           └── user_avatar.dart
│
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
│
└── test/
    ├── core/
    ├── features/
    └── shared/
```

## Mimari Prensipler

- **Feature-first:** Bir modülün modeli, repository'si, controller'ı ve ekranları aynı feature altında durur.
- **Core küçük kalır:** Supabase, R2, Firebase, router, tema ve hata yönetimi gibi uygulama geneli parçalar `core/` altında tutulur.
- **Shared sadece ortak UI içindir:** Bir widget tek feature tarafından kullanılıyorsa kendi feature klasöründe kalır.
- **UI doğrudan servis çağırmaz:** Ekranlar controller/provider kullanır; controller repository çağırır; repository Supabase/R2/Edge Function ile konuşur.
- **Admin ayrı repo değil, ayrı feature:** Flutter Web admin panel `features/admin` altında kalır; erişim router guard + Supabase RLS ile korunur.
- **MVP'de aşırı soyutlama yok:** Ayrı use-case klasörü açılmaz. İş kuralları büyürse ilgili feature altında `application/` klasörü eklenebilir.

## pubspec.yaml Bağımlılıkları

```yaml
name: teknik_servis_pazaryeri
description: Teknik Servis Pazaryeri - Hizmet arayanlar ile hizmet verenleri buluşturan mobil uygulama
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # Supabase
  supabase_flutter: ^2.8.0

  # Firebase (sadece FCM)
  firebase_core: ^3.6.0
  firebase_messaging: ^15.1.0

  # State Management
  flutter_riverpod: ^2.6.0
  riverpod_annotation: ^2.6.0

  # Routing
  go_router: ^14.6.0

  # Code Generation
  freezed_annotation: ^2.4.0
  json_annotation: ^4.9.0

  # UI
  cached_network_image: ^3.4.0
  shimmer: ^3.0.0
  flutter_svg: ^2.0.0
  image_picker: ^1.1.0
  photo_view: ^0.15.0

  # Harita
  google_maps_flutter: ^2.9.0
  geolocator: ^13.0.0
  geocoding: ^3.0.0

  # Yardımcılar
  intl: ^0.19.0
  uuid: ^4.5.0
  http: ^1.2.0
  path_provider: ^2.1.0
  url_launcher: ^6.3.0
  flutter_local_notifications: ^18.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^5.0.0
  build_runner: ^2.4.0
  freezed: ^2.5.0
  json_serializable: ^6.8.0
  riverpod_generator: ^2.6.0
  mocktail: ^1.0.0
```

## Model Örneği (freezed)

```dart
// lib/features/jobs/domain/job.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'job.freezed.dart';
part 'job.g.dart';

@freezed
class Job with _$Job {
  const factory Job({
    required String id,
    required String customerId,
    required String categoryId,
    required String title,
    String? description,
    @Default([]) List<String> imageUrls,
    String? district,
    String? city,
    String? address,
    double? latitude,
    double? longitude,
    @Default('pending') String status,
    DateTime? preferredDate,
    double? budgetMin,
    double? budgetMax,
    @Default(false) bool isUrgent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Job;

  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
}
```

## Repository Örneği

```dart
// lib/features/jobs/data/job_repository.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/job.dart';

class JobRepository {
  final SupabaseClient _supabase;

  JobRepository(this._supabase);

  Future<List<Job>> getCustomerJobs(String customerId) async {
    final response = await _supabase
        .from('jobs')
        .select()
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return response.map((json) => Job.fromJson(json)).toList();
  }

  Future<Job> createJob(Job job) async {
    final response = await _supabase
        .from('jobs')
        .insert(job.toJson())
        .select()
        .single();

    return Job.fromJson(response);
  }
}
```

## Controller/Provider Örneği (Riverpod)

```dart
// lib/features/jobs/presentation/controllers/job_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../data/job_repository.dart';
import '../../domain/job.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final supabase = ref.read(supabaseClientProvider);
  return JobRepository(supabase);
});

final myJobsProvider = FutureProvider<List<Job>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];

  return ref.read(jobRepositoryProvider).getCustomerJobs(userId);
});
```

## GoRouter Yapılandırması

```dart
// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isOnAuth = state.matchedLocation.startsWith('/auth');
      final isAdminRoute = state.matchedLocation.startsWith('/admin');
      final userRole = authState.role;

      if (!isLoggedIn && !isOnAuth) return '/auth/login';
      if (isAdminRoute && userRole != 'admin') return '/';
      if (isLoggedIn && isOnAuth) {
        return userRole == 'provider' ? '/provider/home' : '/customer/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', ...),
      GoRoute(path: '/auth/login', ...),
      GoRoute(path: '/customer/home', ...),
      GoRoute(path: '/provider/home', ...),
      GoRoute(path: '/chat/:conversationId', ...),
      GoRoute(path: '/admin', ...),
    ],
  );
});
```

## main.dart

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/config/firebase_config.dart';
import 'core/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(const ProviderScope(child: MyApp()));
}
```
