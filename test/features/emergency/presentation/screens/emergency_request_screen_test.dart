import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:servio/features/catalog/data/catalog_repository.dart';
import 'package:servio/features/catalog/domain/category.dart';
import 'package:servio/features/catalog/presentation/controllers/catalog_providers.dart';
import 'package:servio/features/emergency/data/emergency_repository.dart';
import 'package:servio/features/emergency/presentation/controllers/emergency_providers.dart';
import 'package:servio/features/emergency/presentation/screens/emergency_request_screen.dart';

import '../../../../helpers/supabase_mocks.dart';

class MockEmergencyRepository extends Mock implements EmergencyRepository {}
class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MockEmergencyRepository mockEmergencyRepo;
  late MockCatalogRepository mockCatalogRepo;
  late MockSupabaseClient mockSupabase;
  late MockSupabaseQueryBuilder mockQueryBuilder;

  setUp(() {
    mockEmergencyRepo = MockEmergencyRepository();
    mockCatalogRepo = MockCatalogRepository();
    mockSupabase = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();

    // Stub getCategories so activeCategoriesProvider resolves.
    when(() => mockCatalogRepo.getCategories()).thenAnswer(
      (_) async => <Category>[],
    );
    // Stub SupabaseClient.from() since catalogRepository might use it.
    when(() => mockSupabase.from(any())).thenAnswer((_) => mockQueryBuilder);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        emergencyRepositoryProvider.overrideWithValue(mockEmergencyRepo),
        catalogRepositoryProvider.overrideWithValue(mockCatalogRepo),
      ],
      child: const MaterialApp(home: EmergencyRequestScreen()),
    );
  }

  group('EmergencyRequestScreen', () {
    testWidgets('renders AppBar with title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      // Allow async providers to settle.
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verify AppBar title is present.
      expect(find.text('Acil Servis Çağrısı'), findsOneWidget);
    });
  });
}
