import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/catalog/presentation/controllers/provider_home_provider.dart';
import 'package:servio/features/catalog/presentation/screens/provider_home_screen.dart';
import 'package:servio/features/jobs/domain/job.dart';
import 'package:servio/features/jobs/domain/job_status.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  Widget wrap({ProviderHomeData homeData = const ProviderHomeData()}) {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => MockAuthController(role: UserRole.provider),
        ),
        profileSetupControllerProvider.overrideWith(
          (ref) => MockProfileSetupController(role: UserRole.provider),
        ),
        providerHomeDataProvider.overrideWith((ref) async => homeData),
      ],
      child: const MaterialApp(home: Scaffold(body: ProviderHomeScreen())),
    );
  }

  testWidgets('ProviderHomeScreen renders without error', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
  });

  testWidgets('shows active jobs from provider home data', (tester) async {
    await tester.pumpWidget(
      wrap(
        homeData: const ProviderHomeData(
          activeJobs: [
            Job(
              id: 'job-1',
              customerId: 'customer-1',
              categoryId: 'cat-1',
              title: 'Kombi bakımı',
              district: 'Kadıköy',
              city: 'İstanbul',
              status: JobStatus.accepted,
              budgetMin: 1500,
              budgetMax: 2000,
            ),
          ],
          activeJobCount: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kombi bakımı'), findsOneWidget);
    expect(find.text('Şu anda aktif işiniz yok.'), findsNothing);
  });

  testWidgets('shows empty states when provider home data is empty', (
    tester,
  ) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('Şu anda aktif işiniz yok.'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Uygun talep bulunmuyor.'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Henüz teklif vermediniz.'), findsOneWidget);
  });
}
