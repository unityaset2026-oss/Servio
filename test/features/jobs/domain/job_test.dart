import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

void main() {
  group('Job', () {
    final fullJobJson = {
      'id': 'job-123',
      'customer_id': 'user-1',
      'category_id': 'cat-1',
      'title': 'Test Job',
      'description': 'Description',
      'image_urls': ['https://example.com/image.jpg'],
      'district': 'Kadıköy',
      'city': 'İstanbul',
      'address': 'Test Address',
      'latitude': 41.0,
      'longitude': 29.0,
      'status': 'pending',
      'preferred_date': '2026-06-10',
      'budget_min': 100.0,
      'budget_max': 200.0,
      'is_urgent': true,
      'created_at': '2026-06-10T12:00:00Z',
      'updated_at': '2026-06-10T12:00:00Z',
    };

    test('Job.fromJson parses full job response', () {
      final job = Job.fromJson(fullJobJson);

      expect(job.id, 'job-123');
      expect(job.customerId, 'user-1');
      expect(job.status, JobStatus.pending);
      expect(job.isUrgent, isTrue);
      expect(job.imageUrls, contains('https://example.com/image.jpg'));
      expect(job.preferredDate, DateTime(2026, 6, 10));
    });

    test('Job.fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'job-123',
        'customer_id': 'user-1',
        'category_id': 'cat-1',
        'title': 'Test Job',
      };

      final job = Job.fromJson(minimalJson);

      expect(job.description, isNull);
      expect(job.city, isNull);
      expect(job.address, isNull);
      expect(job.status, JobStatus.pending); // default
    });

    test('Job.fromJson maps snake_case keys', () {
      final job = Job.fromJson(fullJobJson);

      expect(job.categoryId, 'cat-1');
      expect(job.customerId, 'user-1');
      expect(job.createdAt, isNotNull);
    });

    test('Job.toJson omits null fields', () {
      final job = Job(
        id: 'job-123',
        customerId: 'user-1',
        categoryId: 'cat-1',
        title: 'Test Job',
      );

      final json = job.toJson();

      expect(json.containsKey('description'), isFalse);
      expect(json.containsKey('city'), isFalse);
    });

    test('Job.toJson uses status.value', () {
      final job = Job(
        id: 'job-123',
        customerId: 'user-1',
        categoryId: 'cat-1',
        title: 'Test Job',
        status: JobStatus.inProgress,
      );

      final json = job.toJson();

      expect(json['status'], 'in_progress');
    });
  });
}
