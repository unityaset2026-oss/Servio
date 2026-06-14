import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/media_url_resolver.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../../offers/presentation/widgets/offer_status_chip.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../offers/presentation/controllers/offer_action_controller.dart';
import '../../../offers/presentation/widgets/offer_card.dart';
import '../controllers/job_detail_controller.dart';
import '../widgets/job_detail_info_row.dart';
import '../widgets/job_detail_section.dart';
import '../widgets/job_detail_status_chip.dart';
import '../widgets/job_accepted_action_panel.dart';

const _appBarTitleStyle = TextStyle(
  color: AppColors.text,
  fontSize: 18,
  fontWeight: FontWeight.w700,
  height: 1.25,
);

class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.job});

  final Job job;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleCtrl.text = widget.job.title;
    _descriptionCtrl.text = widget.job.description ?? '';
    Future.microtask(() {
      final controller = ref.read(
        jobDetailControllerProvider(widget.job).notifier,
      );
      controller.loadJob();
      controller.loadOffers();
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final controller = ref.read(
      jobDetailControllerProvider(widget.job).notifier,
    );
    await Future.wait([controller.loadJob(), controller.loadOffers()]);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobDetailControllerProvider(widget.job));
    final actionState = ref.watch(offerActionControllerProvider);
    final notifier = ref.read(jobDetailControllerProvider(widget.job).notifier);
    final profileState = ref.watch(profileSetupControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    final job = state.job;
    final categoryName = categoriesAsync.maybeWhen(
      data: (categories) => _categoryName(categories, job.categoryId),
      loading: () => 'Yükleniyor...',
      orElse: () => 'Kategori yüklenemedi',
    );
    final currentUserId = authState.session?.user.id;
    final isOwner = job.customerId == currentUserId;
    final isProvider = profileState.selectedRole == UserRole.provider;

    final canEdit = isOwner && job.status == JobStatus.pending;
    final canDelete = isOwner && job.status == JobStatus.pending;
    final showOffers = isOwner;

    final providerOfferAsync = isProvider
        ? ref.watch(providerOfferForJobProvider(job.id))
        : const AsyncValue<Offer?>.data(null);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Talep Detayı'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: _appBarTitleStyle,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        actions: [
          if (canEdit && !state.isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Düzenle',
              onPressed: () {
                _titleCtrl.text = job.title;
                _descriptionCtrl.text = job.description ?? '';
                notifier.startEdit();
              },
            ),
          if (state.isEditing)
            IconButton(
              icon: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              tooltip: 'Kaydet',
              onPressed: state.isSaving ? null : () => _saveChanges(notifier),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusRow(state, notifier),
                if (job.status == JobStatus.accepted ||
                    job.status == JobStatus.inProgress ||
                    job.status == JobStatus.completed)
                  JobAcceptedActionPanel(
                    job: job,
                    offers: state.offers.data ?? [],
                  ),
                const SizedBox(height: AppSpacing.lg),
                JobDetailSection(
                  icon: Icons.description_outlined,
                  title: 'İş Bilgileri',
                  children: [
                    if (state.isEditing) ...[
                      AuthTextField(
                        label: 'Başlık',
                        controller: _titleCtrl,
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
                        controller: _descriptionCtrl,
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
                      if (job.description != null &&
                          job.description!.isNotEmpty) ...[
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
                ),
                const SizedBox(height: AppSpacing.md),
                if (job.imageUrls.isNotEmpty) ...[
                  JobDetailSection(
                    icon: Icons.photo_library_outlined,
                    title: 'Fotoğraflar',
                    children: [
                      _JobImageGallery(imageUrls: job.imageUrls),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                JobDetailSection(
                  icon: Icons.info_outline_rounded,
                  title: 'Detaylar',
                  children: [
                    JobDetailInfoRow(
                      'Durum',
                      JobDetailStatusChip(status: job.status),
                    ),
                    if (job.isUrgent)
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
                        job.createdAt != null
                            ? DateFormat(
                                'd MMMM yyyy, HH:mm',
                                'tr',
                              ).format(job.createdAt!)
                            : '—',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
                if (job.city != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  JobDetailSection(
                    icon: Icons.location_on_outlined,
                    title: 'Konum',
                    children: [
                      if (job.city != null)
                        JobDetailInfoRow(
                          'Şehir / İlçe',
                          Text(
                            '${job.city}${job.district != null ? ' / ${job.district}' : ''}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      if (job.address != null)
                        JobDetailInfoRow(
                          'Adres',
                          Text(
                            job.address!,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (job.budgetMin != null || job.preferredDate != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  JobDetailSection(
                    icon: Icons.payments_outlined,
                    title: 'Bütçe ve Tarih',
                    children: [
                      JobDetailInfoRow(
                        'Bütçe',
                        Text(
                          _formatBudget(job),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.tertiary,
                          ),
                        ),
                      ),
                      JobDetailInfoRow(
                        'Tercih Edilen Tarih',
                        Text(
                          job.preferredDate != null
                              ? DateFormat(
                                  'd MMMM yyyy, EEEE',
                                  'tr',
                                ).format(job.preferredDate!)
                              : 'Belirtilmedi',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                // Offers section
                if (showOffers) ...[
                  const SizedBox(height: AppSpacing.md),
                  JobDetailSection(
                    icon: Icons.receipt_long_rounded,
                    title: 'Teklifler',
                    children: [
                      if (state.offers.isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (state.offers.data == null ||
                          state.offers.data!.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            'Henüz teklif gelmedi.',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        )
                      else
                        ...state.offers.data!.map((offer) {
                          return OfferCard(
                            offer: offer,
                            activeOfferId: actionState.activeOfferId,
                            isAccepting: actionState.isAccepting,
                            isRejecting: actionState.isRejecting,
                            onAccept: () => _handleAcceptOffer(offer.id),
                            onReject: () => _handleRejectOffer(offer.id),
                          );
                        }),
                    ],
                  ),
                ],
                // Delete button (pending jobs only)
                if (canDelete) ...[
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: state.isDeleting
                          ? null
                          : () => _confirmDelete(notifier),
                      icon: state.isDeleting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                      label: const Text(
                        'Talebi Sil',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          isProvider &&
              (job.status == JobStatus.pending ||
                  job.status == JobStatus.offered)
          ? Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: providerOfferAsync.when(
                  data: (offer) {
                    if (offer != null) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Teklifiniz:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          OfferStatusChip(status: offer.status),
                        ],
                      );
                    }

                    final isApproved =
                        profileState.providerVerificationStatus ==
                        ProviderVerificationStatus.approved;

                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: !isApproved
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.',
                                    ),
                                  ),
                                );
                              }
                            : () => context.push(
                                RoutePaths.offerCreate,
                                extra: job,
                              ),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: const Text(
                          'Teklif Ver',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                  loading: () => const Center(
                    heightFactor: 1,
                    child: CircularProgressIndicator(),
                  ),
                  error: (e, _) => const Text('Teklif durumu yüklenemedi.'),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatusRow(JobDetailState state, JobDetailController notifier) {
    final job = state.job;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: _statusColor(job.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _statusColor(job.status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _statusLabel(job.status),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _statusColor(job.status),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        if (state.isEditing)
          TextButton(
            onPressed: () {
              _titleCtrl.text = job.title;
              _descriptionCtrl.text = job.description ?? '';
              notifier.cancelEdit();
            },
            child: const Text('İptal'),
          ),
      ],
    );
  }

  String _formatBudget(Job job) {
    final min = job.budgetMin;
    final max = job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return 'Belirtilmedi';
  }

  String _categoryName(List<Category> categories, String categoryId) {
    for (final category in categories) {
      if (category.id == categoryId) return category.name;
    }
    return 'Kategori bulunamadı';
  }

  Future<void> _saveChanges(JobDetailController notifier) async {
    final success = await notifier.saveChanges(
      title: _titleCtrl.text,
      description: _descriptionCtrl.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref
                    .read(jobDetailControllerProvider(widget.job))
                    .failure
                    ?.message ??
                'Değişiklikler kaydedilemedi.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDelete(JobDetailController notifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Talebi Sil'),
        content: const Text(
          'Bu talebi kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final success = await notifier.deleteJob();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Talep silindi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref
                      .read(jobDetailControllerProvider(widget.job))
                      .failure
                      ?.message ??
                  'Silme işlemi başarısız oldu.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleAcceptOffer(String offerId) async {
    final success = await ref
        .read(offerActionControllerProvider.notifier)
        .acceptOffer(offerId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teklif kabul edildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _refresh();
    } else if (mounted) {
      final failure = ref.read(offerActionControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? 'Teklif kabul edilemedi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleRejectOffer(String offerId) async {
    final success = await ref
        .read(offerActionControllerProvider.notifier)
        .rejectOffer(offerId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teklif reddedildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _refresh();
    } else if (mounted) {
      final failure = ref.read(offerActionControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? 'Teklif reddedilemedi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _statusColor(JobStatus status) {
    return switch (status) {
      JobStatus.pending => AppColors.warning,
      JobStatus.offered => AppColors.secondary,
      JobStatus.accepted || JobStatus.inProgress => AppColors.primary,
      JobStatus.completed => AppColors.tertiary,
      JobStatus.cancelled => AppColors.error,
    };
  }

  String _statusLabel(JobStatus status) {
    return switch (status) {
      JobStatus.pending => 'Teklif Bekleniyor',
      JobStatus.offered => 'Teklifler Alındı',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam Ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal Edildi',
    };
  }
}

class _JobImageGallery extends StatelessWidget {
  const _JobImageGallery({required this.imageUrls});

  final List<String> imageUrls;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: imageUrls.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final url = MediaUrlResolver.resolve(imageUrls[index]);
          return GestureDetector(
            onTap: () => _showImagePreview(context, url),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: AppColors.surfaceVariant,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.surfaceVariant,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImagePreview(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white,
                          size: 42,
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md,
                  child: IconButton.filled(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Kapat',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
