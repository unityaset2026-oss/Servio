import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:servio/app.dart';
import 'package:servio/core/router/app_router.dart';
import 'package:servio/features/auth/presentation/widgets/servio_logo.dart';
import 'package:servio/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('Servio app renders initial shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ServioApp()));
    await tester.pumpAndSettle(); // Handle all transitions

    // Should find the logo which is present in both Splash and Onboarding
    expect(find.byType(ServioLogo), findsOneWidget);
  });

  testWidgets('Login screen renders identifier login controls', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    expect(find.text('Giriş Yap'), findsWidgets);
    expect(find.text('Telefon veya e-posta'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
    expect(find.text('Şifremi Unuttum'), findsOneWidget);
    expect(find.text('Google ile devam et'), findsOneWidget);
  });
  testWidgets('Servio app dismisses keyboard focus on outside tap', (
    tester,
  ) async {
    final focusNode = FocusNode();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Column(
              children: [
                TextField(focusNode: focusNode),
                const SizedBox(height: 200, child: Text('Outside')),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [routerProvider.overrideWithValue(router)],
        child: const ServioApp(),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.text('Outside'));
    await tester.pump();

    expect(focusNode.hasFocus, isFalse);
    focusNode.dispose();
  });
}
