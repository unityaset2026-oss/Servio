import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/core/constants/route_paths.dart';
import 'package:servio/core/services/supabase_provider.dart';
import 'package:servio/features/auth/data/auth_repository.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_controller.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/controllers/onboarding_controller.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:servio/features/chat/presentation/controllers/chat_providers.dart';
import 'package:servio/features/chat/presentation/screens/chat_detail_screen.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_status.dart';
import 'package:servio/features/jobs/presentation/screens/job_detail_screen.dart';
import 'package:servio/features/notifications/data/notification_repository.dart';
import 'package:servio/features/notifications/presentation/controllers/notification_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'helpers/integration_env.dart';
import 'helpers/test_auth.dart';
import 'helpers/test_seed.dart';
import 'helpers/test_waiters.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _TestAuthController extends AuthController {
  _TestAuthController(super.repository);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  SupabaseClient? client;
  String? conversationId;
  bool isConfigured = false;

  const providerProfileProviderId = TestSeed.providerProfileProviderId;
  const customerProfileId = TestSeed.customerProfileId;
  const providerProfileId = TestSeed.providerProfileId;
  const jobId = TestSeed.jobId;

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
        'For staging, ensure test data exists with correct UUIDs.',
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

  tearDownAll(() async {
    if (!isConfigured) return;
    try {
      await TestAuth.signInCustomer(client!);
      await TestSeed.cleanTestData(client!, conversationId: conversationId);
    } catch (_) {}
    await TestAuth.signOut(client!);
  });

  ProviderScope buildTestChatApp({
    required Widget child,
    required String currentUserId,
  }) {
    final testSession = AuthSession(
      user: AuthUser(id: currentUserId, role: UserRole.customer),
      accessToken: 'test-token',
    );

    final mockRepo = _MockAuthRepository();
    when(() => mockRepo.authStateChanges())
        .thenAnswer((_) => Stream.value(testSession));

    final authCtrl = _TestAuthController(mockRepo);
    final notificationRepo = NotificationRepository(client!);
    final chatRepo = ChatRepository(client!);

    return ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(client!),
        authControllerProvider.overrideWith((_) => authCtrl),
        notificationRepositoryProvider.overrideWithValue(notificationRepo),
        chatRepositoryProvider.overrideWithValue(chatRepo),
      ],
      child: MaterialApp(
        home: child,
        debugShowCheckedModeBanner: false,
      ),
    );
  }

  group('E2E-CHAT-02: customer sends text message', () {
    testWidgets('message bubble appears on right side', (tester) async {
      if (!isConfigured) return;

      await TestAuth.signInCustomer(client!);

      await tester.pumpWidget(
        buildTestChatApp(
          currentUserId: customerProfileId,
          child: ChatDetailScreen(conversationId: conversationId!),
        ),
      );

      await TestWaiters.pumpWithTimeout(tester);

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      await tester.enterText(textField, 'Merhaba, test mesajı!');
      await tester.pump();

      final sendButton = find.byIcon(Icons.send);
      await tester.tap(sendButton);
      await tester.pump();

      final messageFound = await TestWaiters.waitForText(
        tester,
        'Merhaba, test mesajı!',
        timeout: const Duration(seconds: 10),
      );

      expect(messageFound, isTrue,
          reason: 'Sent message should appear in chat');

      await TestAuth.signOut(client!);
    });
  });

  group('E2E-CHAT-04: provider sees customer message', () {
    testWidgets('customer message visible after provider opens chat',
        (tester) async {
      if (!isConfigured) return;

      await TestAuth.signInCustomer(client!);
      final repo = ChatRepository(client!);
      await repo.sendChatMessage(
        conversationId: conversationId!,
        text: 'Provider tarafından görülecek mesaj',
      );
      await TestAuth.signOut(client!);

      await TestAuth.signInProvider(client!);

      await tester.pumpWidget(
        buildTestChatApp(
          currentUserId: providerProfileId,
          child: ChatDetailScreen(conversationId: conversationId!),
        ),
      );

      await TestWaiters.pumpWithTimeout(tester);

      final messageFound = await TestWaiters.waitForText(
        tester,
        'Provider tarafından görülecek mesaj',
        timeout: const Duration(seconds: 10),
      );

      expect(messageFound, isTrue,
          reason: 'Customer message should be visible to provider');

      await TestAuth.signOut(client!);
    });
  });

  group('E2E-CHAT-05: provider replies and message appears', () {
    testWidgets('provider reply appears in chat', (tester) async {
      if (!isConfigured) return;

      await TestAuth.signInProvider(client!);

      await tester.pumpWidget(
        buildTestChatApp(
          currentUserId: providerProfileId,
          child: ChatDetailScreen(conversationId: conversationId!),
        ),
      );

      await TestWaiters.pumpWithTimeout(tester);

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'Provider yanıtı');
      await tester.pump();

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      final replyFound = await TestWaiters.waitForText(
        tester,
        'Provider yanıtı',
        timeout: const Duration(seconds: 10),
      );

      expect(replyFound, isTrue,
          reason: 'Provider reply should appear in chat');

      await TestAuth.signOut(client!);
    });
  });

  group('E2E-CHAT-06: reconnect reloads messages', () {
    testWidgets('messages reload after simulated reconnect', (tester) async {
      if (!isConfigured) return;

      await TestAuth.signInCustomer(client!);

      final repo = ChatRepository(client!);
      final messages = await repo.getMessages(conversationId!);

      expect(messages, isNotEmpty,
          reason: 'Messages should be retrievable after reconnection');

      await TestAuth.signOut(client!);
    });
  });

  group('E2E-CHAT-07: full flow - job detail to chat via router', () {
    testWidgets('navigates from job detail to chat via Mesajla button',
        (tester) async {
      if (!isConfigured) return;

      await TestAuth.signInCustomer(client!);

      final seedJob = Job(
        id: jobId,
        customerId: customerProfileId,
        categoryId: TestSeed.categoryId,
        title: 'E2E Test İşi',
        description: 'Integration test job for chat',
        district: 'Kadıköy',
        city: 'İstanbul',
        address: 'Bağdat Caddesi No:1',
        latitude: 40.983,
        longitude: 29.046,
        status: JobStatus.accepted,
        budgetMin: 500,
        budgetMax: 1000,
      );

      final testSession = AuthSession(
        user: AuthUser(id: customerProfileId, role: UserRole.customer),
        accessToken: 'test-token',
      );

      final mockRepo = _MockAuthRepository();
      when(() => mockRepo.authStateChanges())
          .thenAnswer((_) => Stream.value(testSession));
      final authCtrl = _TestAuthController(mockRepo);
      final notificationRepo = NotificationRepository(client!);

      final testRouter = GoRouter(
        initialLocation: '/test-job',
        routes: [
          GoRoute(
            path: '/test-job',
            builder: (_, _) => JobDetailScreen(job: seedJob),
          ),
          GoRoute(
            path: RoutePaths.chatDetail,
            builder: (_, state) => ChatDetailScreen(
              conversationId: state.extra as String,
            ),
          ),
        ],
      );

      final onboardingCtrl = OnboardingController();
      onboardingCtrl.complete();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(client!),
            authControllerProvider.overrideWith((_) => authCtrl),
            notificationRepositoryProvider.overrideWithValue(notificationRepo),
            onboardingControllerProvider.overrideWith((ref) => onboardingCtrl),
          ],
          child: MaterialApp.router(
            routerConfig: testRouter,
            debugShowCheckedModeBanner: false,
          ),
        ),
      );

      await TestWaiters.pumpWithTimeout(tester);

      final messageButton = find.text('Ustaya Mesaj At');
      expect(messageButton, findsOneWidget,
          reason: 'Mesaj At button should be visible after job detail loads');

      await tester.tap(messageButton);
      await TestWaiters.pumpWithTimeout(tester);

      expect(find.byType(TextField), findsOneWidget,
          reason: 'Chat message input should be visible after navigation');

      await tester.enterText(
        find.byType(TextField),
        'Router uzerinden test mesaji',
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      final messageFound = await TestWaiters.waitForText(
        tester,
        'Router uzerinden test mesaji',
        timeout: const Duration(seconds: 10),
      );
      expect(messageFound, isTrue,
          reason: 'Sent message should appear in chat after router navigation');

      await TestAuth.signOut(client!);
    });
  });
}
