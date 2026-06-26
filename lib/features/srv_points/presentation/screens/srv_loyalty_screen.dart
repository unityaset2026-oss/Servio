import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class SrvLoyaltyScreen extends ConsumerWidget {
  const SrvLoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loyaltyAsync = ref.watch(customerLoyaltyRewardsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sadakat Durumum')),
      body: loyaltyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Sadakat bilgisi yüklenemedi.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => ref.invalidate(customerLoyaltyRewardsProvider),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
        data: (rewards) {
          if (rewards.isEmpty) {
            return const Center(
              child: SrvEmptyState(
                icon: Icons.star_outline_rounded,
                text: 'Henüz bir sadakat kaydınız bulunmuyor.',
              ),
            );
          }

          final now = DateTime.now();
          final activeRewards =
              rewards.where((r) {
                if (r.rewardUsedAt != null) return false;
                if (r.cycleStartedAt != null &&
                    now.difference(r.cycleStartedAt!).inDays > 365) {
                  return false;
                }
                return true;
              }).toList();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(customerLoyaltyRewardsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const SrvInfoNotice(
                  icon: Icons.info_outline_rounded,
                  message:
                      'Aynı hizmet verenden 6 hizmet aldığınızda '
                      'bir sonraki hizmetinizde %10 indirim kazanırsınız.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (activeRewards.isEmpty)
                  const Center(
                    child: SrvEmptyState(
                      icon: Icons.star_outline_rounded,
                      text: 'Aktif sadakat kaydınız bulunmuyor.',
                    ),
                  )
                else
                  ...activeRewards.map(
                    (reward) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.sm,
                      ),
                      child: SrvLoyaltyProgressCard(
                        reward: reward,
                        onTap: () {
                          context.push(
                            RoutePaths.srvLoyaltyDetail.replaceAll(
                              ':providerId',
                              reward.providerId,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
