import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_filter.dart';

void main() {
  group('SrvTransactionFilter', () {
    test('has 6 filters', () {
      expect(SrvTransactionFilter.values.length, 6);
    });

    test('label returns correct Turkish label', () {
      expect(SrvTransactionFilter.all.label, 'Tümü');
      expect(SrvTransactionFilter.earned.label, 'Kazanılan');
      expect(SrvTransactionFilter.sent.label, 'Gönderilen');
      expect(SrvTransactionFilter.spent.label, 'Harcama');
      expect(SrvTransactionFilter.pending.label, 'Bekleyen');
      expect(SrvTransactionFilter.underReview.label, 'İncelemede');
    });

    test('customerTypeList returns correct types for earned', () {
      final types = SrvTransactionFilter.earned.customerTypeList();
      expect(types, isNotNull);
      expect(types!.length, 3);
      expect(types, contains('service_reward'));
      expect(types, contains('discount_transfer_refund'));
      expect(types, contains('admin_adjustment'));
    });

    test('customerTypeList returns correct types for sent', () {
      final types = SrvTransactionFilter.sent.customerTypeList();
      expect(types, isNotNull);
      expect(types!.length, 2);
      expect(types, contains('discount_transfer_hold'));
      expect(types, contains('discount_transfer_release'));
    });

    test('customerTypeList returns null for all', () {
      expect(SrvTransactionFilter.all.customerTypeList(), isNull);
    });

    test('customerTypeList returns null for spent', () {
      expect(SrvTransactionFilter.spent.customerTypeList(), isNull);
    });

    test('customerTypeList returns null for pending', () {
      expect(SrvTransactionFilter.pending.customerTypeList(), isNull);
    });

    test('customerTypeList returns null for underReview', () {
      expect(SrvTransactionFilter.underReview.customerTypeList(), isNull);
    });

    test('providerTypeList returns correct types for earned', () {
      final types = SrvTransactionFilter.earned.providerTypeList();
      expect(types, isNotNull);
      expect(types!.length, 3);
      expect(types, contains('provider_satisfaction_bonus'));
      expect(types, contains('discount_transfer_release'));
      expect(types, contains('admin_adjustment'));
    });

    test('providerTypeList returns correct types for spent', () {
      final types = SrvTransactionFilter.spent.providerTypeList();
      expect(types, isNotNull);
      expect(types!.length, 3);
      expect(types, contains('ad_spend'));
      expect(types, contains('campaign_boost'));
      expect(types, contains('provider_dissatisfaction_penalty'));
    });

    test('providerTypeList returns null for all', () {
      expect(SrvTransactionFilter.all.providerTypeList(), isNull);
    });

    test('providerTypeList returns null for sent', () {
      expect(SrvTransactionFilter.sent.providerTypeList(), isNull);
    });

    test('statusFilter returns pending for pending filter', () {
      expect(SrvTransactionFilter.pending.statusFilter(), 'pending');
    });

    test('statusFilter returns under_review for underReview filter', () {
      expect(SrvTransactionFilter.underReview.statusFilter(), 'under_review');
    });

    test('statusFilter returns null for non-status filters', () {
      expect(SrvTransactionFilter.all.statusFilter(), isNull);
      expect(SrvTransactionFilter.earned.statusFilter(), isNull);
      expect(SrvTransactionFilter.sent.statusFilter(), isNull);
      expect(SrvTransactionFilter.spent.statusFilter(), isNull);
    });
  });
}
