import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/presentation/controllers/offer_providers.dart';
import 'package:servio/features/offers/presentation/screens/my_offers_screen.dart';
import 'package:servio/features/offers/presentation/widgets/offer_card.dart';
import 'package:servio/features/profile/data/profile_repository.dart';
import 'package:servio/features/profile/presentation/controllers/profile_providers.dart';
import 'package:servio/features/profile/domain/profile.dart';
import 'package:servio/features/profile/domain/provider_profile.dart';
import 'package:servio/features/profile/domain/profile_result.dart';
import 'package:servio/features/profile/domain/profile_stats.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_collection.dart';
import 'package:servio/features/provider_portfolio/domain/portfolio_item.dart';

class MockOfferRepository extends Mock implements OfferRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockAuthController extends StateNotifier<AuthControllerState>
    with Mock
    implements AuthController {
  MockAuthController() : super(const AuthControllerState());
}

void main() {
  late MockOfferRepository mockOfferRepository;
  late MockProfileRepository mockProfileRepository;
  late MockAuthController mockAuthController;

  setUpAll(() async {
    await initializeDateFormatting('tr_TR', null);
    registerFallbackValue(const PageRequest());
  });

  setUp(() {
    mockOfferRepository = MockOfferRepository();
    mockProfileRepository = MockProfileRepository();
    mockAuthController = MockAuthController();

    mockAuthController.state = AuthControllerState(
      session: AuthSession(
        user: const AuthUser(id: 'user-1', role: UserRole.provider),
        accessToken: '',
      ),
    );
  });

  Widget wrap(Widget widget) => ProviderScope(
    overrides: [
      offerRepositoryProvider.overrideWithValue(mockOfferRepository),
      profileRepositoryProvider.overrideWithValue(mockProfileRepository),
      authControllerProvider.overrideWith((ref) => mockAuthController),
    ],
    child: MaterialApp(home: widget),
  );

  group('MyOffersScreen', () {
    final tProfile = Profile(
      id: 'user-1',
      phone: '5321234567',
      role: UserRole.provider,
      fullName: 'Test Provider',
    );
    final tProviderProfile = ProviderProfile(
      id: 'prov-1',
      profileId: 'user-1',
      categoryId: 'cat-1',
      title: 'Expert Plumber',
    );

    void setupProfileSuccess() {
      when(
        () => mockProfileRepository.getCurrentProfile(any()),
      ).thenAnswer((_) async => ProfileResult.success(tProfile));
      when(
        () => mockProfileRepository.getProviderProfileByUserId(any()),
      ).thenAnswer((_) async => ProfileResult.success(tProviderProfile));
      when(
        () => mockProfileRepository.getCustomerProfileStats(any()),
      ).thenAnswer((_) async => const ProfileResult.success(ProfileStats()));
      when(
        () => mockProfileRepository.getProviderPaymentDetailsByUserId(any()),
      ).thenAnswer((_) async => const ProfileResult.success(null));
      when(
        () => mockProfileRepository.getProviderDocuments(any()),
      ).thenAnswer((_) async => const ProfileResult.success([]));
      when(
        () => mockProfileRepository.getProviderPortfolioItems(any()),
      ).thenAnswer((_) async => const ProfileResult.success(<PortfolioItem>[]));
      when(
        () => mockProfileRepository.getProviderPortfolioCollections(any()),
      ).thenAnswer(
        (_) async => const ProfileResult.success(<PortfolioCollection>[]),
      );
      when(
        () => mockProfileRepository.getCategoryName(any()),
      ).thenAnswer((_) async => const ProfileResult.success('Test Category'));
    }

    testWidgets('shows empty state with CTA when no offers', (tester) async {
      setupProfileSuccess();
      when(
        () => mockOfferRepository.getProviderOffers(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => []);

      await tester.pumpWidget(wrap(const MyOffersScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Henüz teklifiniz yok'), findsOneWidget);
      expect(find.text('İş İlanlarını Gör'), findsOneWidget);
    });

    testWidgets('shows offer cards when offers exist', (tester) async {
      setupProfileSuccess();
      final job = Job(
        id: 'j-1',
        customerId: 'c-1',
        categoryId: 'cat-1',
        title: 'Test Job',
        city: 'İstanbul',
      );
      final offer = Offer(
        id: 'o-1',
        jobId: 'j-1',
        providerId: 'prov-1',
        price: 100,
        job: job,
      );

      when(
        () => mockOfferRepository.getProviderOffers(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => [offer]);

      await tester.pumpWidget(wrap(const MyOffersScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(OfferCard), findsOneWidget);
      expect(find.text('Test Job'), findsOneWidget);
      expect(find.text('İstanbul'), findsWidgets); // Job city in card
    });

    testWidgets('filtering works correctly', (tester) async {
      setupProfileSuccess();
      final offer = Offer(
        id: 'o-1',
        jobId: 'j-1',
        providerId: 'prov-1',
        price: 100,
      );

      when(
        () => mockOfferRepository.getProviderOffers(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => [offer]);

      await tester.pumpWidget(wrap(const MyOffersScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(OfferCard), findsOneWidget);

      // Select 'Kabul Edildi' filter
      await tester.tap(find.text('Kabul Edildi'));
      await tester.pumpAndSettle();

      // Should be empty since the offer is 'pending'
      expect(find.byType(OfferCard), findsNothing);
      expect(find.text('Filtreye uygun teklif yok'), findsOneWidget);
    });
  });
}
