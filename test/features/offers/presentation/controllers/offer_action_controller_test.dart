import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';
import 'package:servio/features/offers/presentation/controllers/offer_action_controller.dart';

class MockOfferRepository extends Mock implements OfferRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(OfferStatus.pending);
  });

  late OfferActionController controller;
  late MockOfferRepository mockRepository;

  setUp(() {
    mockRepository = MockOfferRepository();
    controller = OfferActionController(offerRepository: mockRepository);
  });

  final tOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 100.0,
  );

  group('OfferActionController', () {
    test('initial state is correct', () {
      expect(controller.state.activeOfferId, isNull);
      expect(controller.state.isAccepting, isFalse);
      expect(controller.state.failure, isNull);
    });

    test('acceptOffer success', () async {
      when(
        () => mockRepository.acceptOffer(any()),
      ).thenAnswer((_) async => tOffer);

      final result = await controller.acceptOffer('offer-1');

      expect(result, isTrue);
      expect(controller.state.isAccepting, isFalse);
      expect(controller.state.activeOfferId, isNull);
      verify(() => mockRepository.acceptOffer('offer-1')).called(1);
    });

    test('acceptOffer failure', () async {
      when(() => mockRepository.acceptOffer(any())).thenThrow(
        const RepositoryException(RepositoryFailureType.database, 'Err'),
      );

      final result = await controller.acceptOffer('offer-1');

      expect(result, isFalse);
      expect(controller.state.isAccepting, isFalse);
      expect(controller.state.failure, isNotNull);
    });

    test('rejectOffer success', () async {
      when(
        () => mockRepository.updateOfferStatus(any(), any()),
      ).thenAnswer((_) async => tOffer);

      final result = await controller.rejectOffer('offer-1');

      expect(result, isTrue);
      verify(
        () => mockRepository.updateOfferStatus('offer-1', OfferStatus.rejected),
      ).called(1);
    });

    test('cancelOffer success', () async {
      when(
        () => mockRepository.updateOfferStatus(any(), any()),
      ).thenAnswer((_) async => tOffer);

      final result = await controller.cancelOffer('offer-1');

      expect(result, isTrue);
      verify(
        () =>
            mockRepository.updateOfferStatus('offer-1', OfferStatus.cancelled),
      ).called(1);
    });
  });
}
