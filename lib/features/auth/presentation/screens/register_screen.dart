import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/servio_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  var _acceptedKvkk = false;
  var _acceptedAgreement = false;
  var _acceptedMarketing = false;
  var _obscurePassword = true;

  bool get _canContinue => _acceptedKvkk && _acceptedAgreement;

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ServioLogo(fontSize: 28),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Hesap Oluştur',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Servio hesabınızı birkaç adımda oluşturun.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          const AuthTextField(
            label: 'Ad Soyad',
            prefixIcon: Icons.person_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          const AuthTextField(
            label: 'Telefon',
            hintText: '5XX XXX XX XX',
            prefixIcon: Icons.phone_rounded,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          const AuthTextField(
            label: 'E-posta',
            hintText: 'ornek@servio.com',
            prefixIcon: Icons.mail_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Şifre',
            hintText: 'En az 8 karakter',
            prefixIcon: Icons.lock_rounded,
            obscureText: _obscurePassword,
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
          const SizedBox(height: AppSpacing.xs),
          Text(
            'En az 8 karakter, bir harf ve bir rakam içermelidir.',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          _ConsentTile(
            value: _acceptedKvkk,
            text: 'KVKK Aydınlatma Metni\'ni okudum ve kabul ediyorum',
            isRequired: true,
            onChanged: (value) => setState(() => _acceptedKvkk = value),
          ),
          _ConsentTile(
            value: _acceptedAgreement,
            text: 'Kullanıcı Sözleşmesi\'ni kabul ediyorum',
            isRequired: true,
            onChanged: (value) => setState(() => _acceptedAgreement = value),
          ),
          _ConsentTile(
            value: _acceptedMarketing,
            text: 'Ticari elektronik ileti almak istiyorum',
            onChanged: (value) => setState(() => _acceptedMarketing = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canContinue ? () => context.go(RoutePaths.otp) : null,
              child: const Text('Devam Et'),
            ),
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

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.text,
    required this.onChanged,
    this.isRequired = false,
  });

  final bool value;
  final String text;
  final bool isRequired;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: value,
      onChanged: (value) => onChanged(value ?? false),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.secondary,
      title: Text(
        isRequired ? '$text *' : text,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
