import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  var _isLoading = false;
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

    setState(() => _isLoading = true);

    // TODO: Supabase auth entegrasyonu
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isSubmitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Şifremi Unuttum',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'E-posta adresinizi girin, şifre sıfırlama bağlantısını gönderelim.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            label: 'E-posta',
            hintText: 'ornek@servio.com',
            prefixIcon: Icons.mail_rounded,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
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
            isLoading: _isLoading,
            onPressed: _handleSubmit,
          ),
          if (_isSubmitted) ...[
            const SizedBox(height: AppSpacing.lg),
            const _SuccessPreview(),
          ],
          const SizedBox(height: AppSpacing.lg),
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
        color: AppColors.tertiary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.tertiary.withValues(alpha: 0.3)),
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
