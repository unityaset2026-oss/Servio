import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/offers/domain/offer.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

void main() {
  group('Offer', () {
    final fullJson = {
      'id': 'offer-1',
      'job_id': 'job-1',
      'provider_id': 'prov-1',
      'price': 500.0,
      'description': 'Can do this job',
      'estimated_duration': '2 hours',
      'status': 'accepted',
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('fromJson parses full offer', () {
      final offer = Offer.fromJson(fullJson);

      expect(offer.id, 'offer-1');
      expect(offer.jobId, 'job-1');
      expect(offer.providerId, 'prov-1');
      expect(offer.price, 500.0);
      expect(offer.description, 'Can do this job');
      expect(offer.estimatedDuration, '2 hours');
      expect(offer.status, OfferStatus.accepted);
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'offer-2',
        'job_id': 'job-2',
        'provider_id': 'prov-2',
        'price': 300.0,
      };

      final offer = Offer.fromJson(minimalJson);

      expect(offer.description, isNull);
      expect(offer.estimatedDuration, isNull);
      expect(offer.status, OfferStatus.pending);
      expect(offer.job, isNull);
      expect(offer.customerProfile, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final offer = Offer.fromJson(fullJson);

      expect(offer.jobId, 'job-1');
      expect(offer.providerId, 'prov-1');
      expect(offer.estimatedDuration, '2 hours');
    });

    test('toJson uses status.value', () {
      final offer = Offer(
        id: 'offer-1',
        jobId: 'job-1',
        providerId: 'prov-1',
        price: 500.0,
        status: OfferStatus.accepted,
      );

      final json = offer.toJson();

      expect(json['status'], 'accepted');
    });
  });
}
