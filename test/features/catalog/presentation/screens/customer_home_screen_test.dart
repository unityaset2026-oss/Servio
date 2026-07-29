import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:servio/core/constants/route_paths.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/catalog/presentation/controllers/customer_home_provider.dart';
import 'package:servio/features/catalog/presentation/screens/customer_home_screen.dart';
import 'package:servio/features/profile/domain/profile.dart';
import 'package:servio/features/profile/presentation/controllers/profile_view_providers.dart';
import 'package:servio/l10n/generated/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';

void main() {
  testWidgets('map action opens provider map with nearby filters', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RoutePaths.home,
      routes: [
        GoRoute(
          path: RoutePaths.home,
          builder: (context, state) =>
              const Scaffold(body: CustomerHomeScreen()),
        ),
        GoRoute(
          path: RoutePaths.providerMap,
          builder: (context, state) => Scaffold(
            body: Text(state.uri.toString(), textDirection: TextDirection.ltr),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            (ref) => MockAuthController(role: UserRole.customer),
          ),
          profileViewProvider('test-user-1').overrideWith(
            (ref) async => ProfileViewState(
              profile: const Profile(
                id: 'test-user-1',
                fullName: 'Test User',
                role: UserRole.customer,
                city: 'Istanbul',
                district: 'Kadikoy',
              ),
            ),
          ),
          customerHomeDataProvider.overrideWith(
            (ref) async => const CustomerHomeData(
              nearbyCity: 'Istanbul',
              nearbyDistrict: 'Kadikoy',
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Haritayı Aç'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Haritayı Aç'));
    await tester.pumpAndSettle();

    expect(
      find.text('/providers/map?city=Istanbul&district=Kadikoy'),
      findsOneWidget,
    );
  });
}
