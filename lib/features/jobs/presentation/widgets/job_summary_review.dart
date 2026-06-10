import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/job_draft.dart';
import '../../domain/job_step.dart';
import '../controllers/job_create_controller.dart';

class JobSummaryReview extends ConsumerStatefulWidget {
  const JobSummaryReview({super.key});

  @override
  ConsumerState<JobSummaryReview> createState() => _JobSummaryReviewState();
}

class _JobSummaryReviewState extends ConsumerState<JobSummaryReview> {
  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobCreateControllerProvider);
    final draft = state.draft;
    final dateFormat = DateFormat('d MMMM yyyy', 'tr');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category
        _buildSummaryItem(
          title: 'Kategori',
          value: draft?.categoryName ?? 'Seçilmedi',
          onEdit: () => _goToStep(JobStep.category),
        ),
        // Title
        _buildSummaryItem(
          title: 'Başlık',
          value: draft?.title ?? 'Belirtilmedi',
          onEdit: () => _goToStep(JobStep.details),
        ),
        // Description
        if (draft?.description != null)
          _buildSummaryItem(
            title: 'Açıklama',
            value: draft!.description!,
            maxLines: 3,
            onEdit: () => _goToStep(JobStep.details),
          ),
        // Urgent
        _buildSummaryItem(
          title: 'Acil Durum',
          value: (draft?.isUrgent ?? false) ? 'Acil' : 'Normal',
          onEdit: () => _goToStep(JobStep.details),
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
                  child: const Text(
                    'Acil',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                )
              : null,
        ),
        // Location
        _buildSummaryItem(
          title: 'Konum',
          value: _formatLocation(draft),
          onEdit: () => _goToStep(JobStep.location),
        ),
        // Media
        _buildSummaryItem(
          title: 'Fotoğraflar',
          value: (draft?.imagePaths.isNotEmpty ?? false)
              ? '${draft!.imagePaths.length} fotoğraf'
              : 'Eklenmedi',
          onEdit: () => _goToStep(JobStep.media),
        ),
        // Budget
        _buildSummaryItem(
          title: 'Bütçe',
          value: _formatBudget(draft),
          onEdit: () => _goToStep(JobStep.budgetDate),
        ),
        // Date
        _buildSummaryItem(
          title: 'Tercih Edilen Tarih',
          value: draft?.preferredDate != null
              ? dateFormat.format(draft!.preferredDate!)
              : 'Belirtilmedi',
          onEdit: () => _goToStep(JobStep.budgetDate),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Confirmation checkbox
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _isConfirmed = !_isConfirmed),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _isConfirmed
                        ? AppColors.secondary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: _isConfirmed
                          ? AppColors.secondary
                          : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: _isConfirmed
                      ? const Icon(
                          Icons.check,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Bilgilerin doğruluğunu onaylıyorum.',
                  style: TextStyle(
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

  String _formatLocation(JobDraft? draft) {
    final parts = <String>[];
    if (draft?.city != null) parts.add(draft!.city!);
    if (draft?.district != null) parts.add(draft!.district!);
    if (parts.isEmpty) return 'Belirtilmedi';
    if (draft?.address != null)
      return '${parts.join(' / ')}, ${draft!.address}';
    return parts.join(' / ');
  }

  String _formatBudget(JobDraft? draft) {
    final min = draft?.budgetMin;
    final max = draft?.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return 'Belirtilmedi';
  }

  Widget _buildSummaryItem({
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
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.4),
          ),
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
                  'Düzenle',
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

  void _goToStep(JobStep step) {
    ref.read(jobCreateControllerProvider.notifier).goToStep(step);
  }
}
