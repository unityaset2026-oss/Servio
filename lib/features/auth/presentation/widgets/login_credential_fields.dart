import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import 'auth_text_field.dart';
import 'phone_formatter.dart';

class LoginCredentialFields extends StatelessWidget {
  const LoginCredentialFields({
    required this.isPhoneMethod,
    required this.phoneController,
    required this.emailController,
    required this.passwordController,
    required this.phoneFocus,
    required this.emailFocus,
    required this.passwordFocus,
    required this.phoneError,
    required this.emailError,
    required this.passwordError,
    required this.obscurePassword,
    required this.onClearPhoneError,
    required this.onClearEmailError,
    required this.onClearPasswordError,
    required this.onTogglePassword,
    required this.onSubmit,
    super.key,
  });

  final bool isPhoneMethod;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode phoneFocus;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final String phoneError;
  final String emailError;
  final String passwordError;
  final bool obscurePassword;
  final VoidCallback onClearPhoneError;
  final VoidCallback onClearEmailError;
  final VoidCallback onClearPasswordError;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    if (isPhoneMethod) {
      return AuthTextField(
        label: 'Telefon',
        hintText: '5XX XXX XX XX',
        prefixIcon: Icons.phone_rounded,
        keyboardType: TextInputType.phone,
        controller: phoneController,
        focusNode: phoneFocus,
        autofocus: true,
        textInputAction: TextInputAction.done,
        inputFormatters: [PhoneFormatter()],
        validator: Validators.compose([Validators.required, Validators.phone]),
        errorText: phoneError.isEmpty ? null : phoneError,
        onChanged: (_) => onClearPhoneError(),
        onSubmitted: (_) => onSubmit(),
      );
    }

    return Column(
      children: [
        AuthTextField(
          label: 'E-posta',
          hintText: 'ornek@servio.com',
          prefixIcon: Icons.mail_rounded,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
          focusNode: emailFocus,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required,
            Validators.email,
          ]),
          errorText: emailError.isEmpty ? null : emailError,
          onChanged: (_) => onClearEmailError(),
          onSubmitted: (_) => passwordFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Şifre',
          hintText: 'Şifrenizi girin',
          prefixIcon: Icons.lock_rounded,
          obscureText: obscurePassword,
          controller: passwordController,
          focusNode: passwordFocus,
          textInputAction: TextInputAction.done,
          validator: Validators.required,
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
