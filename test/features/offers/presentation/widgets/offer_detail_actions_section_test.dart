import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/chat/domain/conversation.dart';
import 'package:servio/features/chat/presentation/controllers/conversation_bootstrap_controller.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';
import 'package:servio/features/offers/presentation/widgets/offer_detail_actions_section.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

import '../../../../helpers/test_helpers.dart';

class MockConversationBootstrapController
    extends StateNotifier<AsyncValue<Conversation?>>
    with Mock
    implements ConversationBootstrapController {
  MockConversationBootstrapController() : super(const AsyncValue.data(null));

  void emit(AsyncValue<Conversation?> value) {
    state = value;
  }
}

void main() {
  late MockConversationBootstrapController mockConvoCtrl;

  final testOffer = Offer(
    id: 'offer-1',
    jobId: 'job-1',
    providerId: 'prov-1',
    price: 500.0,
    status: OfferStatus.accepted,
  );

  setUp(() {
    mockConvoCtrl = MockConversationBootstrapController();

    when(
      () => mockConvoCtrl.openConversation(
        jobId: any(named: 'jobId'),
        providerId: any(named: 'providerId'),
      ),
    ).thenAnswer((_) async => null);
  });

  Widget wrap(Widget widget, {UserRole role = UserRole.customer}) {
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => widget)],
    );

    return ProviderScope(
      overrides: [
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: role),
        ),
        conversationBootstrapControllerProvider.overrideWith(
          (ref) => mockConvoCtrl,
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  group('OfferDetailActionsSection', () {
    testWidgets('shows Müşteriye Mesaj At when provider role', (tester) async {
      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Müşteriye Mesaj At'), findsOneWidget);
      expect(find.text('Ustaya Mesaj At'), findsNothing);
    });

    testWidgets('shows Ustaya Mesaj At when customer role', (tester) async {
      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.customer,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ustaya Mesaj At'), findsOneWidget);
      expect(find.text('Müşteriye Mesaj At'), findsNothing);
    });

    testWidgets('calls openConversation with correct params when tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Müşteriye Mesaj At'));
      await tester.pump();

      verify(
        () => mockConvoCtrl.openConversation(
          jobId: testOffer.jobId,
          providerId: testOffer.providerId,
        ),
      ).called(1);
    });

    testWidgets('shows loading state while opening conversation', (
      tester,
    ) async {
      final completer = Completer<Conversation?>();

      when(
        () => mockConvoCtrl.openConversation(
          jobId: any(named: 'jobId'),
          providerId: any(named: 'providerId'),
        ),
      ).thenAnswer((_) {
        mockConvoCtrl.emit(const AsyncValue.loading());
        return completer.future.whenComplete(
          () => mockConvoCtrl.emit(const AsyncValue.data(null)),
        );
      });

      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Müşteriye Mesaj At'));
      await tester.pump();

      expect(find.text('Açılıyor...'), findsOneWidget);

      completer.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets('shows snackbar when conversation fails to open', (
      tester,
    ) async {
      when(
        () => mockConvoCtrl.openConversation(
          jobId: any(named: 'jobId'),
          providerId: any(named: 'providerId'),
        ),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Müşteriye Mesaj At'));
      await tester.pumpAndSettle();

      expect(find.text('Mesajlaşma başlatılamadı.'), findsOneWidget);
    });

    testWidgets('navigates to chat detail on successful open', (tester) async {
      final conversation = Conversation(
        id: 'conv-success',
        jobId: 'job-1',
        customerId: 'cust-1',
        providerId: 'prov-1',
      );

      when(
        () => mockConvoCtrl.openConversation(
          jobId: any(named: 'jobId'),
          providerId: any(named: 'providerId'),
        ),
      ).thenAnswer((_) async => conversation);

      await tester.pumpWidget(
        wrap(
          Scaffold(body: OfferDetailActionsSection(offer: testOffer)),
          role: UserRole.provider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Müşteriye Mesaj At'));
      await tester.pumpAndSettle();

      expect(find.text('Mesajlaşma başlatılamadı.'), findsNothing);
    });
  });
}
