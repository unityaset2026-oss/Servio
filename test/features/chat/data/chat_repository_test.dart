import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:servio/features/chat/domain/conversation.dart';
import 'package:servio/features/chat/domain/message.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}
class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class BuilderState {
  final List<String> calls = [];
  final Map<String, dynamic> eqFilters = {};
  String? orderBy;
  bool? orderAscending;
  int? rangeFrom;
  int? rangeTo;
}

class FakePostgrestBuilder extends Fake
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        PostgrestTransformBuilder<List<Map<String, dynamic>>> {
  FakePostgrestBuilder(this._data, this.state);
  final List<Map<String, dynamic>> _data;
  final BuilderState state;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(String column, Object value) {
    state.calls.add('eq');
    state.eqFilters[column] = value;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> order(String column,
      {bool ascending = false, bool nullsFirst = false, String? referencedTable}) {
    state.calls.add('order');
    state.orderBy = column;
    state.orderAscending = ascending;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> range(int from, int to,
      {String? referencedTable}) {
    state.calls.add('range');
    state.rangeFrom = from;
    state.rangeTo = to;
    return this;
  }

  @override
  PostgrestTransformBuilder<List<Map<String, dynamic>>> select([String columns = '*']) {
    state.calls.add('select');
    return this;
  }

  @override
  Future<U> then<U>(FutureOr<U> Function(List<Map<String, dynamic>>) onValue,
      {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

class FakeRpcBuilder extends Fake implements PostgrestFilterBuilder<dynamic> {
  FakeRpcBuilder(this._data);
  final dynamic _data;

  @override
  Future<U> then<U>(FutureOr<U> Function(dynamic) onValue, {Function? onError}) {
    return Future.value(onValue(_data));
  }
}

void main() {
  late ChatRepository repository;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockSupabaseQueryBuilder;

  setUp(() {
    mockSupabase = MockSupabaseClient();
    mockSupabaseQueryBuilder = MockSupabaseQueryBuilder();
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

  group('getCustomerConversations', () {
    test('calls select with correct filters and ordering', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tConversationMap], state);
      when(() => mockSupabase.from('conversations')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

      final result = await repository.getCustomerConversations('cust-1');

      verify(() => mockSupabase.from('conversations')).called(1);
      expect(state.eqFilters['customer_id'], 'cust-1');
      expect(state.orderBy, 'last_message_at');
      expect(state.orderAscending, isFalse);
      expect(result.length, 1);
      expect(result.first.id, 'conv-1');
    });
  });

  group('getMessages', () {
    test('calls select with conversation_id filter', () async {
      final state = BuilderState();
      final fakeBuilder = FakePostgrestBuilder([tMessageMap], state);
      when(() => mockSupabase.from('messages')).thenAnswer((_) => mockSupabaseQueryBuilder);
      when(() => mockSupabaseQueryBuilder.select(any())).thenAnswer((_) => fakeBuilder);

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
}
