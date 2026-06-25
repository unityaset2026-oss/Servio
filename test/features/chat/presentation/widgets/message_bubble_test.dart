import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/chat/domain/message.dart';
import 'package:servio/features/chat/presentation/widgets/message_bubble.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  testWidgets('shows deleted message placeholder', (tester) async {
    await tester.pumpWidget(
      wrap(
        MessageBubble(
          message: Message(
            id: 'msg-1',
            conversationId: 'conv-1',
            senderId: 'user-1',
            text: 'Hidden text',
            deletedAt: DateTime.parse('2026-06-10T12:00:00Z'),
            deletedBy: 'user-1',
          ),
          isMe: true,
        ),
      ),
    );

    expect(find.text('Bu mesaj silindi.'), findsOneWidget);
    expect(find.text('Hidden text'), findsNothing);
  });

  testWidgets('does not show actions for another user message', (tester) async {
    await tester.pumpWidget(
      wrap(
        MessageBubble(
          message: Message(
            id: 'msg-1',
            conversationId: 'conv-1',
            senderId: 'user-2',
            text: 'Merhaba',
            createdAt: DateTime.parse('2026-06-10T12:00:00Z'),
          ),
          isMe: false,
          onEdit: () {},
          onDelete: () {},
        ),
      ),
    );

    await tester.longPress(find.text('Merhaba'));
    await tester.pumpAndSettle();

    expect(find.text('Düzenle'), findsNothing);
    expect(find.text('Sil'), findsNothing);
  });
}
