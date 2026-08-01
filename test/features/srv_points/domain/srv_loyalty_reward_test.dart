import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_loyalty_reward.dart';

void main() {
  group('SrvLoyaltyReward', () {
    final fullJson = {
      'id': 'reward-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'completed_count': 5,
      'reward_available': true,
      'reward_used_at': '2026-06-15T10:00:00Z',
      'cycle_started_at': '2026-05-01T00:00:00Z',
      'updated_at': '2026-06-15T10:00:00Z',
    };

    test('fromJson parses full reward correctly', () {
      final reward = SrvLoyaltyReward.fromJson(fullJson);

      expect(reward.id, 'reward-1');
      expect(reward.customerId, 'cust-1');
      expect(reward.providerId, 'prov-1');
      expect(reward.completedCount, 5);
      expect(reward.rewardAvailable, true);
      expect(reward.rewardUsedAt, DateTime.utc(2026, 6, 15, 10));
      expect(reward.cycleStartedAt, DateTime.utc(2026, 5, 1));
      expect(reward.updatedAt, DateTime.utc(2026, 6, 15, 10));
    });

    test('fromJson has default values', () {
      final json = {
        'id': 'reward-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
      };

      final reward = SrvLoyaltyReward.fromJson(json);

      expect(reward.completedCount, 0);
      expect(reward.rewardAvailable, false);
      expect(reward.rewardUsedAt, isNull);
      expect(reward.cycleStartedAt, isNull);
      expect(reward.updatedAt, isNull);
    });

    test('toJson serializes correctly', () {
      final reward = SrvLoyaltyReward(
        id: 'reward-3',
        customerId: 'cust-3',
        providerId: 'prov-3',
        completedCount: 3,
        rewardAvailable: true,
        cycleStartedAt: DateTime(2026, 6, 1),
      );

      final json = reward.toJson();

      expect(json['id'], 'reward-3');
      expect(json['customer_id'], 'cust-3');
      expect(json['provider_id'], 'prov-3');
      expect(json['completed_count'], 3);
      expect(json['reward_available'], true);
      expect(json['cycle_started_at'], isNotEmpty);
    });

    test('copyWith updates fields correctly', () {
      final original = SrvLoyaltyReward(
        id: 'reward-4',
        customerId: 'cust-4',
        providerId: 'prov-4',
      );

      final updated = original.copyWith(
        completedCount: 10,
        rewardAvailable: true,
      );

      expect(updated.completedCount, 10);
      expect(updated.rewardAvailable, true);
      expect(updated.id, 'reward-4');
      expect(updated.customerId, 'cust-4');
    });
  });
}
