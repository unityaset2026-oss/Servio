import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../widgets/auth_segmented_tabs.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_method_toggle.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/login_hint_card.dart';
import '../widgets/login_credential_fields.dart';
import '../widgets/social_auth_buttons.dart';

enum _AudienceTab { customer, provider }

enum _LoginMethod { phone, email }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  late final _phoneController = TextEditingController();
  late final _emailController = TextEditingController();
  late final _passwordController = TextEditingController();

  var _audienceTab = _AudienceTab.customer;
  var _loginMethod = _LoginMethod.phone;
  var _obscurePassword = true;
  var _isLoading = false;
  var _phoneError = '';
  var _emailError = '';
  var _passwordError = '';

  @override
  void dispose() {
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchMethod(_LoginMethod method) {
    setState(() {
      _loginMethod = method;
      _phoneError = '';
      _emailError = '';
      _passwordError = '';
    });
  }

  bool _validate() {
    var valid = true;
    setState(() {
      if (_loginMethod == _LoginMethod.phone) {
        _phoneError =
            Validators.compose([Validators.required, Validators.phone])(
              _phoneController.text,
            ) ??
            '';
        if (_phoneError.isNotEmpty) valid = false;
      } else {
        _emailError =
            Validators.compose([Validators.required, Validators.email])(
              _emailController.text,
            ) ??
            '';
        _passwordError =
            Validators.required(_passwordController.text, 'Şifre') ?? '';
        if (_emailError.isNotEmpty || _passwordError.isNotEmpty) valid = false;
      }
    });
    return valid;
  }

  Future<void> _handleSubmit() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);

    // TODO: Supabase auth entegrasyonu
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (_loginMethod == _LoginMethod.phone) {
      final phone = _phoneController.text.replaceAll(RegExp(r'\s+'), '');
      context.go(RoutePaths.otp, extra: phone);
    } else {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isProvider = _audienceTab == _AudienceTab.provider;

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.welcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthScreenHeader(
            title: 'Giriş Yap',
            subtitle: isProvider
                ? 'Hizmet veren panelinize erişin, talepleri ve kazançlarınızı yönetin.'
                : 'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthSegmentedTabs<_AudienceTab>(
            selected: _audienceTab,
            onChanged: (value) => setState(() => _audienceTab = value),
            items: const [
              AuthSegmentItem(
                label: 'Hizmet Alan',
                value: _AudienceTab.customer,
              ),
              AuthSegmentItem(
                label: 'Hizmet Veren',
                value: _AudienceTab.provider,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthMethodToggle(
            selectedIndex: _loginMethod.index,
            onChanged: (index) => _switchMethod(_LoginMethod.values[index]),
          ),
          const SizedBox(height: AppSpacing.lg),
          LoginCredentialFields(
            isPhoneMethod: _loginMethod == _LoginMethod.phone,
            phoneController: _phoneController,
            emailController: _emailController,
            passwordController: _passwordController,
            phoneFocus: _phoneFocus,
            emailFocus: _emailFocus,
            passwordFocus: _passwordFocus,
            phoneError: _phoneError,
            emailError: _emailError,
            passwordError: _passwordError,
            obscurePassword: _obscurePassword,
            onClearPhoneError: () => setState(() => _phoneError = ''),
            onClearEmailError: () => setState(() => _emailError = ''),
            onClearPasswordError: () => setState(() => _passwordError = ''),
            onTogglePassword: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            onSubmit: _handleSubmit,
          ),
          if (_loginMethod == _LoginMethod.email)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go(RoutePaths.forgotPassword),
                child: const Text('Şifremi Unuttum'),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          AuthLoadingButton(
            label: _loginMethod == _LoginMethod.phone
                ? 'SMS Kodu Gönder'
                : 'Giriş Yap',
            isLoading: _isLoading,
            onPressed: _handleSubmit,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SocialAuthButtons(),
          const SizedBox(height: AppSpacing.lg),
          LoginHintCard(isProvider: isProvider),
          const SizedBox(height: AppSpacing.lg),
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
