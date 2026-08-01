import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/cache/cache_policy.dart';

void main() {
  group('CachePolicy', () {
    test('cache prefixes are non-empty and unique', () {
      final prefixes = {
        CachePolicy.prefixProfile,
        CachePolicy.prefixJobs,
        CachePolicy.prefixOffers,
        CachePolicy.prefixReviews,
        CachePolicy.prefixAppointments,
        CachePolicy.prefixCategories,
        CachePolicy.prefixCities,
        CachePolicy.prefixFavorites,
        CachePolicy.prefixNotifications,
        CachePolicy.prefixCatalog,
        CachePolicy.prefixProviderProfile,
        CachePolicy.prefixPortfolio,
      };

      expect(prefixes, hasLength(12));
      expect(prefixes, everyElement(isNotEmpty));
    });

    group('TTLs', () {
      test('all durations are positive', () {
        final durations = [
          CachePolicy.ttlProfile,
          CachePolicy.ttlJobs,
          CachePolicy.ttlOffers,
          CachePolicy.ttlReviews,
          CachePolicy.ttlAppointments,
          CachePolicy.ttlCategories,
          CachePolicy.ttlCities,
          CachePolicy.ttlFavorites,
          CachePolicy.ttlNotifications,
          CachePolicy.ttlCatalog,
          CachePolicy.ttlProviderProfile,
          CachePolicy.ttlPortfolio,
        ];

        expect(durations, everyElement(greaterThan(Duration.zero)));
      });

      test('metadata caches live longer than frequently changing data', () {
        expect(CachePolicy.ttlCategories, greaterThan(CachePolicy.ttlJobs));
        expect(CachePolicy.ttlCities, greaterThan(CachePolicy.ttlCategories));
        expect(
          CachePolicy.ttlProviderProfile,
          greaterThan(CachePolicy.ttlOffers),
        );
      });
    });
  });
}
