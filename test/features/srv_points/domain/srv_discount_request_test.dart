import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/srv_points/domain/srv_discount_request.dart';

void main() {
  group('SrvDiscountRequest', () {
    final fullJson = {
      'id': 'disc-1',
      'job_id': 'job-1',
      'offer_id': 'offer-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'points_amount': 100,
      'discount_rate': 0.15,
      'status': 'pending',
      'hold_transaction_id': 'tx-1',
      'customer_name': 'Ahmet',
      'job_title': 'Tesisat Tamiri',
      'offer_price': 500.0,
      'created_at': '2026-06-01T12:00:00Z',
      'responded_at': '2026-06-01T13:00:00Z',
      'released_at': '2026-06-02T10:00:00Z',
    };

    test('fromJson parses full request correctly', () {
      final request = SrvDiscountRequest.fromJson(fullJson);

      expect(request.id, 'disc-1');
      expect(request.jobId, 'job-1');
      expect(request.offerId, 'offer-1');
      expect(request.customerId, 'cust-1');
      expect(request.providerId, 'prov-1');
      expect(request.pointsAmount, 100);
      expect(request.discountRate, 0.15);
      expect(request.status, 'pending');
      expect(request.holdTransactionId, 'tx-1');
      expect(request.customerName, 'Ahmet');
      expect(request.jobTitle, 'Tesisat Tamiri');
      expect(request.offerPrice, 500.0);
      expect(request.createdAt, DateTime.utc(2026, 6, 1, 12));
      expect(request.respondedAt, DateTime.utc(2026, 6, 1, 13));
      expect(request.releasedAt, DateTime.utc(2026, 6, 2, 10));
    });

    test('fromJson has default values', () {
      final json = {
        'id': 'disc-2',
        'job_id': 'job-2',
        'offer_id': 'offer-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
        'points_amount': 50,
        'discount_rate': 0.10,
      };

      final request = SrvDiscountRequest.fromJson(json);

      expect(request.status, 'pending');
      expect(request.holdTransactionId, isNull);
      expect(request.customerName, isNull);
      expect(request.jobTitle, isNull);
      expect(request.offerPrice, isNull);
      expect(request.createdAt, isNull);
      expect(request.respondedAt, isNull);
      expect(request.releasedAt, isNull);
    });

    test('toJson serializes correctly', () {
      final request = SrvDiscountRequest(
        id: 'disc-3',
        jobId: 'job-3',
        offerId: 'offer-3',
        customerId: 'cust-3',
        providerId: 'prov-3',
        pointsAmount: 75,
        discountRate: 0.20,
        status: 'approved',
        createdAt: DateTime(2026, 6, 1, 12),
      );

      final json = request.toJson();

      expect(json['id'], 'disc-3');
      expect(json['job_id'], 'job-3');
      expect(json['offer_id'], 'offer-3');
      expect(json['customer_id'], 'cust-3');
      expect(json['provider_id'], 'prov-3');
      expect(json['points_amount'], 75);
      expect(json['discount_rate'], 0.20);
      expect(json['status'], 'approved');
      expect(json['created_at'], isNotEmpty);
    });

    test('copyWith updates fields correctly', () {
      final original = SrvDiscountRequest(
        id: 'disc-4',
        jobId: 'job-4',
        offerId: 'offer-4',
        customerId: 'cust-4',
        providerId: 'prov-4',
        pointsAmount: 200,
        discountRate: 0.25,
      );

      final updated = original.copyWith(
        status: 'rejected',
        pointsAmount: 300,
        respondedAt: DateTime.utc(2026, 7, 1),
      );

      expect(updated.status, 'rejected');
      expect(updated.pointsAmount, 300);
      expect(updated.respondedAt, DateTime.utc(2026, 7, 1));
      expect(updated.id, 'disc-4');
      expect(updated.jobId, 'job-4');
    });
  });
}
