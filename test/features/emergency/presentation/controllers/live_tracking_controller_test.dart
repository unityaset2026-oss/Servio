import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servio/features/emergency/data/emergency_repository.dart';
import 'package:servio/features/emergency/domain/live_location.dart';
import 'package:servio/features/emergency/presentation/controllers/live_tracking_controller.dart';

class MockEmergencyRepository extends Mock implements EmergencyRepository {}
class MockSupabaseClient extends Mock implements SupabaseClient {}
class FakeLiveLocation extends Fake implements LiveLocation {}

void main() {
  late LiveTrackingController controller;
  late MockEmergencyRepository mockRepository;
  late MockSupabaseClient mockSupabase;

  setUpAll(() {
    registerFallbackValue(FakeLiveLocation());
  });

  setUp(() {
    mockRepository = MockEmergencyRepository();
    mockSupabase = MockSupabaseClient();
    controller = LiveTrackingController(mockRepository, mockSupabase);
  });

  group('LiveTrackingController', () {
    test('initial state has null locations', () {
      expect(controller.state.providerLocation, isNull);
      expect(controller.state.customerLocation, isNull);
      expect(controller.state.distanceKm, isNull);
      expect(controller.state.errorMessage, isNull);
      expect(controller.state.updating, isFalse);
    });

    test('updateMyLocation calls repository and sets updating false',
        () async {
      final location = LiveLocation(
        id: '',
        jobId: 'job-1',
        profileId: 'my-profile',
        latitude: 41.0082,
        longitude: 28.9784,
        expiresAt: DateTime.now().add(const Duration(seconds: 90)),
      );

      when(() => mockRepository.updateLiveLocation(any()))
          .thenAnswer((_) async => location);

      await controller.updateMyLocation(
        jobId: 'job-1',
        profileId: 'my-profile',
        latitude: 41.0082,
        longitude: 28.9784,
      );

      verify(() => mockRepository.updateLiveLocation(any())).called(1);
      expect(controller.state.updating, isFalse);
    });

    test('updateMyLocation sets error on repository failure', () async {
      when(() => mockRepository.updateLiveLocation(any()))
          .thenThrow(Exception('Network error'));

      await controller.updateMyLocation(
        jobId: 'job-1',
        profileId: 'my-profile',
        latitude: 41.0082,
        longitude: 28.9784,
      );

      expect(controller.state.updating, isFalse);
      expect(controller.state.errorMessage, isNotNull);
    });

    test('stopTracking disposes cleanly', () {
      controller.stopTracking();
      // No exception = pass.
    });
  });
}
