import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/profile/domain/profile_stats.dart';

void main() {
  group('ProfileStats', () {
    final fullJson = {
      'total_jobs': 10,
      'completed_jobs': 7,
      'active_jobs': 3,
    };

    test('fromJson parses full profile stats', () {
      final stats = ProfileStats.fromJson(fullJson);

      expect(stats.totalJobs, 10);
      expect(stats.completedJobs, 7);
      expect(stats.activeJobs, 3);
    });

    test('fromJson uses defaults for missing fields', () {
      final emptyJson = <String, dynamic>{};

      final stats = ProfileStats.fromJson(emptyJson);

      expect(stats.totalJobs, 0);
      expect(stats.completedJobs, 0);
      expect(stats.activeJobs, 0);
    });

    test('fromJson maps snake_case keys', () {
      final stats = ProfileStats.fromJson(fullJson);

      expect(stats.totalJobs, 10);
      expect(stats.completedJobs, 7);
      expect(stats.activeJobs, 3);
    });

    test('toJson includes all fields', () {
      const stats = ProfileStats(
        totalJobs: 5,
        completedJobs: 2,
        activeJobs: 3,
      );

      final json = stats.toJson();

      expect(json['total_jobs'], 5);
      expect(json['completed_jobs'], 2);
      expect(json['active_jobs'], 3);
    });

    test('default constructor creates zero stats', () {
      const stats = ProfileStats();

      expect(stats.totalJobs, 0);
      expect(stats.completedJobs, 0);
      expect(stats.activeJobs, 0);
    });
  });
}
