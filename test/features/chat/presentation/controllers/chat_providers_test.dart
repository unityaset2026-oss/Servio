import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:servio/features/chat/domain/conversation_summary.dart';
import 'package:servio/features/chat/domain/message.dart';
import 'package:servio/features/chat/presentation/controllers/chat_providers.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late ChatController controller;
  late MockChatRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(PageRequest());
    registerFallbackValue(ConversationSummary(
      id: 'fake',
      customerId: 'fake',
      providerId: 'fake',
      otherPartyName: 'fake',
    ));
    registerFallbackValue(Message(
      id: 'fake',
      conversationId: 'fake',
      senderId: 'fake',
    ));
  });

  final testMessage = Message(
    id: 'msg-1',
    conversationId: 'conv-1',
    senderId: 'cust-1',
    text: 'Hello',
  );

  setUp(() {
    mockRepository = MockChatRepository();
    controller = ChatController(mockRepository);
  });

  group('ChatController', () {
    test('initial state has default values', () {
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.conversations, isEmpty);
      expect(controller.state.messages, isEmpty);
      expect(controller.state.error, isNull);
    });

    test('loadMessages loads on success', () async {
      final messages = [testMessage];
      when(
        () => mockRepository.getMessages(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => messages);

      await controller.loadMessages('conv-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.messages, messages);
    });

    test('sendChatMessage appends to messages list', () async {
      final newMsg = Message(
        id: 'msg-2',
        conversationId: 'conv-1',
        senderId: 'cust-1',
        text: 'New message',
      );
      when(
        () => mockRepository.sendChatMessage(
          conversationId: any(named: 'conversationId'),
          text: any(named: 'text'),
          imageUrl: any(named: 'imageUrl'),
        ),
      ).thenAnswer((_) async => newMsg);

      final result = await controller.sendChatMessage(
        conversationId: 'conv-1',
        text: 'New message',
      );

      expect(result, isNotNull);
      expect(result!.id, 'msg-2');
      expect(controller.state.messages.length, 1);
      expect(controller.state.messages.first.text, 'New message');
    });

    test('sendChatMessage sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.network, 'Net error');
      when(
        () => mockRepository.sendChatMessage(
          conversationId: any(named: 'conversationId'),
          text: any(named: 'text'),
          imageUrl: any(named: 'imageUrl'),
        ),
      ).thenThrow(exception);

      final result = await controller.sendChatMessage(
        conversationId: 'conv-1',
        text: 'Hello',
      );

      expect(result, isNull);
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });

    test('loadMessages sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.network, 'Net error');
      when(
        () => mockRepository.getMessages(
          any(),
          page: any(named: 'page'),
        ),
      ).thenThrow(exception);

      await controller.loadMessages('conv-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });
  });
}
