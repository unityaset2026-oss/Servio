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
      expect(controller.state.locatingCurrentLocation, isFalse);
      expect(controller.state.locationErrorMessage, isNull);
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
      controller.setBudget(max: 2500);
      expect(controller.state.canSubmit, isTrue);
    });

    test('canSubmit is false when budget is missing', () {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is false when recording', () {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);
      controller.startVoiceRecording();
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is false when analyzing voice', () async {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);
      controller.startVoiceRecording();
      // Simulate stop transition to analyzing
      controller.state = controller.state.copyWith(
        recording: false,
        analyzingVoice: true,
      );
      expect(controller.state.canSubmit, isFalse);
    });

    test('canSubmit is false while locating current location', () {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);

      controller.setCurrentLocationLookupInProgress();

      expect(controller.state.locatingCurrentLocation, isTrue);
      expect(controller.state.canSubmit, isFalse);
    });

    test('setCurrentLocationError stores message and stops loading', () {
      controller.setCurrentLocationLookupInProgress();

      controller.setCurrentLocationError('Konum alınamadı');

      expect(controller.state.locatingCurrentLocation, isFalse);
      expect(controller.state.locationErrorMessage, 'Konum alınamadı');
    });

    test('setLocation clears current location error', () {
      controller.setCurrentLocationError('Konum alınamadı');

      controller.setLocation(latitude: 41.0082, longitude: 28.9784);

      expect(controller.state.locationErrorMessage, isNull);
      expect(controller.state.locatingCurrentLocation, isFalse);
    });

    test('setBudget updates budget', () {
      controller.setBudget(max: 2500);
      expect(controller.state.budgetMax, 2500);
      expect(controller.state.budgetMin, isNull);
    });

    test('canSubmit is false during submit', () async {
      controller.setCategory('cat-1', 'Test');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);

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

      when(
        () => mockRepository.createEmergencyJob(any()),
      ).thenAnswer((_) async => job);

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);

      await controller.submit();

      expect(controller.state.submitting, isFalse);
      expect(controller.state.createdJob, isNotNull);
      expect(controller.state.createdJob!.id, 'job-1');
    });

    test('submit sets error on failure', () async {
      when(
        () => mockRepository.createEmergencyJob(any()),
      ).thenThrow(Exception('Server error'));

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Su borusu patladi');
      controller.setLocation(latitude: 41.0082, longitude: 28.9784);
      controller.setBudget(max: 2500);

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
      when(
        () => mockRepository.createEmergencyJob(any()),
      ).thenThrow(Exception('fail'));

      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Test baslik');
      controller.setLocation(latitude: 41.0, longitude: 29.0);
      controller.setBudget(max: 2500);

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
      controller.setBudget(max: 2500);

      controller.reset();

      expect(controller.state.selectedCategoryId, isNull);
      expect(controller.state.title, '');
      expect(controller.state.latitude, isNull);
      expect(controller.state.longitude, isNull);
      expect(controller.state.emergencyRadiusKm, 5.0);
      expect(controller.state.createdJob, isNull);
      expect(controller.state.budgetMax, isNull);
      expect(controller.state.budgetMin, isNull);
    });

    test('applyVoiceAnalysis fills form fields', () {
      controller.applyVoiceAnalysis(
        transcript: 'Mutfakta su borusu patladi, 2500 lira',
        title: 'Mutfakta su borusu patladi',
        description: 'Mutfakta su baskini',
        categoryId: 'cat-1',
        categoryName: 'Tesisat',
        budgetMax: 2500,
      );

      expect(
        controller.state.voiceTranscript,
        'Mutfakta su borusu patladi, 2500 lira',
      );
      expect(controller.state.title, 'Mutfakta su borusu patladi');
      expect(controller.state.description, 'Mutfakta su baskini');
      expect(controller.state.selectedCategoryId, 'cat-1');
      expect(controller.state.selectedCategoryName, 'Tesisat');
      expect(controller.state.budgetMax, 2500);
      expect(controller.state.analyzingVoice, isFalse);
    });

    test('applyVoiceAnalysis removes reporter language from description', () {
      controller.applyVoiceAnalysis(
        transcript: 'Aracım yolda kaldı, acil yardım istiyorum.',
        title: 'Yolda kalan araç için acil yardım talebi',
        description:
            'Kullanıcı, aracının yolda kaldığını ve acil yardım istediğini belirtiyor.',
        categoryId: 'cat-1',
        categoryName: 'Araç Yardım',
        budgetMax: 1500,
      );

      expect(
        controller.state.description,
        'Araç yolda kaldı, acil yardım gerekiyor.',
      );
      expect(controller.state.description, isNot(contains('Kullanıcı')));
      expect(controller.state.description, isNot(contains('belirtiyor')));
    });

    test(
      'applyVoiceAnalysis sets categoryNeedsConfirmation when low confidence',
      () {
        controller.applyVoiceAnalysis(
          transcript: 'Araba yolda kaldi',
          title: 'Arac yolda kaldi',
          description: 'Acil yardim',
          needsCategoryConfirmation: true,
          warnings: ['Kategori net algılanamadı.'],
        );

        expect(controller.state.categoryNeedsConfirmation, isTrue);
        expect(
          controller.state.voiceWarnings,
          contains('Kategori net algılanamadı.'),
        );
        expect(controller.state.canSubmit, isFalse);
      },
    );

    test('canSubmit is false when categoryNeedsConfirmation is true', () {
      controller.setCategory('cat-1', 'Tesisat');
      controller.setTitle('Test');
      controller.setLocation(latitude: 41.0, longitude: 29.0);
      controller.setBudget(max: 2500);
      controller.state = controller.state.copyWith(
        categoryNeedsConfirmation: true,
      );
      expect(controller.state.canSubmit, isFalse);
    });

    test(
      'applyVoiceAnalysis clears stale category when needsCategoryConfirmation',
      () {
        controller.setCategory('cat-old', 'Eski Kategori');
        controller.setBudget(max: 3000);

        controller.applyVoiceAnalysis(
          transcript: 'Yeni talep',
          title: 'Yeni baslik',
          description: 'Yeni aciklama',
          categoryId: null,
          categoryName: null,
          needsCategoryConfirmation: true,
          budgetMin: null,
          budgetMax: null,
          needsBudget: true,
        );

        expect(controller.state.selectedCategoryId, isNull);
        expect(controller.state.selectedCategoryName, isNull);
        expect(controller.state.budgetMax, isNull);
        expect(controller.state.budgetMin, isNull);
        expect(controller.state.categoryNeedsConfirmation, isTrue);
        expect(controller.state.canSubmit, isFalse);
      },
    );

    test('applyVoiceAnalysis preserves valid AI results', () {
      controller.applyVoiceAnalysis(
        transcript: 'Talep',
        title: 'Yeni',
        description: 'Aciklama',
        categoryId: 'cat-1',
        categoryName: 'Tesisat',
        categoryConfidence: 0.95,
        needsCategoryConfirmation: false,
        budgetMax: 2500,
        budgetConfidence: 0.9,
        needsBudget: false,
      );

      expect(controller.state.selectedCategoryId, 'cat-1');
      expect(controller.state.selectedCategoryName, 'Tesisat');
      expect(controller.state.budgetMax, 2500);
      expect(controller.state.categoryNeedsConfirmation, isFalse);
      expect(controller.state.canSubmit, isFalse);
    });

    group('submit payload', () {
      test('includes budget fields', () async {
        final job = Job(
          id: 'job-1',
          customerId: 'cust-1',
          categoryId: 'cat-1',
          title: 'Test',
          status: JobStatus.pending,
          isUrgent: true,
        );

        when(
          () => mockRepository.createEmergencyJob(any()),
        ).thenAnswer((_) async => job);

        controller.setCategory('cat-1', 'Tesisat');
        controller.setTitle('Test');
        controller.setLocation(latitude: 41.0, longitude: 29.0);
        controller.setBudget(max: 3000);

        await controller.submit();

        final captured =
            verify(
                  () => mockRepository.createEmergencyJob(captureAny()),
                ).captured.single
                as Map<String, dynamic>;
        expect(captured['budget_max'], 3000);
        expect(captured['budget_min'], isNull);
      });
    });
  });
}
