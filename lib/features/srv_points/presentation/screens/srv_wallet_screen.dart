import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class SrvWalletScreen extends ConsumerWidget {
  const SrvWalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole.name == 'provider';

    final walletAsync = ref.watch(customerWalletProvider);

    final primaryLabel = isProvider ? 'Harcanan SRV' : null;

    return Scaffold(
      appBar: AppBar(title: const Text('SRV Cüzdanım')),
      body: walletAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Cüzdan bilgisi yüklenemedi.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => ref.invalidate(customerWalletProvider),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
        data: (wallet) {
          if (wallet == null) {
            return const Center(
              child: SrvEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                text: 'Henüz bir SRV cüzdanınız bulunmuyor.',
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SrvBalanceCard(
                  balance: wallet.availablePoints,
                  label: 'Kullanılabilir SRV Puan',
                ),
                const SizedBox(height: AppSpacing.lg),
                SrvWalletSummaryGrid(
                  totalPoints: wallet.totalPoints,
                  availablePoints: wallet.availablePoints,
                  pendingPoints: wallet.pendingPoints,
                  spentPoints: wallet.spentPoints,
                  spentLabel: primaryLabel,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(RoutePaths.srvTransactions),
                    icon: const Icon(Icons.receipt_long_outlined, size: 20),
                    label: const Text('Puan Geçmişi'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.text,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(RoutePaths.srvLoyalty),
                    icon: const Icon(Icons.star_outline_rounded, size: 20),
                    label: const Text('Sadakat Durumum'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.text,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SrvDisclosureBanner(),
              ],
            ),
          );
        },
      ),
    );
  }
}
