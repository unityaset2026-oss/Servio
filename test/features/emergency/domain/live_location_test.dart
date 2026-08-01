import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/emergency/domain/live_location.dart';

void main() {
  group('LiveLocation', () {
    test('fromJson parses correctly', () {
      final json = {
        'id': 'loc-1',
        'job_id': 'job-1',
        'profile_id': 'prof-1',
        'latitude': 41.0082,
        'longitude': 28.9784,
        'heading': 90.0,
        'speed': 30.5,
        'accuracy': 10.0,
        'expires_at': '2026-06-17T12:00:00Z',
        'created_at': '2026-06-17T11:59:00Z',
      };

      final loc = LiveLocation.fromJson(json);

      expect(loc.id, 'loc-1');
      expect(loc.jobId, 'job-1');
      expect(loc.profileId, 'prof-1');
      expect(loc.latitude, 41.0082);
      expect(loc.longitude, 28.9784);
      expect(loc.heading, 90.0);
      expect(loc.speed, 30.5);
      expect(loc.accuracy, 10.0);
      expect(loc.expiresAt, DateTime.utc(2026, 6, 17, 12, 0, 0));
      expect(loc.createdAt, DateTime.utc(2026, 6, 17, 11, 59, 0));
    });

    test('toJson produces snake_case keys', () {
      final loc = LiveLocation(
        id: 'loc-1',
        jobId: 'job-1',
        profileId: 'prof-1',
        latitude: 41.0082,
        longitude: 28.9784,
        heading: null,
        speed: null,
        accuracy: null,
        expiresAt: DateTime.utc(2026, 6, 17, 12, 0, 0),
        createdAt: DateTime.utc(2026, 6, 17, 11, 59, 0),
      );

      final json = loc.toJson();

      expect(json['id'], 'loc-1');
      expect(json['job_id'], 'job-1');
      expect(json['profile_id'], 'prof-1');
      expect(json['latitude'], 41.0082);
      expect(json['longitude'], 28.9784);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'id': 'loc-1',
        'job_id': 'job-1',
        'profile_id': 'prof-1',
        'latitude': 41.0082,
        'longitude': 28.9784,
        'expires_at': '2026-06-17T12:00:00Z',
      };

      final loc = LiveLocation.fromJson(json);

      expect(loc.heading, isNull);
      expect(loc.speed, isNull);
      expect(loc.accuracy, isNull);
      expect(loc.createdAt, isNull);
    });
  });
}
