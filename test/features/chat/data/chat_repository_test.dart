import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/chat/data/chat_repository.dart';

import '../../../helpers/supabase_mocks.dart';

void main() {
  late ChatRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;
  late MockNotificationRepository mockNotificationRepo;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
    mockNotificationRepo = MockNotificationRepository();
    repository = ChatRepository(mockSupabase);
  });

  final tConversationMap = {
    'id': 'conv-1',
    'job_id': 'job-1',
    'customer_id': 'cust-1',
    'provider_id': 'prov-1',
    'last_message_text': 'Hello',
    'last_message_at': '2026-06-10T12:00:00Z',
    'created_at': '2026-06-09T12:00:00Z',
  };

  final tMessageMap = {
    'id': 'msg-1',
    'conversation_id': 'conv-1',
    'sender_id': 'cust-1',
    'text': 'Hello',
    'image_url': null,
    'is_read': false,
    'created_at': '2026-06-10T12:00:00Z',
  };

  group('getMessages', () {
    test('calls select with conversation_id filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tMessageMap], state);
      when(
        () => mockSupabase.from('messages'),
      ).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(
        () => mockSupabaseQueryBuilder.select(any()),
      ).thenAnswer((_) => fakeBuilder);

      final result = await repository.getMessages('conv-1');

      verify(() => mockSupabase.from('messages')).called(1);
      expect(state.eqFilters['conversation_id'], 'conv-1');
      expect(state.orderBy, 'created_at');
      expect(state.orderAscending, isFalse);
      expect(result.length, 1);
      expect(result.first.id, 'msg-1');
      expect(result.first.text, 'Hello');
    });
  });

  group('getOrCreateConversationForJob', () {
    test('calls RPC with correct parameters', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tConversationMap));

      final result = await repository.getOrCreateConversationForJob(
        jobId: 'job-1',
        providerId: 'prov-1',
      );

      verify(
        () => mockSupabase.rpc(
          'get_or_create_conversation_for_job',
          params: {'p_job_id': 'job-1', 'p_provider_id': 'prov-1'},
        ),
      ).called(1);
      expect(result.id, 'conv-1');
      expect(result.customerId, 'cust-1');
      expect(result.providerId, 'prov-1');
    });
  });

  group('markConversationRead', () {
    test('calls mark_conversation_read RPC', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(null));

      await repository.markConversationRead('conv-1');

      verify(
        () => mockSupabase.rpc(
          'mark_conversation_read',
          params: {'p_conversation_id': 'conv-1'},
        ),
      ).called(1);
    });
  });

  group('sendChatMessage', () {
    test('calls send_chat_message RPC with text', () async {
      final tMessageMap = {
        'id': 'msg-1',
        'conversation_id': 'conv-1',
        'sender_id': 'cust-1',
        'text': 'Hello',
        'image_url': null,
        'is_read': false,
        'created_at': '2026-06-10T12:00:00Z',
      };

      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tMessageMap));

      final result = await repository.sendChatMessage(
        conversationId: 'conv-1',
        text: 'Hello',
      );

      verify(
        () => mockSupabase.rpc(
          'send_chat_message',
          params: {
            'p_conversation_id': 'conv-1',
            'p_text': 'Hello',
            'p_image_url': null,
          },
        ),
      ).called(1);
      expect(result.id, 'msg-1');
      expect(result.text, 'Hello');
    });

    test('calls send_chat_message RPC with image_url', () async {
      final tMessageMap = {
        'id': 'msg-2',
        'conversation_id': 'conv-1',
        'sender_id': 'cust-1',
        'text': null,
        'image_url': 'https://r2.example.com/img.jpg',
        'is_read': false,
        'created_at': '2026-06-10T12:00:00Z',
      };

      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tMessageMap));

      final result = await repository.sendChatMessage(
        conversationId: 'conv-1',
        imageUrl: 'https://r2.example.com/img.jpg',
      );

      verify(
        () => mockSupabase.rpc(
          'send_chat_message',
          params: {
            'p_conversation_id': 'conv-1',
            'p_text': null,
            'p_image_url': 'https://r2.example.com/img.jpg',
          },
        ),
      ).called(1);
      expect(result.id, 'msg-2');
      expect(result.imageUrl, 'https://r2.example.com/img.jpg');
    });

    test('dispatches message notification to other participant', () async {
      final conversationBuilder = MockSupabaseQueryBuilder();
      final providerBuilder = MockSupabaseQueryBuilder();

      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(tMessageMap));
      when(
        () => mockSupabase.from('conversations'),
      ).thenAnswer((_) => conversationBuilder);
      when(() => conversationBuilder.select(any())).thenAnswer(
        (_) => FakePostgrestBuilder([
          {'customer_id': 'cust-1', 'provider_id': 'prov-1'},
        ], BuilderState()),
      );
      when(
        () => mockSupabase.from('provider_profiles'),
      ).thenAnswer((_) => providerBuilder);
      when(() => providerBuilder.select(any())).thenAnswer(
        (_) => FakePostgrestBuilder([
          {'profile_id': 'provider-profile-1'},
        ], BuilderState()),
      );
      when(
        () => mockNotificationRepo.dispatchNotification(
          recipientProfileId: any(named: 'recipientProfileId'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async {});

      final repo = ChatRepository(mockSupabase, mockNotificationRepo);

      await repo.sendChatMessage(conversationId: 'conv-1', text: 'Hello');

      verify(
        () => mockNotificationRepo.dispatchNotification(
          recipientProfileId: 'provider-profile-1',
          title: 'Yeni Mesaj',
          body: 'Hello',
          data: {
            'type': 'message',
            'conversation_id': 'conv-1',
            'message_id': 'msg-1',
          },
        ),
      ).called(1);
    });
  });

  group('updateMessage', () {
    test('calls update_chat_message RPC with correct params', () async {
      final updatedMessageMap = {
        ...tMessageMap,
        'text': 'Updated',
        'edited_at': '2026-06-10T12:05:00Z',
      };

      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(updatedMessageMap));

      final result = await repository.updateMessage(
        messageId: 'msg-1',
        text: 'Updated',
      );

      verify(
        () => mockSupabase.rpc(
          'update_chat_message',
          params: {'p_message_id': 'msg-1', 'p_text': 'Updated'},
        ),
      ).called(1);
      expect(result.id, 'msg-1');
      expect(result.text, 'Updated');
      expect(result.editedAt, isNotNull);
    });
  });

  group('deleteMessage', () {
    test('calls delete_chat_message RPC with correct params', () async {
      final deletedMessageMap = {
        ...tMessageMap,
        'deleted_at': '2026-06-10T12:06:00Z',
        'deleted_by': 'cust-1',
      };

      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(deletedMessageMap));

      final result = await repository.deleteMessage(messageId: 'msg-1');

      verify(
        () => mockSupabase.rpc(
          'delete_chat_message',
          params: {'p_message_id': 'msg-1'},
        ),
      ).called(1);
      expect(result.id, 'msg-1');
      expect(result.deletedAt, isNotNull);
      expect(result.deletedBy, 'cust-1');
    });
  });

  group('deleteConversationForMe', () {
    test('calls delete_conversation_for_me RPC with correct params', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder(null));

      await repository.deleteConversationForMe(conversationId: 'conv-1');

      verify(
        () => mockSupabase.rpc(
          'delete_conversation_for_me',
          params: {'p_conversation_id': 'conv-1'},
        ),
      ).called(1);
    });
  });

  group('getMyConversations', () {
    final tSummaryMap = {
      'id': 'conv-1',
      'job_id': 'job-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'other_party_name': 'Ahmet Usta',
      'other_party_avatar_url': null,
      'last_message_text': 'Merhaba',
      'last_message_at': '2026-06-10T12:00:00Z',
      'unread_count': 2,
      'created_at': '2026-06-09T12:00:00Z',
    };

    test('calls get_my_conversations RPC with correct params', () async {
      when(
        () => mockSupabase.rpc(any(), params: any(named: 'params')),
      ).thenAnswer((_) => FakeRpcBuilder([tSummaryMap]));

      final result = await repository.getMyConversations(
        role: 'customer',
        profileId: 'cust-1',
      );

      verify(
        () => mockSupabase.rpc(
          'get_my_conversations',
          params: {
            'p_role': 'customer',
            'p_profile_id': 'cust-1',
            'p_from': 0,
            'p_to': 19,
          },
        ),
      ).called(1);
      expect(result, hasLength(1));
      expect(result.first.otherPartyName, 'Ahmet Usta');
      expect(result.first.unreadCount, 2);
    });
  });
}
