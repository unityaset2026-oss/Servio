import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/catalog/presentation/screens/provider_home_screen.dart';
import 'package:servio/features/chat/data/chat_repository.dart';
import 'package:servio/features/chat/domain/conversation_summary.dart';
import 'package:servio/features/chat/presentation/controllers/chat_providers.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

import '../../../../helpers/test_helpers.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockChatRepository mockChatRepo;

  setUp(() {
    mockChatRepo = MockChatRepository();

    when(
      () => mockChatRepo.getMyConversations(
        role: any(named: 'role'),
        profileId: any(named: 'profileId'),
      ),
    ).thenAnswer((_) async => <ConversationSummary>[]);
  });

  Widget wrap({int? navIndex}) {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => MockAuthController(role: UserRole.provider),
        ),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: UserRole.provider),
        ),
        chatRepositoryProvider.overrideWithValue(mockChatRepo),
        if (navIndex != null)
          providerNavIndexProvider.overrideWith((ref) => navIndex),
      ],
      child: const MaterialApp(home: ProviderHomeScreen()),
    );
  }

  group('ProviderHomeScreen messages tab', () {
    testWidgets('renders ConversationsScreen when nav index is 4', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(navIndex: 4));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Mesajlar'), findsOneWidget);
    });

    testWidgets('shows empty message when no conversations', (tester) async {
      when(
        () => mockChatRepo.getMyConversations(
          role: any(named: 'role'),
          profileId: any(named: 'profileId'),
        ),
      ).thenAnswer((_) async => <ConversationSummary>[]);

      await tester.pumpWidget(wrap(navIndex: 4));
      await tester.pumpAndSettle();

      expect(
        find.text('Henüz mesajlaşmanız bulunmuyor.'),
        findsOneWidget,
      );
    });
  });
}
