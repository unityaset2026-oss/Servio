import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/reviews/data/review_repository.dart';
import 'package:servio/features/reviews/domain/review.dart';
import 'package:servio/features/reviews/presentation/controllers/review_providers.dart';

class MockReviewRepository extends Mock implements ReviewRepository {}

class FakeReview extends Fake implements Review {}

void main() {
  late ReviewCreateController controller;
  late MockReviewRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(FakeReview());
  });

  setUp(() {
    mockRepository = MockReviewRepository();
    controller = ReviewCreateController(mockRepository);
  });

  group('ReviewCreateController', () {
    test('initial state', () {
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.failure, isNull);
      expect(controller.state.hasSubmitted, isFalse);
    });

    test('submitReview success', () async {
      when(() => mockRepository.createReview(any())).thenAnswer(
        (_) async => Review(
          id: 'rev-1',
          jobId: 'job-1',
          reviewerId: 'cust-1',
          revieweeId: 'provider-user-1',
          targetType: ReviewTargetType.provider,
          providerId: 'prov-1',
          rating: 5,
        ),
      );

      final result = await controller.submitReview(
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'provider-user-1',
        targetType: ReviewTargetType.provider,
        providerId: 'prov-1',
        rating: 5,
        comment: 'Great!',
      );

      expect(result, isTrue);
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.hasSubmitted, isTrue);
      expect(controller.state.failure, isNull);
      verify(() => mockRepository.createReview(any())).called(1);
    });

    test('submitReview trims whitespace comment to null', () async {
      when(() => mockRepository.createReview(any())).thenAnswer(
        (_) async => Review(
          id: 'rev-1',
          jobId: 'job-1',
          reviewerId: 'cust-1',
          revieweeId: 'provider-user-1',
          targetType: ReviewTargetType.provider,
          providerId: 'prov-1',
          rating: 4,
        ),
      );

      await controller.submitReview(
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'provider-user-1',
        targetType: ReviewTargetType.provider,
        providerId: 'prov-1',
        rating: 4,
        comment: '   ',
      );

      final captured =
          verify(() => mockRepository.createReview(captureAny())).captured.first
              as Review;
      expect(captured.comment, isNull);
      expect(captured.revieweeId, 'provider-user-1');
      expect(captured.targetType, ReviewTargetType.provider);
    });

    test('submitReview failure', () async {
      const exception = RepositoryException(
        RepositoryFailureType.database,
        'Error',
      );
      when(() => mockRepository.createReview(any())).thenThrow(exception);

      final result = await controller.submitReview(
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'provider-user-1',
        targetType: ReviewTargetType.provider,
        providerId: 'prov-1',
        rating: 3,
      );

      expect(result, isFalse);
      expect(controller.state.isSubmitting, isFalse);
      expect(controller.state.hasSubmitted, isFalse);
      expect(controller.state.failure, exception);
    });

    test('clearFailure clears failure state', () {
      controller.clearFailure();
      expect(controller.state.failure, isNull);
    });
  });
}
