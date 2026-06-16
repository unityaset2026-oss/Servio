import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/chat/domain/message.dart';

void main() {
  group('Message', () {
    final fullJson = {
      'id': 'msg-1',
      'conversation_id': 'conv-1',
      'sender_id': 'user-1',
      'text': 'Hello, is this available?',
      'image_url': 'https://example.com/image.jpg',
      'is_read': true,
      'created_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full message', () {
      final msg = Message.fromJson(fullJson);

      expect(msg.id, 'msg-1');
      expect(msg.conversationId, 'conv-1');
      expect(msg.senderId, 'user-1');
      expect(msg.text, 'Hello, is this available?');
      expect(msg.imageUrl, 'https://example.com/image.jpg');
      expect(msg.isRead, isTrue);
      expect(msg.createdAt, DateTime.utc(2026, 6, 10, 12));
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'msg-2',
        'conversation_id': 'conv-2',
        'sender_id': 'user-2',
      };

      final msg = Message.fromJson(minimalJson);

      expect(msg.text, isNull);
      expect(msg.imageUrl, isNull);
      expect(msg.isRead, isFalse); // default
      expect(msg.createdAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final msg = Message.fromJson(fullJson);

      expect(msg.conversationId, 'conv-1');
      expect(msg.senderId, 'user-1');
      expect(msg.imageUrl, 'https://example.com/image.jpg');
      expect(msg.isRead, isTrue);
    });

    test('toJson includes all fields', () {
      final msg = Message(
        id: 'msg-1',
        conversationId: 'conv-1',
        senderId: 'user-1',
        text: 'Hello',
      );

      final json = msg.toJson();

      expect(json['id'], 'msg-1');
      expect(json['text'], 'Hello');
      expect(json['is_read'], false);
    });
  });
}
