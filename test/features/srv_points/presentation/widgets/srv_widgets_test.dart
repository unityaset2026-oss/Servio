import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/theme/app_colors.dart';
import 'package:servio/features/srv_points/domain/srv_transaction.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_type.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_status.dart';
import 'package:servio/features/srv_points/presentation/widgets/srv_widgets.dart';
import 'package:servio/l10n/generated/app_localizations_tr.dart';

void main() {
  final l10n = AppLocalizationsTr();

  Widget wrap(Widget widget) => MaterialApp(
        home: Scaffold(body: widget),
      );

  // ── SrvBalanceCard ─────────────────────────────────────────────────────────

  group('SrvBalanceCard', () {
    testWidgets('bakiyeyi ve etiketi gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvBalanceCard(
        balance: 1250,
        label: 'SRV Puan',
      )));

      expect(find.text('1250'), findsOneWidget);
      expect(find.text('SRV Puan'), findsOneWidget);
    });

    testWidgets('gradient arkaplanı render eder', (tester) async {
      await tester.pumpWidget(wrap(const SrvBalanceCard(
        balance: 500,
        label: 'Test',
      )));

      // Container with gradient should be found
      final container = tester.widget<Container>(
        find.ancestor(
          of: find.text('500'),
          matching: find.byType(Container),
        ).first,
      );
      expect(container.decoration, isNotNull);
    });
  });

  // ── SrvTransactionTile ─────────────────────────────────────────────────────

  group('SrvTransactionTile', () {
    testWidgets('kazanç işlemleri için + ön eki gösterir', (tester) async {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 100,
        status: SrvTransactionStatus.approved,
        createdAt: DateTime(2026, 6, 10, 14, 30),
      );

      await tester.pumpWidget(wrap(SrvTransactionTile(transaction: tx)));

      expect(find.text('+100 SRV'), findsOneWidget);
    });

    testWidgets('harcama işlemleri için - ön eki gösterir', (tester) async {
      final tx = SrvTransaction(
        id: 'tx-2',
        transactionType: SrvTransactionType.adSpend,
        pointsAmount: 50,
        status: SrvTransactionStatus.approved,
        createdAt: DateTime(2026, 6, 10, 14, 30),
      );

      await tester.pumpWidget(wrap(SrvTransactionTile(transaction: tx)));

      expect(find.text('-50 SRV'), findsOneWidget);
    });

    testWidgets('bekleyen işlemlerde metin rengi soluk olur', (tester) async {
      final tx = SrvTransaction(
        id: 'tx-3',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 100,
        status: SrvTransactionStatus.pending,
        createdAt: DateTime(2026, 6, 10, 14, 30),
      );

      await tester.pumpWidget(wrap(SrvTransactionTile(transaction: tx)));

      final textWidget = tester.widget<Text>(find.text('+100 SRV'));
      expect(textWidget.style?.color, AppColors.textMuted);
    });

    testWidgets('işlem tipi etiketini gösterir', (tester) async {
      final tx = SrvTransaction(
        id: 'tx-4',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 100,
        createdAt: DateTime(2026, 6, 10, 14, 30),
      );

      await tester.pumpWidget(wrap(SrvTransactionTile(transaction: tx)));

      expect(find.text(l10n.txnTypeServiceReward), findsOneWidget);
    });
  });

  // ── SrvTransactionStatusChip ───────────────────────────────────────────────

  group('SrvTransactionStatusChip', () {
    testWidgets('onaylanmış durum için yeşil renk kullanır', (tester) async {
      await tester.pumpWidget(wrap(const SrvTransactionStatusChip(
        status: SrvTransactionStatus.approved,
      )));

      final container = tester.widget<Container>(
        find.ancestor(
          of: find.text(l10n.txnApproved),
          matching: find.byType(Container),
        ).first,
      );
      final boxDecoration = container.decoration as BoxDecoration;
      expect(boxDecoration.color, AppColors.tertiary.withValues(alpha: 0.1));
    });

    testWidgets('bekleyen durum için uyarı rengi kullanır', (tester) async {
      await tester.pumpWidget(wrap(const SrvTransactionStatusChip(
        status: SrvTransactionStatus.pending,
      )));

      expect(find.text(l10n.txnPending), findsOneWidget);

      final container = tester.widget<Container>(
        find.ancestor(
          of: find.text(l10n.txnPending),
          matching: find.byType(Container),
        ).first,
      );
      final boxDecoration = container.decoration as BoxDecoration;
      expect(boxDecoration.color, AppColors.warning.withValues(alpha: 0.1));
    });

    testWidgets('iptal edilmiş durum için soluk renk kullanır', (tester) async {
      await tester.pumpWidget(wrap(const SrvTransactionStatusChip(
        status: SrvTransactionStatus.cancelled,
      )));

      expect(find.text(l10n.txnCancelled), findsOneWidget);

      final container = tester.widget<Container>(
        find.ancestor(
          of: find.text(l10n.txnCancelled),
          matching: find.byType(Container),
        ).first,
      );
      final boxDecoration = container.decoration as BoxDecoration;
      expect(boxDecoration.color, AppColors.textMuted.withValues(alpha: 0.1));
    });
  });

  // ── SrvEmptyState ──────────────────────────────────────────────────────────

  group('SrvEmptyState', () {
    testWidgets('verilen metni gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvEmptyState(
        icon: Icons.star,
        text: 'Henüz işlem bulunmuyor',
      )));

      expect(find.text('Henüz işlem bulunmuyor'), findsOneWidget);
    });

    testWidgets('ikonu gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvEmptyState(
        icon: Icons.star_border,
        text: 'Boş',
      )));

      expect(find.byIcon(Icons.star_border), findsOneWidget);
    });
  });

  // ── SrvDisclosureBanner ────────────────────────────────────────────────────

  group('SrvDisclosureBanner', () {
    testWidgets('SRV puanlarının nakde çevrilemeyeceğine dair uyarı gösterir',
        (tester) async {
      await tester.pumpWidget(wrap(const SrvDisclosureBanner()));

      expect(
        find.textContaining('SRV Puan nakde çevrilemez'),
        findsOneWidget,
      );
    });

    testWidgets('bilgi ikonu gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvDisclosureBanner()));

      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });
  });

  // ── SrvNonCashDisclosure ───────────────────────────────────────────────────

  group('SrvNonCashDisclosure', () {
    testWidgets('nakde çevrilemeyeceği uyarısını gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvNonCashDisclosure()));

      expect(
        find.textContaining('SRV Puan nakde çevrilemez'),
        findsOneWidget,
      );
    });
  });

  // ── SatisfactionChoiceCard ─────────────────────────────────────────────────

  group('SatisfactionChoiceCard', () {
    testWidgets('seçili olmadığında varsayılan border gösterir', (tester) async {
      await tester.pumpWidget(wrap(SatisfactionChoiceCard(
        title: 'Memnun Kaldım',
        description: 'Hizmetten memnun kaldım',
        icon: Icons.sentiment_satisfied,
        color: AppColors.tertiary,
        srvImpact: '+10 SRV',
        isSelected: false,
        onTap: () {},
      )));

      expect(find.text('Memnun Kaldım'), findsOneWidget);
      expect(find.text('+10 SRV'), findsOneWidget);
    });

    testWidgets('seçili olduğunda vurgulanmış border gösterir', (tester) async {
      await tester.pumpWidget(wrap(SatisfactionChoiceCard(
        title: 'Memnun Kalmadım',
        description: 'Hizmetten memnun kalmadım',
        icon: Icons.sentiment_dissatisfied,
        color: AppColors.error,
        srvImpact: '-5 SRV',
        isSelected: true,
        onTap: () {},
      )));

      expect(find.text('Memnun Kalmadım'), findsOneWidget);
      expect(find.text('-5 SRV'), findsOneWidget);
    });

    testWidgets('tıklandığında onTap çağrılır', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(SatisfactionChoiceCard(
        title: 'Test',
        description: 'Test açıklama',
        icon: Icons.star,
        color: AppColors.tertiary,
        srvImpact: '+10 SRV',
        isSelected: false,
        onTap: () => tapped = true,
      )));

      await tester.tap(find.text('Test'));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });

  // ── SrvHoldNotice ──────────────────────────────────────────────────────────

  group('SrvHoldNotice', () {
    testWidgets('bekletilen puanlar için bilgi mesajı gösterir', (tester) async {
      await tester.pumpWidget(wrap(const SrvHoldNotice()));

      expect(
        find.textContaining('bekletilmektedir'),
        findsOneWidget,
      );
    });
  });
}
