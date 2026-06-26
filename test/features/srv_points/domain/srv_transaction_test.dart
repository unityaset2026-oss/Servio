import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_transaction.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_type.dart';
import 'package:servio/features/srv_points/domain/srv_transaction_status.dart';

void main() {
  group('SrvTransaction', () {
    final fullTxJson = {
      'id': 'tx-123',
      'job_id': 'job-1',
      'appointment_id': 'appt-1',
      'offer_id': 'offer-1',
      'from_profile_id': 'user-a',
      'to_profile_id': 'user-b',
      'from_provider_id': 'provider-a',
      'to_provider_id': 'provider-b',
      'transaction_type': 'service_reward',
      'points_amount': 100,
      'status': 'approved',
      'risk_flag': false,
      'risk_reason': null,
      'admin_note': null,
      'created_by': 'system',
      'created_at': '2026-06-10T12:00:00Z',
      'confirmed_at': '2026-06-11T12:00:00Z',
    };

    test('SrvTransaction.fromJson tüm alanları doğru ayrıştırır', () {
      final tx = SrvTransaction.fromJson(fullTxJson);

      expect(tx.id, 'tx-123');
      expect(tx.jobId, 'job-1');
      expect(tx.appointmentId, 'appt-1');
      expect(tx.offerId, 'offer-1');
      expect(tx.fromProfileId, 'user-a');
      expect(tx.toProfileId, 'user-b');
      expect(tx.fromProviderId, 'provider-a');
      expect(tx.toProviderId, 'provider-b');
      expect(tx.transactionType, SrvTransactionType.serviceReward);
      expect(tx.pointsAmount, 100);
      expect(tx.status, SrvTransactionStatus.approved);
      expect(tx.riskFlag, isFalse);
      expect(tx.createdBy, 'system');
      expect(tx.createdAt, DateTime.utc(2026, 6, 10, 12, 0, 0));
      expect(tx.confirmedAt, DateTime.utc(2026, 6, 11, 12, 0, 0));
    });

    test('SrvTransaction.toJson snake_case ile serileştirir', () {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.adSpend,
        pointsAmount: 50,
      );

      final json = tx.toJson();

      expect(json['id'], 'tx-1');
      expect(json['transaction_type'], 'ad_spend');
      expect(json['points_amount'], 50);
      expect(json['status'], 'approved');
    });

    test('SrvTransaction farklı işlem tipleri için fromJson/toJson çalışır', () {
      final types = {
        'service_reward': SrvTransactionType.serviceReward,
        'discount_transfer_hold': SrvTransactionType.discountTransferHold,
        'discount_transfer_release': SrvTransactionType.discountTransferRelease,
        'discount_transfer_refund': SrvTransactionType.discountTransferRefund,
        'ad_spend': SrvTransactionType.adSpend,
        'campaign_boost': SrvTransactionType.campaignBoost,
        'provider_satisfaction_bonus': SrvTransactionType.providerSatisfactionBonus,
        'provider_dissatisfaction_penalty':
            SrvTransactionType.providerDissatisfactionPenalty,
        'refund': SrvTransactionType.refund,
        'admin_adjustment': SrvTransactionType.adminAdjustment,
      };

      for (final entry in types.entries) {
        final json = {
          'id': 'tx-1',
          'transaction_type': entry.key,
          'points_amount': 10,
        };
        final tx = SrvTransaction.fromJson(json);
        expect(tx.transactionType, entry.value,
            reason: 'Eşleşmedi: ${entry.key}');
        expect(tx.toJson()['transaction_type'], entry.key,
            reason: 'toJson eşleşmedi: ${entry.key}');
      }
    });

    test('SrvTransaction risk_flag varsayılan olarak false', () {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 10,
      );

      expect(tx.riskFlag, isFalse);
    });

    test('SrvTransaction status varsayılan olarak approved', () {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 10,
      );

      expect(tx.status, SrvTransactionStatus.approved);
    });

    test('SrvTransaction created_by varsayılan olarak system', () {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 10,
      );

      expect(tx.createdBy, 'system');
    });

    test('SrvTransaction.fromJson risk_flag true olarak ayrıştırılır', () {
      final json = {
        'id': 'tx-1',
        'transaction_type': 'service_reward',
        'points_amount': 10,
        'risk_flag': true,
        'risk_reason': 'Şüpheli işlem',
      };

      final tx = SrvTransaction.fromJson(json);

      expect(tx.riskFlag, isTrue);
      expect(tx.riskReason, 'Şüpheli işlem');
    });

    test('SrvTransaction.fromJson farklı statüleri ayrıştırır', () {
      final statuses = {
        'approved': SrvTransactionStatus.approved,
        'pending': SrvTransactionStatus.pending,
        'under_review': SrvTransactionStatus.underReview,
        'cancelled': SrvTransactionStatus.cancelled,
        'refunded': SrvTransactionStatus.refunded,
      };

      for (final entry in statuses.entries) {
        final json = {
          'id': 'tx-1',
          'transaction_type': 'service_reward',
          'points_amount': 10,
          'status': entry.key,
        };
        final tx = SrvTransaction.fromJson(json);
        expect(tx.status, entry.value,
            reason: 'Status eşleşmedi: ${entry.key}');
      }
    });

    test('SrvTransaction copyWith ile alanlar güncellenebilir', () {
      final tx = SrvTransaction(
        id: 'tx-1',
        transactionType: SrvTransactionType.serviceReward,
        pointsAmount: 100,
      );

      final updated = tx.copyWith(
        pointsAmount: 200,
        riskFlag: true,
        status: SrvTransactionStatus.underReview,
      );

      expect(updated.pointsAmount, 200);
      expect(updated.riskFlag, isTrue);
      expect(updated.status, SrvTransactionStatus.underReview);
      expect(updated.transactionType, SrvTransactionType.serviceReward);
      expect(updated.id, 'tx-1');
    });
  });
}
