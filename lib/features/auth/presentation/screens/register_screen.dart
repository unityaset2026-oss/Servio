import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/validators/validators.dart';
import '../../domain/user_role.dart';
import '../controllers/auth_providers.dart';
import '../controllers/auth_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../navigation/auth_redirector.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/consent_tile.dart';
import '../widgets/phone_formatter.dart';
import '../../../profile/domain/profile_draft.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  var _acceptedKvkk = false;
  var _acceptedAgreement = false;
  var _obscurePassword = true;

  bool get _canContinue => _acceptedKvkk && _acceptedAgreement;

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final phone = normalizeTurkishMobileNumber(_phoneController.text);
    ref.read(authControllerProvider.notifier).selectRole(UserRole.customer);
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
      _storeProfilePrefill(phone);
      final didRedirect = await AuthRedirector.goAfterAuth(
        context: context,
        ref: ref,
        forceProfileSetup: true,
      );
      if (!mounted) return;
      if (!didRedirect) {
        // Mark onboarding as seen so the router does not redirect from
        // login back to onboarding (which ends at welcome).
        ref.read(onboardingControllerProvider.notifier).complete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hesabınız oluşturuldu. Devam etmek için e-posta doğrulamasını '
              'tamamlayın.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go(RoutePaths.login);
      }
      return;
    }
  }

  void _storeProfilePrefill(String phone) {
    final authState = ref.read(authControllerProvider);
    final session = authState.session;
    if (session == null) return;

    final fullName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final profileController = ref.read(profileSetupControllerProvider.notifier);

    profileController.updateCustomerDraft(
      ProfileDraft(
        userId: session.user.id,
        fullName: fullName,
        phone: phone,
        email: email,
      ),
    );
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
              title: 'Hesap Oluştur',
              subtitle: 'Servio hesabınızı oluşturun.',
            ),
            const SizedBox(height: AppSpacing.xl),
            AuthTextField(
              label: 'Ad Soyad',
              prefixIcon: Icons.person_rounded,
              controller: _nameController,
              focusNode: _nameFocus,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: Validators.compose([
                Validators.required,
                Validators.minLength(3),
              ]),
              onSubmitted: (_) => _phoneFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Telefon',
              hintText: '5XX XXX XX XX',
              prefixIcon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              controller: _phoneController,
              focusNode: _phoneFocus,
              textInputAction: TextInputAction.next,
              inputFormatters: [PhoneFormatter()],
              validator: Validators.compose([
                Validators.required,
                Validators.phone,
              ]),
              onSubmitted: (_) => _emailFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'E-posta',
              hintText: 'ornek@servio.com',
              prefixIcon: Icons.mail_rounded,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              focusNode: _emailFocus,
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
              hintText: 'En az 8 karakter',
              prefixIcon: Icons.lock_rounded,
              obscureText: _obscurePassword,
              controller: _passwordController,
              focusNode: _passwordFocus,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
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
            const SizedBox(height: AppSpacing.md),
            Center(
              child: TextButton(
                onPressed: () => context.go(RoutePaths.login),
                child: const Text('Zaten hesabınız var mı? Giriş Yap'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
