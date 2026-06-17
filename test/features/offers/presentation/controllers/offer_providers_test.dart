import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';
import 'package:servio/features/offers/presentation/controllers/offer_providers.dart';

class MockOfferRepository extends Mock implements OfferRepository {}

void main() {
  late OfferController controller;
  late MockOfferRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(PageRequest());
    registerFallbackValue(Offer(
      id: 'fake',
      jobId: 'fake',
      providerId: 'fake',
      price: 0,
    ));
  });

  final testOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 500.0,
  );

  setUp(() {
    mockRepository = MockOfferRepository();
    controller = OfferController(mockRepository);
  });

  group('OfferController', () {
    test('initial state has isLoading false and no data', () {
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, isNull);
      expect(controller.state.error, isNull);
    });

    test('loadOffersForJob loads data on success', () async {
      final offers = [testOffer];
      when(
        () => mockRepository.getOffersForJob(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => offers);

      await controller.loadOffersForJob('job-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, offers);
    });

    test('loadProviderOffers loads data on success', () async {
      final offers = [testOffer];
      when(
        () => mockRepository.getProviderOffers(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => offers);

      await controller.loadProviderOffers('prov-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.data, offers);
    });

    test('createOffer appends to list on success', () async {
      when(() => mockRepository.createOffer(any()))
          .thenAnswer((_) async => testOffer);

      final result = await controller.createOffer(testOffer);

      expect(result, isNotNull);
      expect(result!.id, 'offer-1');
      expect(controller.state.data, isNotNull);
      expect(controller.state.data!.length, 1);
    });

    test('updateOfferStatus updates offer in list', () async {
      // Pre-load an offer
      when(
        () => mockRepository.getOffersForJob(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => [testOffer]);
      await controller.loadOffersForJob('job-1');

      final acceptedOffer = Offer(
        id: 'offer-1',
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 500.0,
        status: OfferStatus.accepted,
      );
      when(
        () => mockRepository.updateOfferStatus('offer-1', OfferStatus.accepted),
      ).thenAnswer((_) async => acceptedOffer);

      final result =
          await controller.updateOfferStatus('offer-1', OfferStatus.accepted);

      expect(result, isNotNull);
      expect(result!.status, OfferStatus.accepted);
    });

    test('loadOffersForJob sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.database, 'DB error');
      when(
        () => mockRepository.getOffersForJob(
          any(),
          page: any(named: 'page'),
        ),
      ).thenThrow(exception);

      await controller.loadOffersForJob('job-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });
  });
}
