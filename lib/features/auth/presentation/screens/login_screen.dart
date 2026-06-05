import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../domain/user_role.dart';
import '../controllers/auth_providers.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_segmented_tabs.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/login_hint_card.dart';
import '../widgets/social_auth_buttons.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  var _obscurePassword = true;
  var _emailError = '';
  var _passwordError = '';

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    var valid = true;
    setState(() {
      _emailError =
          Validators.compose([Validators.required, Validators.email])(
            _emailController.text,
          ) ??
          '';
      _passwordError =
          Validators.required(_passwordController.text, 'Şifre') ?? '';
      if (_emailError.isNotEmpty || _passwordError.isNotEmpty) valid = false;
    });
    return valid;
  }

  Future<void> _handleSubmit() async {
    if (!_validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;

    if (success) {
      context.go(RoutePaths.home);
      return;
    }
    _showAuthFailure();
  }

  void _showAuthFailure() {
    final failure = ref.read(authControllerProvider).failure;
    if (failure == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure.message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isProvider = authState.selectedRole == UserRole.provider;

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.welcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Giriş Yap',
            subtitle:
                'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.',
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthSegmentedTabs<UserRole>(
            selected: authState.selectedRole,
            onChanged: ref.read(authControllerProvider.notifier).selectRole,
            items: const [
              AuthSegmentItem(label: 'Hizmet Alan', value: UserRole.customer),
              AuthSegmentItem(label: 'Hizmet Veren', value: UserRole.provider),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            label: 'E-posta',
            hintText: 'ornek@servio.com',
            prefixIcon: Icons.mail_rounded,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            focusNode: _emailFocus,
            autofocus: true,
            textInputAction: TextInputAction.next,
            validator: Validators.compose([
              Validators.required,
              Validators.email,
            ]),
            errorText: _emailError.isEmpty ? null : _emailError,
            onChanged: (_) => setState(() => _emailError = ''),
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Şifre',
            hintText: 'Şifrenizi girin',
            prefixIcon: Icons.lock_rounded,
            obscureText: _obscurePassword,
            controller: _passwordController,
            focusNode: _passwordFocus,
            textInputAction: TextInputAction.done,
            validator: Validators.required,
            errorText: _passwordError.isEmpty ? null : _passwordError,
            onChanged: (_) => setState(() => _passwordError = ''),
            onSubmitted: (_) => _handleSubmit(),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go(RoutePaths.forgotPassword),
              child: const Text('Şifremi Unuttum'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthLoadingButton(
            label: 'Giriş Yap',
            isLoading: authState.isLoading,
            onPressed: _handleSubmit,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SocialAuthButtons(),
          const SizedBox(height: AppSpacing.lg),
          LoginHintCard(isProvider: isProvider),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: TextButton(
              onPressed: () => context.go(RoutePaths.register),
              child: const Text('Hesabınız yok mu? Hesap Oluştur'),
            ),
          ),
        ],
      ),
    );
  }
}
