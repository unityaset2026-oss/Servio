import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

void main() {
  group('Offer Model Mapping', () {
    final tOfferMap = {
      'id': 'offer-1',
      'job_id': 'job-1',
      'provider_id': 'prov-1',
      'price': 100.50,
      'description': 'Test description',
      'estimated_duration': '2 hours',
      'status': 'pending',
      'created_at': '2026-06-11T10:00:00Z',
      'updated_at': '2026-06-11T10:00:00Z',
    };

    test('fromJson creates a valid Offer model', () {
      final offer = Offer.fromJson(tOfferMap);

      expect(offer.id, 'offer-1');
      expect(offer.jobId, 'job-1');
      expect(offer.providerId, 'prov-1');
      expect(offer.price, 100.50);
      expect(offer.description, 'Test description');
      expect(offer.estimatedDuration, '2 hours');
      expect(offer.status, OfferStatus.pending);
      expect(offer.createdAt, isNotNull);
    });

    test('toJson returns a valid map', () {
      final offer = Offer(
        id: 'offer-2',
        jobId: 'job-2',
        providerId: 'prov-2',
        price: 200.0,
        status: OfferStatus.accepted,
      );

      final json = offer.toJson();

      expect(json['id'], 'offer-2');
      expect(json['job_id'], 'job-2');
      expect(json['provider_id'], 'prov-2');
      expect(json['price'], 200.0);
      expect(json['status'], 'accepted');
    });

    test('OfferStatus.value returns correct string', () {
      expect(OfferStatus.pending.value, 'pending');
      expect(OfferStatus.accepted.value, 'accepted');
      expect(OfferStatus.rejected.value, 'rejected');
      expect(OfferStatus.cancelled.value, 'cancelled');
    });
  });
}
