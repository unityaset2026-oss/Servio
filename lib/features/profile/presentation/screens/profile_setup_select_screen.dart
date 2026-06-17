import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/profile_setup_controller.dart';
import 'package:servio/features/auth/presentation/widgets/consent_tile.dart';
import '../widgets/profile_select_card.dart';
import '../widgets/profile_setup_shell.dart';

class ProfileSetupSelectScreen extends ConsumerStatefulWidget {
  const ProfileSetupSelectScreen({super.key});

  @override
  ConsumerState<ProfileSetupSelectScreen> createState() =>
      _ProfileSetupSelectScreenState();
}

class _ProfileSetupSelectScreenState
    extends ConsumerState<ProfileSetupSelectScreen> {
  AccountType? _selectedType;
  var _acceptedKvkk = false;
  var _acceptedAgreement = false;

  bool get _canContinue =>
      _selectedType != null && _acceptedKvkk && _acceptedAgreement;

  void _onContinue() {
    if (!_canContinue) return;

    final controller = ref.read(profileSetupControllerProvider.notifier);
    controller.acceptConsents(kvkk: _acceptedKvkk, agreement: _acceptedAgreement);
    controller.selectAccountType(_selectedType!);

    if (_selectedType == AccountType.provider) {
      context.go(RoutePaths.providerProfileSetup);
    } else {
      context.go(RoutePaths.customerProfileSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSetupShell(
      fallbackRoute: RoutePaths.welcome,
      showBackButton: false,
      showLogo: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xl),
          // Hero section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    color: AppColors.surface,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Servio\'ya\nhoş geldiniz',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surface,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Size en uygun deneyimi hazırlayabilmemiz için\nhesap tipinizi seçin.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.surface.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Section title
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              'Hesap Tipi Seçin',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.3,
              ),
            ),
          ),
          // Cards
          ProfileSelectCard(
            title: 'Bireysel Kullanıcı',
            description:
                'Ev, araç, elektronik, tesisat ve günlük teknik servis '
                'ihtiyaçlarım için hizmet almak istiyorum.',
            icon: Icons.person_rounded,
            isSelected: _selectedType == AccountType.individual,
            onTap: () => setState(() => _selectedType = AccountType.individual),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          ProfileSelectCard(
            title: 'Kurumsal Kullanıcı',
            description:
                'Fabrika, işletme, endüstriyel bakım veya ticari servis '
                'ihtiyaçlarım için teklif almak istiyorum.',
            icon: Icons.business_rounded,
            isSelected: _selectedType == AccountType.corporate,
            onTap: () => setState(() => _selectedType = AccountType.corporate),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          ProfileSelectCard(
            title: 'Hizmet Veren',
            description:
                'Servio üzerinden talep almak, teklif vermek ve hizmet '
                'sunmak istiyorum.',
            icon: Icons.build_rounded,
            isSelected: _selectedType == AccountType.provider,
            onTap: () => setState(() => _selectedType = AccountType.provider),
          ),
          const SizedBox(height: AppSpacing.lg),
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
          const SizedBox(height: AppSpacing.xl),
          // Continue button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _canContinue ? _onContinue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.surface,
                disabledBackgroundColor: AppColors.surfaceVariant,
                disabledForegroundColor: AppColors.textMuted,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Devam Et',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (_selectedType != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
