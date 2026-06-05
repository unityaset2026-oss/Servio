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
import '../widgets/consent_tile.dart';
import '../widgets/phone_formatter.dart';
import '../widgets/social_auth_buttons.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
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
      _passwordError = Validators.password(_passwordController.text) ?? '';
    });
    return [
      _nameError,
      _phoneError,
      _emailError,
      _passwordError,
    ].every((e) => e.isEmpty);
  }

  Future<void> _handleSubmit() async {
    if (!_validate()) return;

    final phone = _phoneController.text.replaceAll(RegExp(r'\s+'), '');
    final success = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          fullName: _nameController.text.trim(),
          phone: phone,
          email: _emailController.text.trim(),
          password: _passwordController.text,
          acceptedKvkk: _acceptedKvkk,
          acceptedAgreement: _acceptedAgreement,
          acceptedMarketing: false,
        );
    if (!mounted) return;

    if (success) {
      context.go(RoutePaths.otp, extra: phone);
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
      fallbackRoute: RoutePaths.welcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthScreenHeader(
            title: 'Hesap Oluştur',
            subtitle: 'Servio hesabınızı oluşturun.',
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
            isLoading: authState.isLoading,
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
