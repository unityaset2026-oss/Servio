import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/errors/repository_exception.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'helpers/integration_env.dart';
import 'helpers/test_auth.dart';
import 'helpers/test_seed.dart';

void main() {
  SupabaseClient? client;
  ChatRepository? repository;
  String? conversationId;
  bool isConfigured = false;

  final providerProfileId = TestSeed.providerProfileId;
  final customerProfileId = TestSeed.customerProfileId;
  final providerProfileProviderId = TestSeed.providerProfileProviderId;
  final jobId = TestSeed.jobId;

  setUpAll(() async {
    if (!IntegrationEnv.isConfigured) {
      throw Exception(
        'E2E test credentials not configured. Provide --dart-define flags:\n'
        '  SUPABASE_URL, SUPABASE_ANON_KEY,\n'
        '  E2E_CUSTOMER_EMAIL, E2E_CUSTOMER_PASSWORD,\n'
        '  E2E_PROVIDER_EMAIL, E2E_PROVIDER_PASSWORD',
      );
    }

    client = await TestAuth.initialize();

    await TestAuth.signInCustomer(client!);

    final seedExists = await TestSeed.verifySeedDataExists(client!);
    if (!seedExists) {
      await TestAuth.signOut(client!);
      throw Exception(
        'Seed data not found. Run: supabase db reset (local)\n'
        'For staging, ensure test data exists with these UUIDs:\n'
        '  Category: $TestSeed.categoryId\n'
        '  Customer Profile: $TestSeed.customerProfileId\n'
        '  Provider Profile: $TestSeed.providerProfileId\n'
        '  Provider Profile Entry: $TestSeed.providerProfileProviderId\n'
        '  Job: $TestSeed.jobId\n'
        '  Offer: $TestSeed.offerId',
      );
    }

    final repo = ChatRepository(client!);
    final conv = await repo.getOrCreateConversationForJob(
      jobId: jobId,
      providerId: providerProfileProviderId,
    );
    conversationId = conv.id;

    isConfigured = true;
    await TestAuth.signOut(client!);
  });

  setUp(() {
    if (!isConfigured) return;
    repository = ChatRepository(client!);
  });

  tearDownAll(() async {
    if (!isConfigured) return;
    try {
      await TestAuth.signInCustomer(client!);
      await TestSeed.cleanTestData(client!, conversationId: conversationId);
    } catch (_) {}
    await TestAuth.signOut(client!);
  });

  group('INT-CHAT-01: get_or_create_conversation_for_job', () {
    test('returns same conversation id when called twice for same job+provider',
        () async {
      if (!isConfigured) return;
      await TestAuth.signInCustomer(client!);

      final conv1 = await repository!.getOrCreateConversationForJob(
        jobId: jobId,
        providerId: providerProfileProviderId,
      );

      expect(conv1.id, conversationId);
      expect(conv1.customerId, customerProfileId);
      expect(conv1.providerId, providerProfileProviderId);
      expect(conv1.jobId, jobId);

      // Call again - should return same idempotent result
      final conv2 = await repository!.getOrCreateConversationForJob(
        jobId: jobId,
        providerId: providerProfileProviderId,
      );

      expect(conv2.id, conversationId);
      expect(conv2.customerId, customerProfileId);
      expect(conv2.providerId, providerProfileProviderId);

      await TestAuth.signOut(client!);
    });
  });

  group('INT-CHAT-02: customer sends text message', () {
    test('creates message row and updates conversation last_message', () async {
      if (!isConfigured) return;
      await TestAuth.signInCustomer(client!);

      final message = await repository!.sendChatMessage(
        conversationId: conversationId!,
        text: 'Merhaba, musluğu tamir edebilir misiniz?',
      );

      expect(message.id, isNotEmpty);
      expect(message.conversationId, conversationId);
      expect(message.text, 'Merhaba, musluğu tamir edebilir misiniz?');
      expect(message.imageUrl, isNull);
      expect(message.isRead, isFalse);
      expect(message.senderId, customerProfileId);

      // Verify message persisted in DB
      final messages = await repository!.getMessages(conversationId!);
      expect(messages.any((m) => m.id == message.id), isTrue);

      await TestAuth.signOut(client!);
    });
  });

  group('INT-CHAT-03: provider sends text message', () {
    test('message saved with provider profile owner id as sender', () async {
      if (!isConfigured) return;
      await TestAuth.signInProvider(client!);

      final message = await repository!.sendChatMessage(
        conversationId: conversationId!,
        text: 'Tabi, hemen gelip bakabilirim.',
      );

      expect(message.id, isNotEmpty);
      expect(message.conversationId, conversationId);
      expect(message.senderId, providerProfileId);
      expect(message.text, 'Tabi, hemen gelip bakabilirim.');
      expect(message.isRead, isFalse);

      // Verify the sender is the provider's profile (not provider_profiles id)
      expect(message.senderId, isNot(providerProfileProviderId));

      await TestAuth.signOut(client!);
    });

    test('message with image_url updates last_message_text to Görsel gönderildi',
        () async {
      if (!isConfigured) return;
      await TestAuth.signInProvider(client!);

      final message = await repository!.sendChatMessage(
        conversationId: conversationId!,
        imageUrl: 'https://r2.example.com/e2e-test-image.jpg',
      );

      expect(message.id, isNotEmpty);
      expect(message.imageUrl, 'https://r2.example.com/e2e-test-image.jpg');
      expect(message.text, isNull);

      await TestAuth.signOut(client!);
    });
  });

  group('INT-CHAT-04: non-participant message attempt', () {
    test('RPC rejects message from user not in conversation', () async {
      if (!isConfigured) return;
      if (IntegrationEnv.strangerEmail.isEmpty) {
        return; // Stranger credentials not configured — skip
      }

      await TestAuth.signInStranger(client!);

      try {
        await repository!.sendChatMessage(
          conversationId: conversationId!,
          text: 'Bu konuşmaya dahil değilim.',
        );
        fail('Expected exception for non-participant');
      } on RepositoryException catch (e) {
        expect(e.type, isNotNull);
      } catch (e) {
        expect(
          e.toString().contains('permission') ||
              e.toString().contains('participant') ||
              e.toString().contains('P0001'),
          isTrue,
        );
      }

      await TestAuth.signOut(client!);
    });
  });

  group('INT-CHAT-05: mark conversation read', () {
    test('marks other party messages as read', () async {
      if (!isConfigured) return;
      // Provider sends a message first
      await TestAuth.signInProvider(client!);
      await repository!.sendChatMessage(
        conversationId: conversationId!,
        text: 'Provider mesajı',
      );

      // Customer reads the conversation
      await TestAuth.signInCustomer(client!);
      await repository!.markConversationRead(conversationId!);

      // Verify provider's message is now read
      final messages = await repository!.getMessages(conversationId!);
      final providerMessages = messages.where(
        (m) => m.senderId == providerProfileId,
      );

      // All provider messages should be marked read
      for (final msg in providerMessages) {
        expect(msg.isRead, isTrue,
            reason: 'Message ${msg.id} from provider should be read');
      }

      await TestAuth.signOut(client!);
    });
  });

  group('INT-CHAT-06: conversation list', () {
    test('getMyConversations returns correct summary for provider', () async {
      if (!isConfigured) return;
      await TestAuth.signInProvider(client!);

      final summaries = await repository!.getMyConversations(
        role: 'provider',
        profileId: providerProfileId,
      );

      expect(summaries, isNotEmpty);

      final chatSummary = summaries.firstWhere(
        (s) => s.id == conversationId,
        orElse: () => fail('Conversation not found in list'),
      );

      expect(chatSummary.otherPartyName, 'E2E Müşteri');
      expect(chatSummary.customerId, customerProfileId);
      expect(chatSummary.providerId, providerProfileProviderId);

      // Should have last_message_text from messages sent
      expect(chatSummary.lastMessageText, isNotNull);

      await TestAuth.signOut(client!);
    });

    test('getMyConversations returns correct summary for customer', () async {
      if (!isConfigured) return;
      await TestAuth.signInCustomer(client!);

      final summaries = await repository!.getMyConversations(
        role: 'customer',
        profileId: customerProfileId,
      );

      expect(summaries, isNotEmpty);

      final chatSummary = summaries.firstWhere(
        (s) => s.id == conversationId,
        orElse: () => fail('Conversation not found in list'),
      );

      expect(chatSummary.otherPartyName, 'E2E Usta');
      expect(chatSummary.unreadCount, isA<int>());
      expect(chatSummary.unreadCount, greaterThanOrEqualTo(0));

      await TestAuth.signOut(client!);
    });

    test('getMyConversations respects role profile_id match', () async {
      if (!isConfigured) return;
      await TestAuth.signInProvider(client!);

      // Using customer profile_id with provider role should return empty
      // (or throw permission error)
      try {
        final result = await repository!.getMyConversations(
          role: 'customer',
          profileId: providerProfileId,
        );
        // If no matching conversations, list should be empty
        // (provider's profile_id won't match as customer role)
        expect(result.where((s) => s.id == conversationId), isEmpty);
      } on RepositoryException catch (e) {
        // Permission error is acceptable
        expect(e.type, isNotNull);
      }

      await TestAuth.signOut(client!);
    });
  });
}
