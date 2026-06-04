import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import 'auth_text_field.dart';
import 'phone_formatter.dart';

class RegisterFormFields extends StatelessWidget {
  const RegisterFormFields({
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.passwordController,
    required this.nameError,
    required this.phoneError,
    required this.emailError,
    required this.passwordError,
    required this.obscurePassword,
    required this.onClearNameError,
    required this.onClearPhoneError,
    required this.onClearEmailError,
    required this.onClearPasswordError,
    required this.onTogglePassword,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String nameError;
  final String phoneError;
  final String emailError;
  final String passwordError;
  final bool obscurePassword;
  final VoidCallback onClearNameError;
  final VoidCallback onClearPhoneError;
  final VoidCallback onClearEmailError;
  final VoidCallback onClearPasswordError;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AuthTextField(
          label: 'Ad Soyad',
          prefixIcon: Icons.person_rounded,
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required,
            Validators.minLength(3),
          ]),
          errorText: nameError.isEmpty ? null : nameError,
          onChanged: (_) => onClearNameError(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Telefon',
          hintText: '5XX XXX XX XX',
          prefixIcon: Icons.phone_rounded,
          keyboardType: TextInputType.phone,
          controller: phoneController,
          textInputAction: TextInputAction.next,
          inputFormatters: [PhoneFormatter()],
          validator: Validators.compose([
            Validators.required,
            Validators.phone,
          ]),
          errorText: phoneError.isEmpty ? null : phoneError,
          onChanged: (_) => onClearPhoneError(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'E-posta',
          hintText: 'ornek@servio.com',
          prefixIcon: Icons.mail_rounded,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required,
            Validators.email,
          ]),
          errorText: emailError.isEmpty ? null : emailError,
          onChanged: (_) => onClearEmailError(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Şifre',
          hintText: 'En az 8 karakter',
          prefixIcon: Icons.lock_rounded,
          obscureText: obscurePassword,
          controller: passwordController,
          textInputAction: TextInputAction.done,
          errorText: passwordError.isEmpty ? null : passwordError,
          onChanged: (_) => onClearPasswordError(),
          onSubmitted: (_) => onSubmit(),
          suffixIcon: IconButton(
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
            ),
            onPressed: onTogglePassword,
          ),
        ),
      ],
    );
  }
}
