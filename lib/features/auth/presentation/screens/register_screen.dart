import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/consent_tile.dart';
import '../widgets/password_strength_card.dart';
import '../widgets/register_form_fields.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  var _nameError = '';
  var _phoneError = '';
  var _emailError = '';
  var _passwordError = '';
  var _acceptedKvkk = false;
  var _acceptedAgreement = false;
  var _acceptedMarketing = false;
  var _obscurePassword = true;
  var _isLoading = false;

  bool get _canContinue => _acceptedKvkk && _acceptedAgreement;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
    setState(() {
      _nameError =
          Validators.compose([Validators.required, Validators.minLength(3)])(
            _nameController.text,
          ) ??
          '';
      _phoneError =
          Validators.compose([Validators.required, Validators.phone])(
            _phoneController.text,
          ) ??
          '';
      _emailError =
          Validators.compose([Validators.required, Validators.email])(
            _emailController.text,
          ) ??
          '';
      _passwordError = _validatePassword(_passwordController.text) ?? '';
    });
    return [
      _nameError,
      _phoneError,
      _emailError,
      _passwordError,
    ].every((error) => error.isEmpty);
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

    setState(() => _isLoading = true);

    // TODO: Supabase auth entegrasyonu
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isLoading = false);

    final phone = _phoneController.text.replaceAll(RegExp(r'\s+'), '');
    context.go(RoutePaths.otp, extra: phone);
  }

  @override
  Widget build(BuildContext context) {
    final strength = _passwordStrength(_passwordController.text);

    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Hesap Oluştur',
            subtitle: 'Servio hesabınızı birkaç adımda oluşturun.',
            showLogo: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          RegisterFormFields(
            nameController: _nameController,
            phoneController: _phoneController,
            emailController: _emailController,
            passwordController: _passwordController,
            nameError: _nameError,
            phoneError: _phoneError,
            emailError: _emailError,
            passwordError: _passwordError,
            obscurePassword: _obscurePassword,
            onClearNameError: () => setState(() => _nameError = ''),
            onClearPhoneError: () => setState(() => _phoneError = ''),
            onClearEmailError: () => setState(() => _emailError = ''),
            onClearPasswordError: () => setState(() => _passwordError = ''),
            onTogglePassword: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            onSubmit: _handleSubmit,
          ),
          const SizedBox(height: AppSpacing.sm),
          PasswordStrengthCard(
            strength: strength,
            label: _strengthLabel(strength),
            color: _strengthColor(strength),
          ),
          const SizedBox(height: AppSpacing.lg),
          ConsentTile(
            value: _acceptedKvkk,
            text: 'KVKK Aydınlatma Metni\'ni okudum ve kabul ediyorum',
            isRequired: true,
            onChanged: (value) => setState(() => _acceptedKvkk = value),
          ),
          ConsentTile(
            value: _acceptedAgreement,
            text: 'Kullanıcı Sözleşmesi\'ni kabul ediyorum',
            isRequired: true,
            onChanged: (value) => setState(() => _acceptedAgreement = value),
          ),
          ConsentTile(
            value: _acceptedMarketing,
            text: 'Ticari elektronik ileti almak istiyorum',
            onChanged: (value) => setState(() => _acceptedMarketing = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthLoadingButton(
            label: 'Devam Et',
            isLoading: _isLoading,
            onPressed: _canContinue ? _handleSubmit : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () => context.go(RoutePaths.login),
              child: const Text('Zaten hesabınız var mı? Giriş Yap'),
            ),
          ),
        ],
      ),
    );
  }
}
