import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/app.dart';
import 'package:servio/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('Servio app renders initial shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ServioApp()));

    expect(find.text('Başla'), findsOneWidget);
    expect(
      find.text('Teknik servis ihtiyaçlarınız için güvenli pazaryeri'),
      findsOneWidget,
    );
  });

  testWidgets('Login screen switches audience and login method tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Hizmet Alan'), findsOneWidget);
    expect(find.text('Hizmet Veren'), findsOneWidget);
    expect(find.text('Telefon'), findsWidgets);

    await tester.tap(find.text('E-posta'));
    await tester.pumpAndSettle();

    expect(find.text('Şifre'), findsOneWidget);
    expect(find.text('Şifremi Unuttum'), findsOneWidget);

    await tester.tap(find.text('Hizmet Veren'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Hizmet veren panelinize erişin, talepleri ve kazançlarınızı yönetin.',
      ),
      findsOneWidget,
    );
  });
}
