import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_wallet.dart';

void main() {
  group('SrvWallet', () {
    final fullWalletJson = {
      'id': 'wallet-123',
      'profile_id': 'user-1',
      'provider_id': 'provider-1',
      'role': 'customer',
      'total_points': 500,
      'available_points': 400,
      'pending_points': 50,
      'spent_points': 30,
      'frozen_points': 20,
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-15T12:00:00Z',
    };

    test('SrvWallet.fromJson ile tüm alanlar doğru şekilde ayrıştırılır', () {
      final wallet = SrvWallet.fromJson(fullWalletJson);

      expect(wallet.id, 'wallet-123');
      expect(wallet.profileId, 'user-1');
      expect(wallet.providerId, 'provider-1');
      expect(wallet.role, 'customer');
      expect(wallet.totalPoints, 500);
      expect(wallet.availablePoints, 400);
      expect(wallet.pendingPoints, 50);
      expect(wallet.spentPoints, 30);
      expect(wallet.frozenPoints, 20);
      expect(wallet.createdAt, DateTime.utc(2026, 6, 10, 12, 0, 0));
      expect(wallet.updatedAt, DateTime.utc(2026, 6, 15, 12, 0, 0));
    });

    test('SrvWallet.toJson tüm alanları snake_case ile serileştirir', () {
      final wallet = SrvWallet(
        id: 'wallet-123',
        profileId: 'user-1',
        providerId: 'provider-1',
        role: 'customer',
        totalPoints: 500,
        availablePoints: 400,
        pendingPoints: 50,
        spentPoints: 30,
        frozenPoints: 20,
      );

      final json = wallet.toJson();

      expect(json['id'], 'wallet-123');
      expect(json['profile_id'], 'user-1');
      expect(json['provider_id'], 'provider-1');
      expect(json['role'], 'customer');
      expect(json['total_points'], 500);
      expect(json['available_points'], 400);
    });

    test('SrvWallet varsayılan değerler 0 puandır', () {
      final wallet = SrvWallet(
        id: 'wallet-1',
        profileId: 'user-1',
        role: 'customer',
      );

      expect(wallet.totalPoints, 0);
      expect(wallet.availablePoints, 0);
      expect(wallet.pendingPoints, 0);
      expect(wallet.spentPoints, 0);
      expect(wallet.frozenPoints, 0);
    });

    test('SrvWallet.fromJson null provider_id ile çalışır', () {
      final json = {
        'id': 'wallet-1',
        'profile_id': 'user-1',
        'role': 'customer',
      };

      final wallet = SrvWallet.fromJson(json);

      expect(wallet.providerId, isNull);
      expect(wallet.id, 'wallet-1');
      expect(wallet.totalPoints, 0);
    });

    test('SrvWallet copyWith ile değerler güncellenebilir', () {
      final wallet = SrvWallet(
        id: 'wallet-1',
        profileId: 'user-1',
        role: 'customer',
      );

      final updated = wallet.copyWith(
        totalPoints: 100,
        availablePoints: 80,
      );

      expect(updated.totalPoints, 100);
      expect(updated.availablePoints, 80);
      expect(updated.pendingPoints, 0); // unchanged
      expect(updated.id, 'wallet-1'); // unchanged
    });

    test('SrvWallet.fromJson isteğe bağlı tarih alanları null olabilir', () {
      final json = {
        'id': 'wallet-1',
        'profile_id': 'user-1',
        'role': 'provider',
        'provider_id': 'p-1',
      };

      final wallet = SrvWallet.fromJson(json);

      expect(wallet.createdAt, isNull);
      expect(wallet.updatedAt, isNull);
    });
  });
}
