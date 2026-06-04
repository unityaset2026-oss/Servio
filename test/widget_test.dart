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

  testWidgets('Login screen renders email login controls', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    expect(find.text('Giriş Yap'), findsWidgets);
    expect(find.text('E-posta'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
    expect(find.text('Şifremi Unuttum'), findsOneWidget);
    expect(find.text('Google ile devam et'), findsOneWidget);
  });
}
