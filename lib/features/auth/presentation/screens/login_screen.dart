import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/validators/validators.dart';
import '../controllers/auth_providers.dart';
import '../controllers/auth_controller.dart';
import '../navigation/auth_redirector.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_method_toggle.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/login_hint_card.dart';
import '../widgets/phone_formatter.dart';
import '../widgets/social_auth_buttons.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  var _selectedMethodIndex = 1; // AuthMethodToggle order: phone, email.
  var _obscurePassword = true;

  @override
  void dispose() {
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMethodIndex == 0) {
      final phone = normalizeTurkishMobileNumber(_phoneController.text);
      final success = await ref
          .read(authControllerProvider.notifier)
          .requestPhoneOtp(phone: phone);
      if (!mounted) return;

      if (success) {
        context.go(RoutePaths.otp, extra: phone);
      }
      return;
    }

    final success = await ref
        .read(authControllerProvider.notifier)
        .signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;

    if (success) {
      await AuthRedirector.goAfterAuth(context: context, ref: ref);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthControllerState>(authControllerProvider, (previous, next) {
      if (next.failure != null && next.failure != previous?.failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final authState = ref.watch(authControllerProvider);

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.welcome,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthScreenHeader(
              title: 'Giriş Yap',
              subtitle:
                  'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.',
            ),
            const SizedBox(height: AppSpacing.xl),
            AuthMethodToggle(
              selectedIndex: _selectedMethodIndex,
              onChanged: (index) {
                setState(() => _selectedMethodIndex = index);
                ref.read(authControllerProvider.notifier).clearFailure();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (_selectedMethodIndex == 0) ...[
              AuthTextField(
                label: 'Telefon',
                hintText: '5XX XXX XX XX',
                prefixIcon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                controller: _phoneController,
                focusNode: _phoneFocus,
                autofocus: true,
                textInputAction: TextInputAction.done,
                inputFormatters: [PhoneFormatter()],
                validator: Validators.compose([
                  Validators.required,
                  Validators.phone,
                ]),
                onSubmitted: (_) => _handleSubmit(),
              ),
            ] else ...[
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
            ],
            const SizedBox(height: AppSpacing.xs),
            if (_selectedMethodIndex == 1)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go(RoutePaths.forgotPassword),
                  child: const Text('Şifremi Unuttum'),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            AuthLoadingButton(
              label: _selectedMethodIndex == 0 ? 'Kod Gönder' : 'Giriş Yap',
              isLoading: authState.isLoading,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: AppSpacing.lg),
            const SocialAuthButtons(),
            const SizedBox(height: AppSpacing.lg),
            const LoginHintCard(),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: TextButton(
                onPressed: () => context.go(RoutePaths.register),
                child: const Text('Hesabınız yok mu? Hesap Oluştur'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
