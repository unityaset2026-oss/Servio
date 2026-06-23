import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
        _buildInfoSection(),
        const SizedBox(height: AppSpacing.md),
        if (job.imageUrls.isNotEmpty || state.isEditing) ...[
          _buildPhotoSection(),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildDetailsSection(),
        if (job.city != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildLocationSection(),
        ],
        if (job.budgetMin != null || job.preferredDate != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildBudgetSection(),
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

  Widget _buildInfoSection() {
    final job = state.job;
    return JobDetailSection(
      icon: Icons.description_outlined,
      title: 'İş Bilgileri',
      children: [
        if (state.isEditing) ...[
          AuthTextField(
            label: 'Başlık',
            controller: titleCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            validator: Validators.compose([
              Validators.required,
              Validators.minLength(5, 'Başlık'),
            ]),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Açıklama',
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

  Widget _buildPhotoSection() {
    return JobDetailSection(
      icon: Icons.photo_library_outlined,
      title: 'Fotoğraflar',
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

  Widget _buildDetailsSection() {
    return JobDetailSection(
      icon: Icons.info_outline_rounded,
      title: 'Detaylar',
      children: [
        JobDetailInfoRow(
          'Durum',
          JobDetailStatusChip(status: state.job.status),
        ),
        if (state.job.isUrgent)
          JobDetailInfoRow(
            'Acil Durum',
            Container(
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
            ),
          ),
        JobDetailInfoRow(
          'Kategori',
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
          'Oluşturulma Tarihi',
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

  Widget _buildLocationSection() {
    final job = state.job;
    final hasCoords = job.latitude != null && job.longitude != null;
    return JobDetailSection(
      icon: Icons.location_on_outlined,
      title: 'Konum',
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
            'Şehir / İlçe',
            Text(
              '${job.city}${job.district != null ? ' / ${job.district}' : ''}',
              style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.text,
              ),
            ),
          ),
        if (job.address != null)
          JobDetailInfoRow(
            'Adres',
            Text(job.address!, style: const TextStyle(fontSize: 15, color: AppColors.text)),
          ),
      ],
    );
  }

  Widget _buildBudgetSection() {
    final job = state.job;
    return JobDetailSection(
      icon: Icons.payments_outlined,
      title: 'Bütçe ve Tarih',
      children: [
        JobDetailInfoRow(
          'Bütçe',
          Text(
            _formatBudget(job),
            style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.tertiary,
            ),
          ),
        ),
        JobDetailInfoRow(
          'Tercih Edilen Tarih',
          Text(
            job.preferredDate != null
                ? DateFormat('d MMMM yyyy, EEEE', 'tr').format(job.preferredDate!)
                : 'Belirtilmedi',
            style: const TextStyle(fontSize: 15, color: AppColors.text),
          ),
        ),
      ],
    );
  }

  static String _formatBudget(Job job) {
    final min = job.budgetMin;
    final max = job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return 'Belirtilmedi';
  }
}

/// Helper to resolve category name from id.
String categoryNameFromId(List<Category> categories, String categoryId) {
  for (final category in categories) {
    if (category.id == categoryId) return category.name;
  }
  return 'Kategori bulunamadı';
}
