import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/auth_providers.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_strength_card.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _obscurePassword = true;
  var _passwordError = '';
  var _confirmError = '';

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
  }

  double _passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0.0;
    if (value.length >= 8) score += 0.33;
    if (RegExp(r'[a-zA-Z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value)) {
      score += 0.33;
    }
    if (value.length >= 12) score += 0.34;
    return score.clamp(0.0, 1.0);
  }

  String _strengthLabel(double strength) {
    if (strength <= 0.33) return 'Zayıf';
    if (strength <= 0.66) return 'Orta';
    return 'Güçlü';
  }

  Color _strengthColor(double strength) {
    if (strength <= 0.33) return AppColors.error;
    if (strength <= 0.66) return AppColors.warning;
    return AppColors.tertiary;
  }

  bool _validate() {
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    setState(() {
      _passwordError = _validatePassword(password) ?? '';
      _confirmError = password == confirm ? '' : 'Şifreler eşleşmiyor';
    });
    return _passwordError.isEmpty && _confirmError.isEmpty;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return 'Şifre zorunludur';
    if (value.length < 8) return 'Şifre en az 8 karakter olmalıdır';
    if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
      return 'Şifre en az bir harf içermelidir';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Şifre en az bir rakam içermelidir';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (!_validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(password: _passwordController.text);
    if (!mounted) return;

    if (!success) {
      _showAuthFailure();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Şifreniz başarıyla güncellendi'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.go(RoutePaths.login);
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
    final strength = _passwordStrength(_passwordController.text);
    final authState = ref.watch(authControllerProvider);

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Yeni Şifre Belirle',
            subtitle: 'Hesabınız için güvenli bir şifre oluşturun.',
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            label: 'Yeni şifre',
            prefixIcon: Icons.lock_rounded,
            obscureText: _obscurePassword,
            controller: _passwordController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _passwordError.isEmpty ? null : _passwordError,
            onChanged: (_) => setState(() => _passwordError = ''),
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
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Yeni şifre tekrar',
            prefixIcon: Icons.lock_reset_rounded,
            obscureText: _obscurePassword,
            controller: _confirmController,
            textInputAction: TextInputAction.done,
            errorText: _confirmError.isEmpty ? null : _confirmError,
            onChanged: (_) => setState(() => _confirmError = ''),
            onSubmitted: (_) => _handleSubmit(),
          ),
          const SizedBox(height: AppSpacing.md),
          PasswordStrengthCard(
            strength: strength,
            label: _strengthLabel(strength),
            color: _strengthColor(strength),
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthLoadingButton(
            label: 'Şifreyi Güncelle',
            isLoading: authState.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
