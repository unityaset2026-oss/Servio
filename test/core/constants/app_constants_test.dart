import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('appName is Servio', () {
      expect(AppConstants.appName, 'Servio');
    });

    test('review rating range is valid', () {
      expect(AppConstants.minReviewRating, greaterThanOrEqualTo(1));
      expect(
        AppConstants.maxReviewRating,
        greaterThan(AppConstants.minReviewRating),
      );
    });

    test('favorite limit is positive', () {
      expect(AppConstants.maxFavorites, isPositive);
    });
  });
}
