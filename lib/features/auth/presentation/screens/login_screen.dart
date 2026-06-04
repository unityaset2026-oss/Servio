import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_segmented_tabs.dart';
import '../widgets/auth_shell.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/login_hint_card.dart';
import '../widgets/servio_logo.dart';

enum _AudienceTab { customer, provider }

enum _LoginMethod { phone, email }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  var _audienceTab = _AudienceTab.customer;
  var _loginMethod = _LoginMethod.phone;
  var _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final isProvider = _audienceTab == _AudienceTab.provider;

    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ServioLogo(fontSize: 28),
          const SizedBox(height: AppSpacing.xl),
          Text('Giriş Yap', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isProvider
                ? 'Hizmet veren panelinize erişin, talepleri ve kazançlarınızı yönetin.'
                : 'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.',
            style: Theme.of(context).textTheme.bodyLarge,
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
          AuthSegmentedTabs<_LoginMethod>(
            selected: _loginMethod,
            onChanged: (value) => setState(() => _loginMethod = value),
            items: const [
              AuthSegmentItem(label: 'Telefon', value: _LoginMethod.phone),
              AuthSegmentItem(label: 'E-posta', value: _LoginMethod.email),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_loginMethod == _LoginMethod.phone)
            const AuthTextField(
              label: 'Telefon',
              hintText: '5XX XXX XX XX',
              prefixIcon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
            )
          else ...[
            const AuthTextField(
              label: 'E-posta',
              hintText: 'ornek@servio.com',
              prefixIcon: Icons.mail_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Şifre',
              hintText: 'Şifrenizi girin',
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go(RoutePaths.forgotPassword),
                child: const Text('Şifremi Unuttum'),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_loginMethod == _LoginMethod.phone) {
                  context.go(RoutePaths.otp);
                }
              },
              child: Text(
                _loginMethod == _LoginMethod.phone
                    ? 'SMS Kodu Gönder'
                    : 'Giriş Yap',
              ),
            ),
          ),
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
