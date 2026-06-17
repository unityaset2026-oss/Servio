import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/chat/domain/conversation.dart';

void main() {
  group('Conversation', () {
    final fullJson = {
      'id': 'conv-1',
      'job_id': 'job-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'last_message_text': 'Hello, is this available?',
      'last_message_at': '2026-06-10T12:00:00Z',
      'created_at': '2026-06-09T12:00:00Z',
    };

    test('fromJson parses full conversation', () {
      final conv = Conversation.fromJson(fullJson);

      expect(conv.id, 'conv-1');
      expect(conv.jobId, 'job-1');
      expect(conv.customerId, 'cust-1');
      expect(conv.providerId, 'prov-1');
      expect(conv.lastMessageText, 'Hello, is this available?');
      expect(conv.lastMessageAt, DateTime.utc(2026, 6, 10, 12));
      expect(conv.createdAt, DateTime.utc(2026, 6, 9, 12));
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'conv-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
      };

      final conv = Conversation.fromJson(minimalJson);

      expect(conv.jobId, isNull);
      expect(conv.lastMessageText, isNull);
      expect(conv.lastMessageAt, isNull);
      expect(conv.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final conv = Conversation.fromJson(fullJson);

      expect(conv.jobId, 'job-1');
      expect(conv.customerId, 'cust-1');
      expect(conv.lastMessageText, 'Hello, is this available?');
      expect(conv.lastMessageAt, isNotNull);
    });

    test('toJson includes all fields', () {
      final conv = Conversation(
        id: 'conv-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
        jobId: 'job-1',
      );

      final json = conv.toJson();

      expect(json['id'], 'conv-1');
      expect(json['customer_id'], 'cust-1');
      expect(json['provider_id'], 'prov-1');
      expect(json['job_id'], 'job-1');
    });
  });
}
