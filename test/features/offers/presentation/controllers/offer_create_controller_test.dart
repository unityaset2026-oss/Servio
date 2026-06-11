import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/offers/data/offer_repository.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/presentation/controllers/offer_create_controller.dart';

class MockOfferRepository extends Mock implements OfferRepository {}

void main() {
  late OfferCreateController controller;
  late MockOfferRepository mockOfferRepository;

  setUp(() {
    mockOfferRepository = MockOfferRepository();
    controller = OfferCreateController(offerRepository: mockOfferRepository);
  });

  final tOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 100.0,
  );

  group('OfferCreateController', () {
    test('initial state is correct', () {
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.failure, isNull);
    });

    test('submitOffer success', () async {
      when(
        () => mockOfferRepository.createOfferForJob(
          jobId: any(named: 'jobId'),
          providerId: any(named: 'providerId'),
          price: any(named: 'price'),
          description: any(named: 'description'),
          estimatedDuration: any(named: 'estimatedDuration'),
        ),
      ).thenAnswer((_) async => tOffer);

      final result = await controller.submitOffer(
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 100.0,
        description: '  Test  ',
        estimatedDuration: ' 2 saat ',
      );

      expect(result, tOffer);
      expect(controller.state.isSubmitting, isFalse);
      verify(
        () => mockOfferRepository.createOfferForJob(
          jobId: 'job-1',
          providerId: 'prov-1',
          price: 100.0,
          description: 'Test',
          estimatedDuration: '2 saat',
        ),
      ).called(1);
    });

    test('submitOffer failure', () async {
      const exception = RepositoryException(
        RepositoryFailureType.database,
        'Error',
      );
      when(
        () => mockOfferRepository.createOfferForJob(
          jobId: any(named: 'jobId'),
          providerId: any(named: 'providerId'),
          price: any(named: 'price'),
          description: any(named: 'description'),
          estimatedDuration: any(named: 'estimatedDuration'),
        ),
      ).thenThrow(exception);

      final result = await controller.submitOffer(
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 100.0,
      );

      expect(result, isNull);
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.failure, exception);
    });

    test('clearFailure clears failure state', () {
      controller.clearFailure();
      expect(controller.state.failure, isNull);
    });
  });
}
