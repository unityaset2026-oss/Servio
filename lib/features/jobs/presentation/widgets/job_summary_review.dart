import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import '../../domain/job_draft.dart';
import '../../domain/job_step.dart';
import '../controllers/job_create_controller.dart';

class JobSummaryReview extends ConsumerWidget {
  const JobSummaryReview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(jobCreateControllerProvider);
    final draft = state.draft;
    final isConfirmed = state.isSummaryConfirmed;
    final dateFormat = DateFormat('d MMMM yyyy', 'tr');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.categoryLabel,
          value: draft?.categoryName ?? l10n.notSelected,
          onEdit: () => _goToStep(ref, JobStep.category),
        ),
        // Title
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.titleField,
          value: draft?.title ?? l10n.notSpecified,
          onEdit: () => _goToStep(ref, JobStep.details),
        ),
        // Description
        if (draft?.description != null)
          _buildSummaryItem(
            ref: ref,
            l10n: l10n,
            title: l10n.descriptionField,
            value: draft!.description!,
            maxLines: 3,
            onEdit: () => _goToStep(ref, JobStep.details),
          ),
        // Urgent
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.emergencyStatusLabel,
          value: (draft?.isUrgent ?? false) ? l10n.urgentBadge : l10n.normalLabel,
          onEdit: () => _goToStep(ref, JobStep.details),
          valueWidget: (draft?.isUrgent ?? false)
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    l10n.urgentBadge,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                )
              : null,
        ),
        // Location
        if (draft != null &&
            draft.latitude != null &&
            draft.longitude != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: StaticMapPreview(
                latitude: draft.latitude!,
                longitude: draft.longitude!,
                height: 140,
                city: draft.city,
                district: draft.district,
                address: draft.address,
              ),
            ),
          ),
        ],
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.locationSection,
          value: _formatLocation(draft, l10n),
          onEdit: () => _goToStep(ref, JobStep.location),
        ),
        // Media
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.photosSection,
          value: (draft?.imagePaths.isNotEmpty ?? false)
              ? l10n.photosSelectedCount(draft!.imagePaths.length)
              : l10n.notSpecified,
          onEdit: () => _goToStep(ref, JobStep.media),
        ),
        // Budget
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.budgetLabel,
          value: _formatBudget(draft, l10n),
          onEdit: () => _goToStep(ref, JobStep.budgetDate),
        ),
        // Date
        _buildSummaryItem(
          ref: ref,
          l10n: l10n,
          title: l10n.preferredDateLabel,
          value: draft?.preferredDate != null
              ? dateFormat.format(draft!.preferredDate!)
              : l10n.notSpecified,
          onEdit: () => _goToStep(ref, JobStep.budgetDate),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  ref.read(jobCreateControllerProvider.notifier).setSummaryConfirmed(!isConfirmed);
                },
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isConfirmed
                        ? AppColors.secondary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: isConfirmed
                          ? AppColors.secondary
                          : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: isConfirmed
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.summaryConfirmed,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatLocation(JobDraft? draft, dynamic l10n) {
    final parts = <String>[];
    if (draft?.city != null) parts.add(draft!.city!);
    if (draft?.district != null) parts.add(draft!.district!);
    if (parts.isEmpty) return l10n.notSpecified;
    if (draft?.address != null) {
      return '${parts.join(' / ')}, ${draft!.address}';
    }
    return parts.join(' / ');
  }

  String _formatBudget(JobDraft? draft, dynamic l10n) {
    final min = draft?.budgetMin;
    final max = draft?.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return l10n.notSpecified;
  }

  Widget _buildSummaryItem({
    required WidgetRef ref,
    required dynamic l10n,
    required String title,
    required String value,
    required VoidCallback onEdit,
    Widget? valueWidget,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  if (valueWidget != null)
                    valueWidget
                  else
                    Text(
                      value,
                      maxLines: maxLines,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxs),
                child: Text(
                  l10n.editAction,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToStep(WidgetRef ref, JobStep step) {
    ref.read(jobCreateControllerProvider.notifier).goToStep(step);
  }
}
