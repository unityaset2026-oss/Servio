import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../catalog/domain/category.dart';
import '../../domain/editable_job_image.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';
import '../controllers/job_detail_controller.dart';
import 'editable_job_media_grid.dart';
import 'job_accepted_action_panel.dart';
import 'job_detail_info_row.dart';
import 'job_detail_offers_section.dart';
import 'job_detail_section.dart';
import 'job_detail_status_chip.dart';
import 'job_detail_status_header.dart';
import 'job_image_gallery.dart';

class JobDetailBody extends StatelessWidget {
  const JobDetailBody({
    super.key,
    required this.state,
    required this.categoryName,
    required this.isOwner,
    required this.canEdit,
    required this.showOffers,
    required this.actionState,
    required this.notifier,
    required this.titleCtrl,
    required this.descriptionCtrl,
    required this.onAccept,
    required this.onReject,
  });

  final JobDetailState state;
  final String categoryName;
  final bool isOwner;
  final bool canEdit;
  final bool showOffers;
  final dynamic actionState;
  final JobDetailController notifier;
  final TextEditingController titleCtrl;
  final TextEditingController descriptionCtrl;
  final void Function(String) onAccept;
  final void Function(String) onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final job = state.job;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JobDetailStatusHeader(
          status: job.status,
          showCancel: state.isEditing,
          onCancel: () {
            titleCtrl.text = job.title;
            descriptionCtrl.text = job.description ?? '';
            notifier.cancelEdit();
          },
        ),
        if (job.status == JobStatus.accepted ||
            job.status == JobStatus.inProgress ||
            job.status == JobStatus.completed)
          JobAcceptedActionPanel(
            job: job,
            offers: state.offers.data ?? [],
          ),
        const SizedBox(height: AppSpacing.lg),
        _buildInfoSection(l10n),
        const SizedBox(height: AppSpacing.md),
        if (job.imageUrls.isNotEmpty || state.isEditing) ...[
          _buildPhotoSection(l10n),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildDetailsSection(l10n),
        if (job.city != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildLocationSection(l10n),
        ],
        if (job.budgetMin != null || job.preferredDate != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildBudgetSection(l10n),
        ],
        // Offers section
        if (showOffers) ...[
          const SizedBox(height: AppSpacing.md),
          JobDetailOffersSection(
            isLoading: state.offers.isLoading,
            offers: state.offers.data,
            actionState: actionState,
            onAccept: onAccept,
            onReject: onReject,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoSection(dynamic l10n) {
    final job = state.job;
    return JobDetailSection(
      icon: Icons.description_outlined,
      title: l10n.jobInfoSection,
      children: [
        if (state.isEditing) ...[
          AuthTextField(
            label: l10n.titleField,
            controller: titleCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            validator: Validators.compose([
              Validators.required,
              Validators.minLength(5, l10n.titleField),
            ]),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: l10n.descriptionField,
            controller: descriptionCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 5,
          ),
        ] else ...[
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          if (job.description != null && job.description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              job.description!,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildPhotoSection(dynamic l10n) {
    return JobDetailSection(
      icon: Icons.photo_library_outlined,
      title: l10n.photosSection,
      children: [
        if (state.isEditing)
          state.isMediaLoading
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                )
              : EditableJobMediaGrid(
                  images: state.images,
                  onAddImages: notifier.addLocalImages,
                  onRemoveImage: (id) {
                    final image = state.images.firstWhere((img) => img.id == id);
                    if (image.sourceType == EditableJobImageSource.local) {
                      notifier.removeImage(id);
                    } else {
                      notifier.markImageForRemoval(id);
                    }
                  },
                )
        else
          JobImageGallery(imageUrls: state.job.imageUrls),
      ],
    );
  }

  Widget _buildDetailsSection(dynamic l10n) {
    return JobDetailSection(
      icon: Icons.info_outline_rounded,
      title: l10n.detailsSection,
      children: [
        JobDetailInfoRow(
          l10n.statusLabel,
          JobDetailStatusChip(status: state.job.status),
        ),
        if (state.job.isUrgent)
          JobDetailInfoRow(
            l10n.emergencyStatusLabel,
            Container(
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
            ),
          ),
        JobDetailInfoRow(
          l10n.categoryLabel,
          Text(
            categoryName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
          ),
        ),
        JobDetailInfoRow(
          l10n.createdDateLabel,
          Text(
            state.job.createdAt != null
                ? DateFormat('d MMMM yyyy, HH:mm', 'tr').format(state.job.createdAt!)
                : '—',
            style: const TextStyle(fontSize: 15, color: AppColors.text),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection(dynamic l10n) {
    final job = state.job;
    final hasCoords = job.latitude != null && job.longitude != null;
    return JobDetailSection(
      icon: Icons.location_on_outlined,
      title: l10n.locationSection,
      children: [
        if (hasCoords) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: StaticMapPreview(
              latitude: job.latitude!,
              longitude: job.longitude!,
              height: 140,
              city: job.city,
              district: job.district,
              address: job.address,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (job.city != null)
          JobDetailInfoRow(
            l10n.cityDistrictLabel,
            Text(
              '${job.city}${job.district != null ? ' / ${job.district}' : ''}',
              style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.text,
              ),
            ),
          ),
        if (job.address != null)
          JobDetailInfoRow(
            l10n.addressLabel,
            Text(job.address!, style: const TextStyle(fontSize: 15, color: AppColors.text)),
          ),
      ],
    );
  }

  Widget _buildBudgetSection(dynamic l10n) {
    final job = state.job;
    return JobDetailSection(
      icon: Icons.payments_outlined,
      title: l10n.budgetDateSection,
      children: [
        JobDetailInfoRow(
          l10n.budgetLabel,
          Text(
            _formatBudget(job, l10n),
            style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.tertiary,
            ),
          ),
        ),
        JobDetailInfoRow(
          l10n.preferredDateLabel,
          Text(
            job.preferredDate != null
                ? DateFormat('d MMMM yyyy, EEEE', 'tr').format(job.preferredDate!)
                : l10n.notSpecified,
            style: const TextStyle(fontSize: 15, color: AppColors.text),
          ),
        ),
      ],
    );
  }

  static String _formatBudget(Job job, dynamic l10n) {
    final min = job.budgetMin;
    final max = job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return l10n.notSpecified;
  }
}

/// Helper to resolve category name from id.
String categoryNameFromId(List<Category> categories, String categoryId) {
  for (final category in categories) {
    if (category.id == categoryId) return category.name;
  }
  return 'Category not found'; // l10n key: categoryNotFoundLabel, but this static helper has no context
}
