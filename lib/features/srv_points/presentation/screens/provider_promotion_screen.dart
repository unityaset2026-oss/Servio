import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/provider_promotion.dart';
import '../../domain/provider_promotion_status.dart';
import '../controllers/srv_action_controller.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class ProviderPromotionScreen extends ConsumerStatefulWidget {
  const ProviderPromotionScreen({super.key});

  @override
  ConsumerState<ProviderPromotionScreen> createState() =>
      _ProviderPromotionScreenState();
}

class _ProviderPromotionScreenState
    extends ConsumerState<ProviderPromotionScreen> {
  bool _showSuccess = false;
  ProviderPromotion? _createdPromotion;

  Future<void> _purchasePromotion() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _SrvSpendConfirmationDialog(
        points: 20,
        days: 1,
        title: 'Profil Öne Çıkarma',
      ),
    );

    if (confirmed != true) return;

    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .purchasePromotion(promotionType: 'profile_boost', days: 1);

    if (!mounted) return;

    if (result != null) {
      ref.invalidate(providerWalletProvider);
      ref.invalidate(activePromotionProvider);
      final activeNow = await ref.read(activePromotionProvider.future);
      setState(() {
        _showSuccess = true;
        _createdPromotion = activeNow;
      });
    } else {
      final error = ref.read(srvPointsActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletAsync = ref.watch(providerWalletProvider);
    final activePromotionAsync = ref.watch(activePromotionProvider);
    final actionState = ref.watch(srvPointsActionControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Öne Çıkma'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: SafeArea(
        child: _showSuccess
            ? _buildSuccessView(activePromotionAsync)
            : activePromotionAsync.when(
                data: (activePromo) => _buildContent(
                  context,
                  walletAsync,
                  activePromotionAsync,
                  actionState.isSubmitting,
                ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      'Bir hata oluştu: $err',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AsyncValue walletAsync,
    AsyncValue<ProviderPromotion?> activePromoAsync,
    bool isSubmitting,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          walletAsync.when(
            data: (wallet) => _BalanceCard(
              balance: wallet?.availablePoints ?? 0,
            ),
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (err, _) => Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text('Bakiye yüklenemedi: $err',
                  style: const TextStyle(color: AppColors.error)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          activePromoAsync.maybeWhen(
            data: (active) {
              if (active != null &&
                  active.status == ProviderPromotionStatus.active) {
                return _ActivePromotionStatusCard(promotion: active);
              }
              return const SizedBox.shrink();
            },
            orElse: () => const SizedBox.shrink(),
          ),
          if (activePromoAsync.valueOrNull == null ||
              activePromoAsync.valueOrNull?.status !=
                  ProviderPromotionStatus.active) ...[
            const _PackageCard(),
            const SizedBox(height: AppSpacing.lg),
            const _BenefitsList(),
            const SizedBox(height: AppSpacing.md),
            const SrvNonCashDisclosure(),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed:
                    isSubmitting ? null : _purchasePromotion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.surface,
                  disabledBackgroundColor: AppColors.surfaceVariant,
                  disabledForegroundColor: AppColors.textMuted,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : const Text(
                        'Öne Çıkmayı Başlat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuccessView(
      AsyncValue<ProviderPromotion?> activePromoAsync) {
    final promo = _createdPromotion;
    final remaining = promo != null
        ? promo.endTime.difference(DateTime.now())
        : Duration.zero;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  size: 44, color: AppColors.success),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Öne Çıkarma Başlatıldı!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Profiliniz şu anda öne çıkarılmış durumda.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.7)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined,
                      size: 20, color: AppColors.secondary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${remaining.inDays} gün ${remaining.inHours % 24} saat ${remaining.inMinutes % 60} dk kaldı',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: const Text(
                  'Tamam',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.wallet_outlined,
                color: AppColors.warning, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SRV Bakiyeniz',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '$balance SRV',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: const Text(
              'Mevcut',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border:
            Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.trending_up_rounded,
                    color: AppColors.secondary, size: 18),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  '20 SRV = 1 günlük profil öne çıkarma',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Text(
              '20 SRV',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitsList extends StatelessWidget {
  const _BenefitsList();

  @override
  Widget build(BuildContext context) {
    const benefits = [
      'Kategori sayfasında üst sıralarda görünün',
      'Şehir bazlı listede öne çıkın',
      'Profilinizde öne çıkan rozeti görünsün',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Avantajlar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...benefits.map(
          (benefit) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppRadius.xs),
                  ),
                  child: const Icon(Icons.check_rounded,
                      size: 16, color: AppColors.success),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    benefit,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivePromotionStatusCard extends StatelessWidget {
  const _ActivePromotionStatusCard({required this.promotion});

  final ProviderPromotion promotion;

  @override
  Widget build(BuildContext context) {
    final remaining = promotion.endTime.difference(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius:
                      BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    size: 16, color: AppColors.success),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Aktif Öne Çıkarma',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.timer_outlined,
                  size: 18, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                '${remaining.inDays} gün ${remaining.inHours % 24} saat kaldı',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SrvSpendConfirmationDialog extends StatelessWidget {
  const _SrvSpendConfirmationDialog({
    required this.points,
    required this.days,
    required this.title,
  });

  final int points;
  final int days;
  final String title;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Text(
        '$title satın al',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Paket',
                  style: TextStyle(color: AppColors.textSecondary)),
              Text('$days gün',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.text)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tutar',
                  style: TextStyle(color: AppColors.textSecondary)),
              Text('$points SRV',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Bu işlem geri alınamaz.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Vazgeç',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          child: const Text('Onayla'),
        ),
      ],
    );
  }
}
