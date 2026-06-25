import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/provider_verification_status.dart';
import '../controllers/profile_setup_controller.dart';
import '../widgets/profile_setup_shell.dart';

class ProviderApplicationStatusScreen extends ConsumerWidget {
  const ProviderApplicationStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileSetupControllerProvider);
    final status =
        state.providerVerificationStatus ?? ProviderVerificationStatus.pending;
    final viewData = _StatusViewData.fromStatus(status);

    return ProfileSetupShell(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          _StatusIcon(viewData: viewData),
          const SizedBox(height: AppSpacing.xl),
          Text(
            viewData.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _StatusCard(
            viewData: viewData,
            verificationNote: state.verificationNote,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (status == ProviderVerificationStatus.approved)
            _PrimaryActionButton(
              label: 'Hizmet Vermeye Başla',
              onPressed: () => context.go(RoutePaths.providerHome),
            )
          else if (status == ProviderVerificationStatus.needsRevision)
            _PrimaryActionButton(
              label: 'Başvuruyu Güncelle',
              onPressed: () => context.go(RoutePaths.providerProfileSetup),
            )
          else if (status == ProviderVerificationStatus.rejected)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PrimaryActionButton(
                  label: 'Destekle İletişime Geç',
                  onPressed: () => context.go(RoutePaths.home),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () => _refreshStatus(context, ref),
                  child: const Text('Durumu Yenile'),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PrimaryActionButton(
                  label: 'Ana Sayfaya Dön',
                  onPressed: () => context.go(RoutePaths.providerHome),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () => _refreshStatus(context, ref),
                  child: const Text('Durumu Yenile'),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Future<void> _refreshStatus(BuildContext context, WidgetRef ref) async {
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      context.go(RoutePaths.welcome);
      return;
    }

    await ref
        .read(profileSetupControllerProvider.notifier)
        .loadProfileSetupStatus(
          userId: session.user.id,
          role: session.user.role,
        );

    if (!context.mounted) return;

    final state = ref.read(profileSetupControllerProvider);
    if (state.isCompleted) {
      context.go(RoutePaths.providerHome);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Başvuru durumunuz güncel. İnceleme devam ediyor.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.viewData});

  final _StatusViewData viewData;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: viewData.color.withValues(alpha: 0.08),
          ),
        ),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: viewData.color,
            boxShadow: [
              BoxShadow(
                color: viewData.color.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(viewData.icon, color: AppColors.surface, size: 42),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.viewData, required this.verificationNote});

  final _StatusViewData viewData;
  final String? verificationNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(viewData.cardIcon, size: 28, color: viewData.color),
          const SizedBox(height: AppSpacing.md),
          Text(
            viewData.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (verificationNote != null && verificationNote!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: viewData.color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: viewData.color.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: viewData.color,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Admin Notu',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: viewData.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      verificationNote!.trim(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          _StatusBadge(viewData: viewData),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.viewData});

  final _StatusViewData viewData;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: viewData.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(viewData.badgeIcon, size: 18, color: viewData.color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              viewData.badge,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: viewData.color,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}

class _StatusViewData {
  const _StatusViewData({
    required this.title,
    required this.description,
    required this.badge,
    required this.icon,
    required this.cardIcon,
    required this.badgeIcon,
    required this.color,
  });

  final String title;
  final String description;
  final String badge;
  final IconData icon;
  final IconData cardIcon;
  final IconData badgeIcon;
  final Color color;

  factory _StatusViewData.fromStatus(ProviderVerificationStatus status) {
    return switch (status) {
      ProviderVerificationStatus.pending => const _StatusViewData(
        title: 'Başvurunuz İncelemede',
        description:
            'Bilgileriniz ve evraklarınız admin ekibimiz tarafından inceleniyor. Onay tamamlanmadan teklif verme, acil çağrı kabulü ve public profil görünürlüğü kapalı kalır.',
        badge: 'Ortalama değerlendirme süresi: 24-48 saat',
        icon: Icons.schedule_rounded,
        cardIcon: Icons.verified_user_rounded,
        badgeIcon: Icons.schedule_rounded,
        color: AppColors.secondary,
      ),
      ProviderVerificationStatus.approved => const _StatusViewData(
        title: 'Başvurunuz Onaylandı',
        description:
            'Hizmet veren hesabınız aktif. Artık uygun talepleri görebilir, teklif verebilir ve hizmet vermeye başlayabilirsiniz.',
        badge: 'Hesabınız aktif',
        icon: Icons.check_rounded,
        cardIcon: Icons.verified_rounded,
        badgeIcon: Icons.check_circle_rounded,
        color: AppColors.success,
      ),
      ProviderVerificationStatus.needsRevision => const _StatusViewData(
        title: 'Revizyon Gerekli',
        description:
            'Başvurunuzda güncellenmesi gereken bilgiler var. Admin notunu kontrol edip bilgilerinizi düzenleyerek tekrar incelemeye gönderebilirsiniz.',
        badge: 'Güncelleme bekleniyor',
        icon: Icons.edit_note_rounded,
        cardIcon: Icons.info_outline_rounded,
        badgeIcon: Icons.edit_rounded,
        color: AppColors.warning,
      ),
      ProviderVerificationStatus.rejected => const _StatusViewData(
        title: 'Başvuru Reddedildi',
        description:
            'Başvurunuz onaylanmadı. Yeniden başvuru şu anda mümkün değil.\nAşağıdaki admin notunu inceleyip destek ekibimizle iletişime geçin.',
        badge: 'Hizmet veren işlevleri kapalı',
        icon: Icons.close_rounded,
        cardIcon: Icons.report_gmailerrorred_rounded,
        badgeIcon: Icons.block_rounded,
        color: AppColors.error,
      ),
    };
  }
}
