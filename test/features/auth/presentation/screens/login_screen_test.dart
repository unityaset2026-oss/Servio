import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/data/auth_repository.dart';
import 'package:servio/features/auth/domain/auth_failure.dart';
import 'package:servio/features/auth/domain/auth_result.dart';
import 'package:servio/features/auth/domain/auth_session.dart';
import 'package:servio/features/auth/domain/auth_user.dart';
import 'package:servio/features/auth/domain/user_role.dart';
import 'package:servio/features/auth/presentation/controllers/auth_providers.dart';
import 'package:servio/features/auth/presentation/screens/login_screen.dart';
import 'package:servio/features/profile/presentation/controllers/profile_setup_controller.dart';
import 'package:servio/features/profile/presentation/controllers/profile_providers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class _FakeAuthSession extends Fake implements AuthSession {
  @override
  AuthUser get user => AuthUser(
    id: 'user-1',
    fullName: 'Test User',
    email: 'test@test.com',
    role: UserRole.customer,
  );
}

void main() {
  final mockAuthRepo = MockAuthRepository();

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
        profileSetupControllerProvider.overrideWith(
          (ref) => ProfileSetupController(
            ref.watch(profileRepositoryProvider),
            null as dynamic,
          ),
        ),
      ],
    );
  }

  setUp(() {
    registerFallbackValue(UserRole.customer);
    final fakeSession = _FakeAuthSession();
    registerFallbackValue(fakeSession);
    when(
      () => mockAuthRepo.authStateChanges(),
    ).thenAnswer((_) => Stream.value(fakeSession));

    when(
      () => mockAuthRepo.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
        role: any(named: 'role'),
      ),
    ).thenAnswer(
      (_) async => const AuthResult.failure(AuthFailure.invalidCredentials()),
    );
    when(
      () => mockAuthRepo.signInWithPhonePassword(
        phone: any(named: 'phone'),
        password: any(named: 'password'),
        role: any(named: 'role'),
      ),
    ).thenAnswer(
      (_) async => const AuthResult.failure(AuthFailure.invalidCredentials()),
    );
    when(
      () => mockAuthRepo.requestPhoneOtp(
        phone: any(named: 'phone'),
        role: any(named: 'role'),
      ),
    ).thenAnswer((_) async => const AuthResult.success(null));
  });

  Widget buildApp(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/auth/login',
          routes: [
            GoRoute(
              path: '/auth/login',
              builder: (context, state) => const LoginScreen(),
            ),
            GoRoute(
              path: '/',
              builder: (context, state) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: '/auth/otp',
              builder: (context, state) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('renders identifier and password fields', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('Telefon veya e-posta'), findsOneWidget);
    expect(find.text('Şifre'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsWidgets);
  });

  testWidgets('does NOT show auth method or role tabs', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('Hizmet Alan'), findsNothing);
    expect(find.text('Hizmet Veren'), findsNothing);
    expect(find.text('Telefon'), findsNothing);
    expect(find.text('E-posta'), findsNothing);
  });

  testWidgets('shows forgot password link and register link', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('Şifremi Unuttum'), findsOneWidget);
    expect(find.text('Hesabınız yok mu? Hesap Oluştur'), findsOneWidget);
  });

  testWidgets('submits phone identifier with password', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Telefon veya e-posta'),
      '5449721371',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Şifre'),
      'password123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Giriş Yap'));
    await tester.pumpAndSettle();

    verify(
      () => mockAuthRepo.signInWithPhonePassword(
        phone: '+905449721371',
        password: 'password123',
        role: any(named: 'role'),
      ),
    ).called(1);
  });

  testWidgets('submits email identifier with password', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Telefon veya e-posta'),
      'mehmet@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Şifre'),
      'password123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Giriş Yap'));
    await tester.pumpAndSettle();

    verify(
      () => mockAuthRepo.signInWithEmail(
        email: 'mehmet@gmail.com',
        password: 'password123',
        role: any(named: 'role'),
      ),
    ).called(1);
  });
}
