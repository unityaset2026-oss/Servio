import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/data/page_request.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:servio/features/chat/domain/conversation.dart';
import 'package:servio/features/chat/domain/message.dart';
import 'package:servio/features/chat/presentation/controllers/chat_providers.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late ChatController controller;
  late MockChatRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(PageRequest());
    registerFallbackValue(Conversation(
      id: 'fake',
      customerId: 'fake',
      providerId: 'fake',
    ));
    registerFallbackValue(Message(
      id: 'fake',
      conversationId: 'fake',
      senderId: 'fake',
    ));
  });

  final testConversation = Conversation(
    id: 'conv-1',
    customerId: 'cust-1',
    providerId: 'prov-1',
  );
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

    test('loadCustomerConversations loads on success', () async {
      final conversations = [testConversation];
      when(
        () => mockRepository.getCustomerConversations(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => conversations);

      await controller.loadCustomerConversations('cust-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.conversations, conversations);
    });

    test('loadProviderConversations loads on success', () async {
      final conversations = [testConversation];
      when(
        () => mockRepository.getProviderConversations(
          any(),
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => conversations);

      await controller.loadProviderConversations('prov-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.conversations, conversations);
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

    test('sendMessage appends to messages list', () async {
      final newMsg = Message(
        id: 'msg-2',
        conversationId: 'conv-1',
        senderId: 'cust-1',
        text: 'New message',
      );
      when(() => mockRepository.sendMessage(any()))
          .thenAnswer((_) async => newMsg);

      final result = await controller.sendMessage(newMsg);

      expect(result, isNotNull);
      expect(result!.id, 'msg-2');
      expect(controller.state.messages.length, 1);
      expect(controller.state.messages.first.text, 'New message');
    });

    test('sendMessage sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.network, 'Net error');
      when(() => mockRepository.sendMessage(any())).thenThrow(exception);

      final result = await controller.sendMessage(testMessage);

      expect(result, isNull);
      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });

    test('loadCustomerConversations sets error on failure', () async {
      final exception =
          RepositoryException(RepositoryFailureType.network, 'Net error');
      when(
        () => mockRepository.getCustomerConversations(
          any(),
          page: any(named: 'page'),
        ),
      ).thenThrow(exception);

      await controller.loadCustomerConversations('cust-1');

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.error, isNotNull);
    });
  });
}
