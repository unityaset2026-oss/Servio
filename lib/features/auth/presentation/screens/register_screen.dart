import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/consent_tile.dart';
import '../widgets/phone_formatter.dart';
import '../widgets/social_auth_buttons.dart';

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
  var _obscurePassword = true;
  var _isLoading = false;

  bool get _canContinue => _acceptedKvkk && _acceptedAgreement;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
    ].every((e) => e.isEmpty);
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
    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.welcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Hesap Oluştur',
            subtitle: 'Servio hesabınızı oluşturun.',
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthTextField(
            label: 'Ad Soyad',
            prefixIcon: Icons.person_rounded,
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.compose([
              Validators.required,
              Validators.minLength(3),
            ]),
            errorText: _nameError.isEmpty ? null : _nameError,
            onChanged: (_) => setState(() => _nameError = ''),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Telefon',
            hintText: '5XX XXX XX XX',
            prefixIcon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
            controller: _phoneController,
            textInputAction: TextInputAction.next,
            inputFormatters: [PhoneFormatter()],
            validator: Validators.compose([
              Validators.required,
              Validators.phone,
            ]),
            errorText: _phoneError.isEmpty ? null : _phoneError,
            onChanged: (_) => setState(() => _phoneError = ''),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'E-posta',
            hintText: 'ornek@servio.com',
            prefixIcon: Icons.mail_rounded,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            textInputAction: TextInputAction.next,
            validator: Validators.compose([
              Validators.required,
              Validators.email,
            ]),
            errorText: _emailError.isEmpty ? null : _emailError,
            onChanged: (_) => setState(() => _emailError = ''),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Şifre',
            hintText: 'En az 8 karakter',
            prefixIcon: Icons.lock_rounded,
            obscureText: _obscurePassword,
            controller: _passwordController,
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
          const SizedBox(height: AppSpacing.sm),
          ConsentTile(
            value: _acceptedKvkk,
            text: 'KVKK Aydınlatma Metni\'ni okudum ve kabul ediyorum',
            isRequired: true,
            onChanged: (v) => setState(() => _acceptedKvkk = v),
          ),
          ConsentTile(
            value: _acceptedAgreement,
            text: 'Kullanıcı Sözleşmesi\'ni kabul ediyorum',
            isRequired: true,
            onChanged: (v) => setState(() => _acceptedAgreement = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthLoadingButton(
            label: 'Devam Et',
            isLoading: _isLoading,
            onPressed: _canContinue ? _handleSubmit : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SocialAuthButtons(),
          const SizedBox(height: AppSpacing.md),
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
