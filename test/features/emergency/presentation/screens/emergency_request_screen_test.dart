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
import 'package:servio/l10n/generated/app_localizations.dart';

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

    when(() => mockCatalogRepo.getCategories()).thenAnswer(
      (_) async => <Category>[],
    );
    when(() => mockSupabase.from(any())).thenAnswer((_) => mockQueryBuilder);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        emergencyRepositoryProvider.overrideWithValue(mockEmergencyRepo),
        catalogRepositoryProvider.overrideWithValue(mockCatalogRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: EmergencyRequestScreen(),
      ),
    );
  }

  group('EmergencyRequestScreen', () {
    testWidgets('renders AppBar with title without radius slider', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    });
  });
}
