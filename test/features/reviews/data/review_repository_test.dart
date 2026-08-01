import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/reviews/data/review_repository.dart';
import 'package:servio/features/reviews/domain/review.dart';

import '../../../helpers/supabase_mocks.dart';

class FakeSingleBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {
  FakeSingleBuilder(this._data);
  final Map<String, dynamic>? _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>?) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

class FakeSingleMapBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>> {
  FakeSingleMapBuilder(this._data);
  final Map<String, dynamic> _data;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

class FakePostgrestBuilder extends Fake
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        PostgrestTransformBuilder<List<Map<String, dynamic>>> {
  FakePostgrestBuilder(this._data, this.state);
  final List<Map<String, dynamic>> _data;
  final BuilderState? state;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) {
    state?.calls.add('eq');
    state?.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> filter(
    String column,
    String operator,
    Object? value,
  ) {
    state?.calls.add('filter');
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    state?.calls.add('order');
    state?.orderBy = column;
    state?.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    state?.calls.add('range');
    state?.rangeFrom = from;
    state?.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([
    String columns = '*',
  ]) {
    state?.calls.add('select');
    return this;
  }

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() =>
      FakeSingleBuilder(_data.isEmpty ? null : _data.first);

  @override
  PostgrestTransformBuilder<Map<String, dynamic>> single() =>
      FakeSingleMapBuilder(_data.first);

  @override
  Future<U> then<U>(
    FutureOr<U> Function(List<Map<String, dynamic>>) onValue, {
    Function? onError,
  }) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late ReviewRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockReviewsBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockReviewsBuilder = MockSupabaseQueryBuilder();
    repository = ReviewRepository(mockSupabase);
  });

  final tReviewMap = {
    'id': 'rev-1',
    'job_id': 'job-1',
    'reviewer_id': 'cust-1',
    'reviewee_id': 'provider-user-1',
    'target_type': 'provider',
    'provider_id': 'prov-1',
    'rating': 5,
    'comment': 'Great service!',
    'created_at': '2026-06-10T12:00:00Z',
  };

  group('createReview', () {
    test('inserts review and returns it', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tReviewMap], state);
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockReviewsBuilder);
      when(
        () => mockReviewsBuilder.insert(any()),
      ).thenAnswer((_) => fakeBuilder);

      final review = Review(
        id: 'rev-1',
        jobId: 'job-1',
        reviewerId: 'cust-1',
        revieweeId: 'provider-user-1',
        targetType: ReviewTargetType.provider,
        providerId: 'prov-1',
        rating: 5,
        comment: 'Great service!',
      );

      final result = await repository.createReview(review);

      verify(() => mockSupabase.from('reviews')).called(1);
      final payload =
          verify(() => mockReviewsBuilder.insert(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(payload.containsKey('created_at'), isFalse);
      expect(payload.containsKey('updated_at'), isFalse);
      expect(payload.containsKey('hidden_at'), isFalse);
      expect(result.id, 'rev-1');
      expect(result.rating, 5);
    });
  });

  group('getProviderReviews', () {
    test('queries with provider_id filter and pagination', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tReviewMap], state);
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockReviewsBuilder);
      when(
        () => mockReviewsBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getProviderReviews('prov-1');

      expect(state.eqFilters['provider_id'], 'prov-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(state.rangeFrom, 0);
      expect(state.rangeTo, 19);
      expect(result.length, 1);
    });
  });

  group('canReview', () {
    late MockSupabaseQueryBuilder mockJobsBuilder;
    late MockSupabaseQueryBuilder mockCanReviewReviewsBuilder;

    setUp(() {
      mockJobsBuilder = MockSupabaseQueryBuilder();
      mockCanReviewReviewsBuilder = MockSupabaseQueryBuilder();
    });

    test('returns true when job is completed and no review exists', () async {
      // Jobs query returns a completed job
      final jobData = [
        {'id': 'job-1', 'customer_id': 'cust-1', 'status': 'completed'},
      ];
      when(() => mockSupabase.from('jobs')).thenAnswer((_) => mockJobsBuilder);
      when(
        () => mockJobsBuilder.select(any()),
      ).thenAnswer((_) => FakePostgrestBuilder(jobData, BuilderState()));

      // Reviews query returns no review
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockCanReviewReviewsBuilder);
      when(
        () => mockCanReviewReviewsBuilder.select(any()),
      ).thenAnswer((_) => FakePostgrestBuilder([], BuilderState()));

      final result = await repository.canReview(
        jobId: 'job-1',
        userId: 'cust-1',
        targetType: ReviewTargetType.provider,
      );

      expect(result, isTrue);
    });

    test('returns false when job not found or not completed', () async {
      when(() => mockSupabase.from('jobs')).thenAnswer((_) => mockJobsBuilder);
      when(
        () => mockJobsBuilder.select(any()),
      ).thenAnswer((_) => FakePostgrestBuilder([], BuilderState()));

      final result = await repository.canReview(
        jobId: 'job-1',
        userId: 'cust-1',
        targetType: ReviewTargetType.provider,
      );

      expect(result, isFalse);
    });

    test('returns false when review already exists', () async {
      // Jobs query returns completed job
      when(() => mockSupabase.from('jobs')).thenAnswer((_) => mockJobsBuilder);
      when(() => mockJobsBuilder.select(any())).thenAnswer(
        (_) => FakePostgrestBuilder([
          {'id': 'job-1', 'customer_id': 'cust-1', 'status': 'completed'},
        ], BuilderState()),
      );

      // Reviews query returns existing review
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockCanReviewReviewsBuilder);
      when(() => mockCanReviewReviewsBuilder.select(any())).thenAnswer(
        (_) => FakePostgrestBuilder([
          {'id': 'rev-existing'},
        ], BuilderState()),
      );

      final result = await repository.canReview(
        jobId: 'job-1',
        userId: 'cust-1',
        targetType: ReviewTargetType.provider,
      );

      expect(result, isFalse);
    });
  });

  group('getReviewByJob', () {
    test('returns review when found', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tReviewMap], state);
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockReviewsBuilder);
      when(
        () => mockReviewsBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getReviewByJob('job-1');

      expect(result, isA<Review>());
      expect(result!.id, 'rev-1');
      expect(result.jobId, 'job-1');
      expect(state.eqFilters['job_id'], 'job-1');
    });

    test('returns null when not found', () async {
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockReviewsBuilder);
      when(
        () => mockReviewsBuilder.select(any()),
      ).thenAnswer((_) => FakePostgrestBuilder([], BuilderState()));

      final result = await repository.getReviewByJob('nonexistent');

      expect(result, isNull);
    });
  });

  group('getUserReviews', () {
    test('returns reviews ordered by date descending', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tReviewMap], state);
      when(
        () => mockSupabase.from('reviews'),
      ).thenAnswer((_) => mockReviewsBuilder);
      when(
        () => mockReviewsBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getUserReviews('cust-1');

      expect(state.eqFilters['reviewer_id'], 'cust-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(result.length, 1);
    });
  });
}
