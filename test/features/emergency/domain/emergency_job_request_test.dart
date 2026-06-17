import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/emergency/domain/emergency_job_request.dart';

void main() {
  group('EmergencyJobRequest', () {
    test('has correct defaults', () {
      const request = EmergencyJobRequest(
        categoryId: 'cat-1',
        title: 'Su kaçağı',
        latitude: 41.0082,
        longitude: 28.9784,
      );

      expect(request.categoryId, 'cat-1');
      expect(request.title, 'Su kaçağı');
      expect(request.description, isNull);
      expect(request.imageUrls, isEmpty);
      expect(request.latitude, 41.0082);
      expect(request.longitude, 28.9784);
      expect(request.city, isNull);
      expect(request.district, isNull);
      expect(request.address, isNull);
      expect(request.emergencyRadiusKm, 5.0);
      expect(request.liveLocationEnabled, true);
      expect(request.budgetMin, isNull);
      expect(request.budgetMax, isNull);
    });

    test('toJson produces correct fields', () {
      const request = EmergencyJobRequest(
        categoryId: 'cat-1',
        title: 'Su kaçağı',
        description: 'Acil tamirat',
        latitude: 41.0082,
        longitude: 28.9784,
        city: 'İstanbul',
        district: 'Kadıköy',
        emergencyRadiusKm: 10.0,
        liveLocationEnabled: true,
      );

      final json = request.toJson();

      expect(json['category_id'], 'cat-1');
      expect(json['title'], 'Su kaçağı');
      expect(json['description'], 'Acil tamirat');
      expect(json['latitude'], 41.0082);
      expect(json['longitude'], 28.9784);
      expect(json['city'], 'İstanbul');
      expect(json['district'], 'Kadıköy');
      expect(json['emergency_radius_km'], 10.0);
      expect(json['live_location_enabled'], true);
    });

    test('fromJson parses correctly', () {
      final json = {
        'category_id': 'cat-1',
        'title': 'Su kaçağı',
        'latitude': 41.0082,
        'longitude': 28.9784,
        'emergency_radius_km': 7.0,
        'live_location_enabled': false,
      };

      final request = EmergencyJobRequest.fromJson(json);

      expect(request.categoryId, 'cat-1');
      expect(request.title, 'Su kaçağı');
      expect(request.emergencyRadiusKm, 7.0);
      expect(request.liveLocationEnabled, false);
    });
  });
}
