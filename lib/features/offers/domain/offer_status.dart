enum OfferStatus { pending, accepted, rejected, cancelled }

extension OfferStatusX on OfferStatus {
  String get value => name;
}
