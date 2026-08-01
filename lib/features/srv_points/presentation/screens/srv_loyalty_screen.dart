import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class SrvLoyaltyScreen extends ConsumerWidget {
  const SrvLoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loyaltyAsync = ref.watch(customerLoyaltyRewardsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myLoyaltyStatus)),
      body: loyaltyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.loyaltyLoadFailed,
                style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => ref.invalidate(customerLoyaltyRewardsProvider),
                child: Text(l10n.tryAgainLabel),
              ),
            ],
          ),
        ),
        data: (rewards) {
          if (rewards.isEmpty) {
            return Center(
              child: SrvEmptyState(
                icon: Icons.star_outline_rounded,
                text: l10n.noLoyaltyYet,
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
                SrvInfoNotice(
                  icon: Icons.info_outline_rounded,
                  message: l10n.loyaltyDescription,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (activeRewards.isEmpty)
                  Center(
                    child: SrvEmptyState(
                      icon: Icons.star_outline_rounded,
                      text: l10n.noActiveLoyalty,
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
