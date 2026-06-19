import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/notifications/data/notification_repository.dart';
import 'package:servio/features/notifications/domain/notification_platform.dart';
import 'package:servio/features/notifications/domain/notification_token.dart';
import '../../../helpers/supabase_mocks.dart';

class MockFunctionsClient extends Mock implements FunctionsClient {}

void main() {
  late NotificationRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    repository = NotificationRepository(mockSupabase);
  });

  group('registerToken', () {
    test('calls upsert on notification_tokens', () async {
      final token = NotificationToken(
        id: 'tok-1',
        profileId: 'profile-1',
        fcmToken: 'fcm-token',
        platform: NotificationPlatform.android,
      );

      final fakeBuilder =
          FakePostgrestBuilder(<Map<String, dynamic>>[], BuilderState());
      when(() => mockSupabase.from('notification_tokens'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.upsert(any(), onConflict: any(named: 'onConflict')))
          .thenAnswer((_) => fakeBuilder);

      await repository.registerToken(token);

      verify(() => mockSupabase.from('notification_tokens')).called(1);
      final captured = verify(() => mockQueryBuilder.upsert(
            captureAny(),
            onConflict: 'profile_id, fcm_token',
          )).captured;
      expect(captured, hasLength(1));
      final json = captured.single as Map;
      expect(json.containsKey('id'), isFalse);
      expect(json['fcm_token'], 'fcm-token');
    });
  });

  group('getNotifications', () {
    test('returns notifications list for profile', () async {
      final rawData = <Map<String, dynamic>>[
        {
          'id': 'notif-1',
          'profile_id': 'profile-1',
          'title': 'Test title',
          'body': 'Test body',
          'data': null,
          'is_read': false,
          'created_at': '2026-06-18T12:00:00Z',
        },
      ];

      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder(rawData, state);
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final result = await repository.getNotifications('profile-1');

      expect(result, hasLength(1));
      expect(result.first.id, 'notif-1');
      expect(result.first.title, 'Test title');
      expect(result.first.body, 'Test body');
      expect(result.first.isRead, false);

      expect(state.calls, contains('eq'));
      expect(state.eqFilters['profile_id'], 'profile-1');
      expect(state.calls, contains('order'));
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, false);
      expect(state.calls, contains('range'));
    });

    test('returns empty list when no notifications', () async {
      final fakeBuilder =
          FakePostgrestBuilder(<Map<String, dynamic>>[], BuilderState());
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final result = await repository.getNotifications('profile-1');

      expect(result, isEmpty);
    });
  });

  group('markAsRead', () {
    test('updates is_read on notification', () async {
      final state = BuilderState();
      final fakeBuilder =
          FakePostgrestBuilder(<Map<String, dynamic>>[], state);
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.update(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.markAsRead('notif-1');

      verify(() => mockQueryBuilder.update({'is_read': true})).called(1);
      expect(state.calls, contains('eq'));
      expect(state.eqFilters['id'], 'notif-1');
    });
  });

  group('markAllAsRead', () {
    test('updates is_read for all unread notifications of profile', () async {
      final state = BuilderState();
      final fakeBuilder =
          FakePostgrestBuilder(<Map<String, dynamic>>[], state);
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.update(any()))
          .thenAnswer((_) => fakeBuilder);

      await repository.markAllAsRead('profile-1');

      verify(() => mockQueryBuilder.update({'is_read': true})).called(1);
      expect(state.eqFilters['profile_id'], 'profile-1');
      expect(state.eqFilters['is_read'], false);
    });
  });

  group('getUnreadCount', () {
    test('returns count of unread notifications', () async {
      final rawData = <Map<String, dynamic>>[
        {'id': 'n1'},
        {'id': 'n2'},
        {'id': 'n3'},
      ];

      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder(rawData, state);
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final count = await repository.getUnreadCount('profile-1');

      expect(count, 3);
      expect(state.calls, contains('eq'));
      expect(state.eqFilters['profile_id'], 'profile-1');
    });

    test('returns 0 when no unread notifications', () async {
      final fakeBuilder =
          FakePostgrestBuilder(<Map<String, dynamic>>[], BuilderState());
      when(() => mockSupabase.from('notifications'))
          .thenAnswer((_) => mockQueryBuilder);
      when(() => mockQueryBuilder.select(any()))
          .thenAnswer((_) => fakeBuilder);

      final count = await repository.getUnreadCount('profile-1');

      expect(count, 0);
    });
  });

  group('dispatchNotification', () {
    test('calls send-notification edge function with correct body', () async {
      final mockFunctions = MockFunctionsClient();
      when(() => mockSupabase.functions).thenReturn(mockFunctions);
      when(
        () => mockFunctions.invoke('send-notification', body: any(named: 'body')),
      ).thenAnswer((_) async => FunctionResponse(data: {}, status: 200));

      await repository.dispatchNotification(
        recipientProfileId: 'profile-1',
        title: 'Test Title',
        body: 'Test Body',
        data: {'type': 'test', 'id': '123'},
      );

      verify(
        () => mockFunctions.invoke(
          'send-notification',
          body: {
            'recipient_profile_id': 'profile-1',
            'title': 'Test Title',
            'body': 'Test Body',
            'data': {'type': 'test', 'id': '123'},
          },
        ),
      ).called(1);
    });
  });
}
