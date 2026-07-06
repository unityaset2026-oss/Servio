import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/campaign.dart';
import '../../domain/campaign_status.dart';
import '../controllers/srv_action_controller.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class ProviderCampaignsScreen extends ConsumerStatefulWidget {
  const ProviderCampaignsScreen({super.key});

  @override
  ConsumerState<ProviderCampaignsScreen> createState() =>
      _ProviderCampaignsScreenState();
}

class _ProviderCampaignsScreenState
    extends ConsumerState<ProviderCampaignsScreen> {
  void _refresh() {
    ref.invalidate(providerCampaignsProvider);
  }

  Future<void> _pauseCampaign(Campaign campaign) async {
    final l10n = context.l10n;
    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .pauseCampaign(campaign.id);

    if (!mounted) return;

    if (result != null) {
      ref.invalidate(providerCampaignsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.campaignPaused),
          behavior: SnackBarBehavior.floating,
        ),
      );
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

  void _showBoostSheet(Campaign campaign) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _CampaignBoostActionSheet(
        campaignTitle: campaign.title,
        pointsPerDay: 20,
        onBoost: (days) => _boostCampaign(campaign.id, days),
      ),
    );
  }

  Future<void> _boostCampaign(String campaignId, int days) async {
    final l10n = context.l10n;
    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .boostCampaign(campaignId: campaignId, days: days);

    if (!mounted) return;

    if (result != null) {
      ref.invalidate(providerCampaignsProvider);
      ref.invalidate(providerWalletProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.campaignBoosted),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final campaignsAsync = ref.watch(providerCampaignsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.myCampaigns),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push(RoutePaths.providerCampaignCreate);
        },
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: campaignsAsync.when(
          data: (campaigns) {
            if (campaigns.isEmpty) return _buildEmpty();
            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xxl + 72,
                ),
                itemCount: campaigns.length,
                itemBuilder: (context, index) {
                  final campaign = campaigns[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _CampaignListItem(
                      campaign: campaign,
                      onPause: () => _pauseCampaign(campaign),
                      onBoost: () => _showBoostSheet(campaign),
                      onEdit: () {
                        context.push(
                          RoutePaths.providerCampaignEdit.replaceAll(
                            ':campaignId',
                            campaign.id,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    final l10n = context.l10n;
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
                color: AppColors.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.campaign_outlined,
                size: 40,
                color: AppColors.secondary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.noCampaignsYet,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.noCampaignsDesc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  context.push(RoutePaths.providerCampaignCreate);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: Text(
                  l10n.createCampaign,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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

class _CampaignListItem extends StatelessWidget {
  const _CampaignListItem({
    required this.campaign,
    required this.onPause,
    required this.onBoost,
    required this.onEdit,
  });

  final Campaign campaign;
  final VoidCallback onPause;
  final VoidCallback onBoost;
  final VoidCallback onEdit;

  Color get _statusColor {
    return switch (campaign.status) {
      CampaignStatus.active => AppColors.success,
      CampaignStatus.draft => AppColors.textMuted,
      CampaignStatus.pendingReview => AppColors.warning,
      CampaignStatus.paused => AppColors.textMuted,
      CampaignStatus.rejected => AppColors.error,
      CampaignStatus.expired => AppColors.textMuted,
      CampaignStatus.removed => AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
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
              Expanded(
                child: Text(
                  campaign.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              if (campaign.isBoosted) ...[
                const SizedBox(width: AppSpacing.xxs),
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 14,
                  color: AppColors.secondary,
                ),
              ],
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  campaign.status.label(context.l10n),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  l10n.discountPercent(
                    campaign.discountRate.toStringAsFixed(0),
                  ),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                DateFormat('d MMM', 'tr').format(campaign.startDate),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
              const Text(
                ' - ',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              Text(
                DateFormat('d MMM yyyy', 'tr').format(campaign.endDate),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _ActionChip(
                icon: Icons.edit_outlined,
                label: l10n.editCampaign,
                onTap: onEdit,
              ),
              const SizedBox(width: AppSpacing.xs),
              if (campaign.status == CampaignStatus.active)
                _ActionChip(
                  icon: Icons.pause_circle_outline,
                  label: l10n.pauseCampaign,
                  onTap: onPause,
                ),
              const SizedBox(width: AppSpacing.xs),
              if (campaign.status == CampaignStatus.active)
                _ActionChip(
                  icon: Icons.auto_awesome_outlined,
                  label: l10n.boostCampaign,
                  onTap: onBoost,
                  color: AppColors.secondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: effectiveColor),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: effectiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampaignBoostActionSheet extends ConsumerStatefulWidget {
  const _CampaignBoostActionSheet({
    required this.campaignTitle,
    required this.pointsPerDay,
    required this.onBoost,
  });

  final String campaignTitle;
  final int pointsPerDay;
  final void Function(int days) onBoost;

  @override
  ConsumerState<_CampaignBoostActionSheet> createState() =>
      _CampaignBoostActionSheetState();
}

class _CampaignBoostActionSheetState
    extends ConsumerState<_CampaignBoostActionSheet> {
  int _selectedDays = 1;

  static const _options = [1, 3, 7];

  Future<void> _confirm() async {
    widget.onBoost(_selectedDays);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLoading = ref.watch(srvPointsActionControllerProvider).isSubmitting;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.secondary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    widget.campaignTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.boostDaysQuestion,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: _options.map((days) {
                final selected = _selectedDays == days;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: days != _options.last ? AppSpacing.xs : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDays = days),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.secondary.withValues(alpha: 0.1)
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: selected
                                ? AppColors.secondary
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$days',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: selected
                                    ? AppColors.secondary
                                    : AppColors.text,
                              ),
                            ),
                            Text(
                              l10n.dayUnitLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.monetization_on_outlined,
                    size: 18,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.pointCost(_selectedDays * widget.pointsPerDay),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const SrvNonCashDisclosure(),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: Text(
                  l10n.boostCampaign,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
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
