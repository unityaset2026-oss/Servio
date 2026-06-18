import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../offers/presentation/controllers/offer_action_controller.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';
import '../controllers/job_detail_controller.dart';
import '../widgets/job_delete_button.dart';
import '../widgets/job_detail_body.dart';
import '../widgets/job_detail_provider_bar.dart';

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
      final controller =
          ref.read(jobDetailControllerProvider(widget.job).notifier);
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
    final controller =
        ref.read(jobDetailControllerProvider(widget.job).notifier);
    await Future.wait([controller.loadJob(), controller.loadOffers()]);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobDetailControllerProvider(widget.job));
    final actionState = ref.watch(offerActionControllerProvider);
    final notifier =
        ref.read(jobDetailControllerProvider(widget.job).notifier);
    final profileState = ref.watch(profileSetupControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    final job = state.job;
    final categoryName = categoriesAsync.maybeWhen(
      data: (categories) =>
          categoryNameFromId(categories, job.categoryId),
      loading: () => 'Yükleniyor...',
      orElse: () => 'Kategori yüklenemedi',
    );
    final currentUserId = authState.session?.user.id;
    final isOwner = job.customerId == currentUserId;
    final isProvider = profileState.selectedRole == UserRole.provider;

    final canEdit = isOwner && job.status == JobStatus.pending;
    final canDelete = isOwner && job.status == JobStatus.pending;
    final showOffers = isOwner;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Talep Detayı'),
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
              children: [
                JobDetailBody(
                  state: state,
                  categoryName: categoryName,
                  isOwner: isOwner,
                  canEdit: canEdit,
                  showOffers: showOffers,
                  actionState: actionState,
                  notifier: notifier,
                  titleCtrl: _titleCtrl,
                  descriptionCtrl: _descriptionCtrl,
                  onAccept: _handleAcceptOffer,
                  onReject: _handleRejectOffer,
                ),
                if (canDelete) ...[
                  const SizedBox(height: AppSpacing.xl),
                  JobDeleteButton(
                    isDeleting: state.isDeleting,
                    onDelete: () => _deleteJob(notifier),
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
          ? JobDetailProviderBar(job: job)
          : null,
    );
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

  Future<bool> _deleteJob(JobDetailController notifier) async {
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
    return success;
  }

  Future<void> _handleAcceptOffer(String offerId) async {
    final success =
        await ref.read(offerActionControllerProvider.notifier).acceptOffer(offerId);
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
    final success =
        await ref.read(offerActionControllerProvider.notifier).rejectOffer(offerId);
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
}
