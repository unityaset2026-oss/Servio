import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _obscurePassword = true;
  var _confirmError = '';

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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

  String _strengthLabel(BuildContext context, double strength) {
    if (strength <= 0.33) return context.l10n.weak;
    if (strength <= 0.66) return context.l10n.medium;
    return context.l10n.strong;
  }

  Color _strengthColor(double strength) {
    if (strength <= 0.33) return AppColors.error;
    if (strength <= 0.66) return AppColors.warning;
    return AppColors.tertiary;
  }

  bool _validateConfirm() {
    setState(() {
      _confirmError = _passwordController.text == _confirmController.text
          ? ''
          : context.l10n.passwordsDoNotMatch;
    });
    return _confirmError.isEmpty;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_validateConfirm()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .updatePassword(password: _passwordController.text);
    if (!mounted) return;

    if (!success) {
      _showAuthFailure();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.passwordUpdated),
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
        content: Text(failure.localizedMessage(context.l10n)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strength = _passwordStrength(_passwordController.text);
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthScreenHeader(
              title: l10n.newPasswordTitle,
              subtitle: l10n.newPasswordSubtitle,
            ),
            const SizedBox(height: AppSpacing.xl),
            AuthTextField(
              label: l10n.newPassword,
              prefixIcon: Icons.lock_rounded,
              obscureText: _obscurePassword,
              controller: _passwordController,
              focusNode: _passwordFocus,
              autofocus: true,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
              onSubmitted: (_) => _confirmFocus.requestFocus(),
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
              label: l10n.repeatNewPassword,
              prefixIcon: Icons.lock_reset_rounded,
              obscureText: _obscurePassword,
              controller: _confirmController,
              focusNode: _confirmFocus,
              textInputAction: TextInputAction.done,
              errorText: _confirmError.isEmpty ? null : _confirmError,
              onChanged: (_) => setState(() => _confirmError = ''),
              onSubmitted: (_) => _handleSubmit(),
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordStrengthCard(
              strength: strength,
              label: _strengthLabel(context, strength),
              color: _strengthColor(strength),
            ),
            const SizedBox(height: AppSpacing.lg),
            AuthLoadingButton(
              label: l10n.updatePassword,
              isLoading: authState.isLoading,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
