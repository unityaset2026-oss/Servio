import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/catalog/domain/category.dart';
import 'package:servio/features/catalog/presentation/controllers/catalog_providers.dart';
import 'package:servio/features/media/data/media_repository.dart';
import 'package:servio/features/profile/domain/corporate_profile.dart';
import 'package:servio/features/profile/domain/corporate_profile_draft.dart';
import 'package:servio/features/profile/domain/profile.dart';
import 'package:servio/features/profile/domain/profile_failure.dart';
import 'package:servio/features/profile/domain/profile_result.dart';
import 'package:servio/features/profile/domain/profile_setup_metadata.dart';
import 'package:servio/features/profile/domain/profile_stats.dart';
import 'package:servio/features/profile/domain/provider_document.dart';
import 'package:servio/features/profile/domain/provider_payment_details.dart';
import 'package:servio/features/profile/domain/provider_profile.dart';
import 'package:servio/features/profile/domain/provider_profile_draft.dart';
import 'package:servio/features/profile/data/profile_repository.dart';
import 'package:servio/features/profile/domain/profile_draft.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/features/profile/presentation/controllers/profile_providers.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_metadata_providers.dart';
import 'package:servio/features/profile/presentation/screens/customer_profile_setup_screen.dart';

class MockMediaRepository extends Mock implements MediaRepository {}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.upsertResult, this.corporateUpsertResult});

  final ProfileResult<Profile>? upsertResult;
  final ProfileResult<CorporateProfile>? corporateUpsertResult;

  @override
  Future<ProfileResult<Profile?>> getCurrentProfile(String userId) async =>
      const ProfileResult.success(null);

  @override
  Future<ProfileResult<ProfileStats>> getCustomerProfileStats(
    String userId,
  ) async => const ProfileResult.success(ProfileStats());

  @override
  Future<ProfileResult<CorporateProfile?>> getCorporateProfileByUserId(
    String userId,
  ) async => const ProfileResult.success(null);

  @override
  Future<ProfileResult<Profile>> upsertProfile(ProfileDraft draft) async =>
      upsertResult ??
      const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<CorporateProfile>> upsertCorporateProfile(
    CorporateProfileDraft draft,
  ) async =>
      corporateUpsertResult ??
      const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileByUserId(
    String userId,
  ) async => const ProfileResult.success(null);

  @override
  Future<ProfileResult<ProviderProfile?>> getProviderProfileById(
    String providerId,
  ) async => const ProfileResult.success(null);

  @override
  Future<ProfileResult<ProviderPaymentDetails?>>
  getProviderPaymentDetailsByUserId(String userId) async =>
      const ProfileResult.success(null);

  @override
  Future<ProfileResult<List<ProviderDocument>>> getProviderDocuments(
    String providerId,
  ) async => const ProfileResult.success(<ProviderDocument>[]);

  @override
  Future<ProfileResult<List<String>>> getProviderPortfolioImageUrls(
    String providerId,
  ) async => const ProfileResult.success(<String>[]);

  @override
  Future<ProfileResult<String?>> getCategoryName(String categoryId) async =>
      const ProfileResult.success(null);

  @override
  Future<ProfileResult<ProviderProfile>> updateProviderAvailability({
    required String providerProfileId,
    required bool isAvailable,
  }) async => const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<ProviderProfile>> upsertProviderProfile(
    ProviderProfileDraft draft, {
    bool isCompleted = true,
  }) async => const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<ProviderDocument>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required String fileUrl,
  }) async => const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<void>> addPortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async => const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<void>> deletePortfolioItem({
    required String providerId,
    required String imageUrl,
  }) async => const ProfileResult.failure(ProfileFailure.notConfigured());

  @override
  Future<ProfileResult<void>> saveLegalConsents({
    required String userId,
    required bool acceptedKvkk,
    required bool acceptedAgreement,
    required bool acceptedMarketing,
  }) async => const ProfileResult.success(null);
}

const _fakeSession = AuthSession(
  user: AuthUser(
    id: 'user-123',
    role: UserRole.customer,
    fullName: 'Ahmet Test',
    phone: '5551112233',
    email: 'ahmet@test.com',
  ),
  accessToken: 'tok',
);

List<ServiceCity> _fakeCities() => const [
  ServiceCity(id: 'c1', name: 'Istanbul', slug: 'istanbul'),
  ServiceCity(id: 'c2', name: 'Ankara', slug: 'ankara'),
];

List<ServiceRegion> _fakeRegions() => const [
  ServiceRegion(
    id: 'r1',
    cityId: 'c1',
    cityName: 'Istanbul',
    districtId: 'd1',
    districtName: 'Kadikoy',
  ),
  ServiceRegion(
    id: 'r2',
    cityId: 'c1',
    cityName: 'Istanbul',
    districtId: 'd2',
    districtName: 'Besiktas',
  ),
];

List<Category> _fakeCategories() => const [
  Category(id: 'cat1', name: 'Elektrik', slug: 'elektrik'),
  Category(id: 'cat2', name: 'Tesisat', slug: 'tesisat'),
];

void main() {
  final mockMediaRepo = MockMediaRepository();

  /// Creates a [ProviderContainer] with all overrides needed by the screen.
  ProviderContainer createContainer({
    ProfileRepository? repository,
    AccountType? accountType,
    CorporateProfileDraft? corporateDraft,
    ProfileDraft? customerDraft,
  }) {
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWith(
          (ref) => repository ?? _FakeProfileRepository(),
        ),
        mediaRepositoryProvider.overrideWithValue(mockMediaRepo),
        profileSetupControllerProvider.overrideWith((ref) {
          final ctrl = ProfileSetupController(
            ref.read(profileRepositoryProvider),
            ref.read(mediaRepositoryProvider),
          );
          if (accountType != null) {
            ctrl.selectAccountType(accountType);
          }
          if (customerDraft != null) {
            ctrl.updateCustomerDraft(customerDraft);
          }
          if (corporateDraft != null) {
            ctrl.updateCorporateDraft(corporateDraft);
          }
          return ctrl;
        }),
        authControllerProvider.overrideWith((ref) {
          final authCtrl = AuthController(ref.read(authRepositoryProvider));
          authCtrl.state = const AuthControllerState(session: _fakeSession);
          return authCtrl;
        }),
        activeServiceCitiesProvider.overrideWith(
          (ref) => Future.value(_fakeCities()),
        ),
        activeServiceRegionsProvider.overrideWith(
          (ref) => Future.value(_fakeRegions()),
        ),
        activeCategoriesProvider.overrideWith(
          (ref) => Future.value(_fakeCategories()),
        ),
      ],
    );
    return container;
  }

  Widget buildApp(ProviderContainer container) {
    final router = GoRouter(
      initialLocation: '/setup/customer',
      routes: [
        GoRoute(
          path: '/setup/customer',
          builder: (_, _) => const CustomerProfileSetupScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('Login')),
        ),
      ],
    );
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();
  }

  group('CustomerProfileSetupScreen', () {
    testWidgets('individual mode renders personal info fields', (tester) async {
      final container = createContainer();
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      expect(find.text('Profilini Tamamla'), findsOneWidget);
      expect(find.text('Kişisel Bilgiler'), findsOneWidget);
      expect(find.text('Adres & Konum'), findsOneWidget);
      expect(find.text('Tercih ettiğiniz hizmet alanları'), findsOneWidget);
      expect(find.text('Ad Soyad'), findsOneWidget);
      expect(find.text('Telefon'), findsOneWidget);
      expect(find.text('E-posta'), findsOneWidget);

      // Corporate section NOT visible
      expect(find.text('Şirket Bilgileri'), findsNothing);
      expect(find.text('Sektör'), findsNothing);
    });

    testWidgets('individual pre-fills name and phone from auth session', (
      tester,
    ) async {
      final container = createContainer();
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      // Find the name TextFormField with pre-filled value
      final nameFinder = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.controller != null &&
            w.controller!.text == 'Ahmet Test',
      );
      expect(nameFinder, findsOneWidget);

      final phoneFinder = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.controller != null &&
            w.controller!.text == '5551112233',
      );
      expect(phoneFinder, findsOneWidget);
    });

    testWidgets('corporate mode renders company info section with 5 fields', (
      tester,
    ) async {
      final container = createContainer(accountType: AccountType.corporate);
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      // Title
      expect(find.text('Kurumsal Profilini Tamamla'), findsOneWidget);
      // Company section
      expect(find.text('Şirket Bilgileri'), findsOneWidget);
      // Five corporate fields
      expect(find.text('Sektör'), findsOneWidget);
      expect(find.text('Yetkili Kişi Ad Soyad'), findsOneWidget);
      expect(find.text('Yetkili Kişi Unvanı'), findsOneWidget);
      expect(find.text('Vergi Dairesi'), findsOneWidget);
      expect(find.text('Vergi Numarası'), findsOneWidget);
      // Name hint changes for corporate
      expect(
        find.widgetWithText(TextFormField, 'Resmi Şirket Unvanı'),
        findsOneWidget,
      );
    });

    testWidgets('corporate prefills from saved customer and corporate drafts', (
      tester,
    ) async {
      final container = createContainer(
        accountType: AccountType.corporate,
        customerDraft: ProfileDraft(
          userId: 'user-123',
          fullName: 'Test Sirket A.S.',
          phone: '5551234567',
          email: 'info@test.com',
          city: 'Istanbul',
          district: 'Kadikoy',
          customerType: 'corporate',
        ),
        corporateDraft: const CorporateProfileDraft(
          userId: 'user-123',
          companyName: 'Test Sirket A.S.',
          sector: 'Teknoloji',
          authorizedPersonName: 'Mehmet Kaya',
          authorizedPersonTitle: 'Genel Mudur',
          taxOffice: 'Ankara Kurumlar',
          taxNumber: '1234567890',
        ),
      );
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      // Company name pre-filled (used as fullName in corporate mode)
      expect(find.text('Teknoloji'), findsWidgets);
      final sectorFinder = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.controller != null &&
            w.controller!.text == 'Teknoloji',
      );
      expect(sectorFinder, findsOneWidget);

      // Authorized person pre-filled
      final personFinder = find.byWidgetPredicate(
        (w) =>
            w is TextFormField &&
            w.controller != null &&
            w.controller!.text == 'Mehmet Kaya',
      );
      expect(personFinder, findsOneWidget);
    });

    testWidgets('corporate submit calls submitCorporateProfile on success', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1.0;
      });

      final repo = _FakeProfileRepository(
        upsertResult: ProfileResult.success(
          Profile(
            id: 'user-123',
            fullName: 'Test Sirket A.S.',
            phone: '5551112233',
            role: UserRole.customer,
            customerType: 'corporate',
            isProfileCompleted: true,
          ),
        ),
        corporateUpsertResult: ProfileResult.success(
          CorporateProfile(
            id: 'corp-1',
            profileId: 'user-123',
            companyName: 'Test Sirket A.S.',
            taxOffice: 'Ankara Kurumlar',
            taxNumber: '1234567890',
          ),
        ),
      );

      final container = createContainer(
        repository: repo,
        accountType: AccountType.corporate,
        customerDraft: ProfileDraft(
          userId: 'user-123',
          fullName: 'Test Sirket A.S.',
          phone: '5551112233',
          city: 'Istanbul',
          district: 'Kadikoy',
          customerType: 'corporate',
        ),
      );
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      // Fill corporate fields (name, phone, city, district already pre-filled from draft)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Sektör'),
        'Teknoloji',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Yetkili Kişi Ad Soyad'),
        'Mehmet Kaya',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Vergi Dairesi'),
        'Ankara Kurumlar',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Vergi Numarası'),
        '1234567890',
      );

      // Tap save
      await tester.tap(find.text('Profili Kaydet'));
      await tester.pumpAndSettle();

      // Controller state should be completed
      final state = container.read(profileSetupControllerProvider);
      expect(state.isCompleted, isTrue);
    });

    testWidgets('shows validation error when required fields are empty', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1.0;
      });

      final container = createContainer();
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      // Clear pre-filled name
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ahmet Test'),
        '',
      );
      // Clear pre-filled phone
      await tester.enterText(
        find.widgetWithText(TextFormField, '5551112233'),
        '',
      );

      // Tap save without filling required fields
      await tester.tap(find.text('Profili Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Bu alan zorunludur'), findsWidgets);
    });

    testWidgets('shows Daha Sonra skip button', (tester) async {
      final container = createContainer(accountType: AccountType.corporate);
      addTearDown(container.dispose);
      await pumpScreen(tester, container);

      expect(find.text('Daha Sonra'), findsOneWidget);
    });

    testWidgets('submit button shows loading indicator while submitting', (
      tester,
    ) async {
      final container = createContainer();
      addTearDown(container.dispose);

      // Set submitting state via controller
      final ctrl = container.read(profileSetupControllerProvider.notifier);
      ctrl.state = ctrl.state.copyWith(isSubmitting: true);

      await tester.pumpWidget(buildApp(container));
      await tester.pump();

      // Button should be disabled with spinner
      expect(find.text('Profili Kaydet'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
