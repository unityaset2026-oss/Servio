import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/auth/data/auth_repository.dart';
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
    ).thenAnswer((_) async => AuthResult.success(fakeSession));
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

  testWidgets('renders email and password fields', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('E-posta'), findsWidgets);
    expect(find.text('Şifre'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsWidgets);
  });

  testWidgets('does NOT show Hizmet Alan / Hizmet Veren role tabs', (
    tester,
  ) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('Hizmet Alan'), findsNothing);
    expect(find.text('Hizmet Veren'), findsNothing);
  });

  testWidgets('shows forgot password link and register link', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    expect(find.text('Şifremi Unuttum'), findsOneWidget);
    expect(find.text('Hesabınız yok mu? Hesap Oluştur'), findsOneWidget);
  });

  testWidgets('can switch to phone login mode', (tester) async {
    final container = createContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(buildApp(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Telefon'));
    await tester.pumpAndSettle();

    expect(find.text('Telefon'), findsWidgets);
    expect(find.text('Kod Gönder'), findsOneWidget);
    expect(find.text('Şifre'), findsNothing);
  });
}
