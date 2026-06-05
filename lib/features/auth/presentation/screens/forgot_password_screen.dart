import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../controllers/auth_providers.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  var _isSubmitted = false;
  var _emailError = '';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final error = Validators.compose([Validators.required, Validators.email])(
      _emailController.text,
    );

    setState(() => _emailError = error ?? '');
    if (error != null) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: _emailController.text.trim());
    if (!mounted) return;

    if (success) {
      setState(() => _isSubmitted = true);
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

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Şifremi Unuttum',
            subtitle:
                'E-posta adresinizi girin, şifre sıfırlama bağlantısını gönderelim.',
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            label: 'E-posta',
            hintText: 'ornek@servio.com',
            prefixIcon: Icons.mail_rounded,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            validator: Validators.compose([
              Validators.required,
              Validators.email,
            ]),
            errorText: _emailError.isEmpty ? null : _emailError,
            onChanged: (_) => setState(() {
              _emailError = '';
              _isSubmitted = false;
            }),
            onSubmitted: (_) => _handleSubmit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthLoadingButton(
            label: 'Sıfırlama Bağlantısı Gönder',
            isLoading: authState.isLoading,
            onPressed: _handleSubmit,
          ),
          if (_isSubmitted) ...[
            const SizedBox(height: AppSpacing.md),
            const _SuccessPreview(),
          ],
          const SizedBox(height: AppSpacing.md),
          Center(
            child: TextButton(
              onPressed: () => context.go(RoutePaths.login),
              child: const Text('Giriş ekranına dön'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessPreview extends StatelessWidget {
  const _SuccessPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: AppColors.tertiary.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.tertiary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Bağlantı gönderildiğinde gelen kutunuzu ve spam klasörünüzü kontrol edin.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
