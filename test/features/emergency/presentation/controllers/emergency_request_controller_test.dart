import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/emergency/data/emergency_repository.dart';
import 'package:servio/features/emergency/presentation/controllers/emergency_request_controller.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_status.dart';

class MockEmergencyRepository extends Mock implements EmergencyRepository {}

void main() {
  late EmergencyRequestController controller;
  late MockEmergencyRepository mockRepository;

  setUp(() {
    mockRepository = MockEmergencyRepository();
    controller = EmergencyRequestController(mockRepository);
  });

  group('EmergencyRequestController', () {
    test('initial state has empty form', () {
      expect(controller.state.selectedCategoryId, isNull);
      expect(controller.state.selectedCategoryName, isNull);
      expect(controller.state.title, '');
      expect(controller.state.description, '');
      expect(controller.state.latitude, isNull);
      expect(controller.state.longitude, isNull);
      expect(controller.state.emergencyRadiusKm, 5.0);
      expect(controller.state.canSubmit, isFalse);
      expect(controller.state.submitting, isFalse);
    });

    test('setCategory updates category id and name', () {
      controller.setCategory('cat-1', 'Tesisat');

      expect(controller.state.selectedCategoryId, 'cat-1');
      expect(controller.state.selectedCategoryName, 'Tesisat');
    });

    test('setTitle updates title', () {
      controller.setTitle('Su borusu patladi');
      expect(controller.state.title, 'Su borusu patladi');
    });

    test('setDescription updates description', () {
      controller.setDescription('Acil yardim lazim');
      expect(controller.state.description, 'Acil yardim lazim');
    });

    test('setLocation updates coordinates', () {
      controller.setLocation(
        latitude: 41.0082,
        longitude: 28.9784,
        city: 'Istanbul',
        district: 'Beyoglu',
        address: 'Istiklal Cd.',
      );

      expect(controller.state.latitude, 41.0082);
      expect(controller.state.longitude, 28.9784);
      expect(controller.state.city, 'Istanbul');
      expect(controller.state.district, 'Beyoglu');
      expect(controller.state.address, 'Istiklal Cd.');
    });

    test('setRadius updates emergency radius', () {
      controller.setRadius(10.0);
      expect(controller.state.emergencyRadiusKm, 10.0);
    });

    test('canSubmit is false when category is missing', () {
      controller.setTitle('Test');
      controller.setLocation(latitude: 41.0, longitude: 29.0);
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is false when title is empty', () {
      controller.setCategory('cat-1', 'Test');
      controller.setLocation(latitude: 41.0, longitude: 29.0);
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is false when location is missing', () {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Test');
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is true when all required fields are set', () {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      expect(controller.state.canSubmit, isTrue);
    });

    test('canSubmit is false during submit', () async {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);

      when(() => mockRepository.createEmergencyJob(any())).thenAnswer(
        (_) async => Job(
          id: 'job-1',
          customerId: 'cust-1',
          categoryId: 'cat-1',
          title: 'Test',
          status: JobStatus.pending,
          isUrgent: true,
        ),
      );

      final future = controller.submit();
      expect(controller.state.canSubmit, isFalse);
      await future;
    });

    test('submit creates job and sets createdJob on success', () async {
      final job = Job(
        id: 'job-1',
        customerId: 'cust-1',
        categoryId: 'cat-1',
        title: 'Su borusu patladi',
        status: JobStatus.pending,
        isUrgent: true,
      );

      when(() => mockRepository.createEmergencyJob(any())).thenAnswer(
        (_) async => job,
      );

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);

      await controller.submit();

      expect(controller.state.submitting, isFalse);
      expect(controller.state.createdJob, isNotNull);
      expect(controller.state.createdJob!.id, 'job-1');
    });

    test('submit sets error on failure', () async {
      when(() => mockRepository.createEmergencyJob(any()))
          .thenThrow(Exception('Server error'));

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);

      // submit() rethrows the exception, so we need to catch it.
      try {
        await controller.submit();
      } catch (_) {
        // Expected: the controller rethrows after setting error.
      }

      expect(controller.state.submitting, isFalse);
      expect(controller.state.errorMessage, isNotNull);
      expect(controller.state.createdJob, isNull);
    });

    test('setCategory clears error after failure', () async {
      when(() => mockRepository.createEmergencyJob(any()))
          .thenThrow(Exception('fail'));

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Test baslik');
      controller.setLocation(latitude: 41.0, longitude: 29.0);

      try {
        await controller.submit();
      } catch (_) {}

      // After error, setCategory should clear it.
      controller.setCategory('cat-2', 'Elektrik');
      expect(controller.state.errorMessage, isNull);
    });

    test('reset clears all state', () {
      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Test');
      controller.setLocation(latitude: 41.0, longitude: 29.0);
      controller.setRadius(10.0);

      controller.reset();

      expect(controller.state.selectedCategoryId, isNull);
      expect(controller.state.title, '');
      expect(controller.state.latitude, isNull);
      expect(controller.state.longitude, isNull);
      expect(controller.state.emergencyRadiusKm, 5.0);
      expect(controller.state.createdJob, isNull);
    });
  });
}
