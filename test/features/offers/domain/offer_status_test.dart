import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/offers/domain/offer_status.dart';

void main() {
  group('OfferStatus', () {
    test('has 4 statuses in correct order', () {
      expect(OfferStatus.values.length, 4);
      expect(OfferStatus.values, [
        OfferStatus.pending,
        OfferStatus.accepted,
        OfferStatus.rejected,
        OfferStatus.cancelled,
      ]);
    });

    test('value returns name', () {
      expect(OfferStatus.pending.value, 'pending');
      expect(OfferStatus.accepted.value, 'accepted');
      expect(OfferStatus.rejected.value, 'rejected');
      expect(OfferStatus.cancelled.value, 'cancelled');
    });
  });
}
