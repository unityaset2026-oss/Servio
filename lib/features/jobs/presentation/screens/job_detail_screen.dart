import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extensions.dart';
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
import '../controllers/job_providers.dart';
import '../widgets/job_delete_button.dart';
import '../widgets/job_detail_body.dart';
import '../widgets/job_detail_provider_bar.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, this.job, this.jobId})
    : assert(job != null || jobId != null);

  final Job? job;
  final String? jobId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  Job? _resolvedJob;
  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();
    _resolvedJob = widget.job;
    if (_resolvedJob != null) {
      _titleCtrl.text = _resolvedJob!.title;
      _descriptionCtrl.text = _resolvedJob!.description ?? '';
      _controllersInitialized = true;
      Future.microtask(() => _initControllers());
    }
  }

  void _initControllers() {
    if (_resolvedJob == null) return;
    final controller =
        ref.read(jobDetailControllerProvider(_resolvedJob!).notifier);
    controller.loadJob();
    controller.loadOffers();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_resolvedJob == null) return;
    final controller =
        ref.read(jobDetailControllerProvider(_resolvedJob!).notifier);
    await Future.wait([controller.loadJob(), controller.loadOffers()]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_resolvedJob == null && widget.jobId != null) {
      final jobAsync = ref.watch(jobByIdProvider(widget.jobId!));
      return jobAsync.when(
        data: (job) {
          if (job == null) {
            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: Text(l10n.requestDetailTitle),
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.text,
              ),
              body: Center(child: Text(l10n.requestNotFoundShort)),
            );
          }
          _resolvedJob = job;
          if (!_controllersInitialized) {
            _controllersInitialized = true;
            if (_titleCtrl.text.isEmpty) {
              _titleCtrl.text = job.title;
              _descriptionCtrl.text = job.description ?? '';
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initControllers();
            });
          }
          return _buildContent(context, job);
        },
        loading: () => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.requestDetailTitle),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.requestDetailTitle),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
          ),
          body: Center(child: Text(context.l10n.errorWithMessage(e.toString()))),
        ),
      );
    }

    if (_resolvedJob == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.requestDetailTitle),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
        ),
        body: Center(child: Text(l10n.requestNotFoundShort)),
      );
    }

    return _buildContent(context, _resolvedJob!);
  }

  Widget _buildContent(BuildContext context, Job job) {
    final l10n = context.l10n;
    final state = ref.watch(jobDetailControllerProvider(job));
    final actionState = ref.watch(offerActionControllerProvider);
    final notifier = ref.read(jobDetailControllerProvider(job).notifier);
    final profileState = ref.watch(profileSetupControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    final categoryName = categoriesAsync.maybeWhen(
      data: (categories) => categoryNameFromId(categories, job.categoryId),
      orElse: () => l10n.categoriesLoadFailedShort,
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
        title: Text(l10n.requestDetailTitle),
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
              tooltip: l10n.editAction,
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
              tooltip: l10n.editAction,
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
    if (_resolvedJob == null) return;
    final l10n = context.l10n;
    final success = await notifier.saveChanges(
      title: _titleCtrl.text,
      description: _descriptionCtrl.text,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref
                    .read(jobDetailControllerProvider(_resolvedJob!))
                    .failure
                    ?.message ??
                l10n.changesNotSaved,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<bool> _deleteJob(JobDetailController notifier) async {
    final l10n = context.l10n;
    final success = await notifier.deleteJob();
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.requestDeleted),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref
                    .read(
                      jobDetailControllerProvider(_resolvedJob!),
                    )
                    .failure
                    ?.message ??
                l10n.deleteFailed,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return success;
  }

  Future<void> _handleAcceptOffer(String offerId) async {
    final l10n = context.l10n;
    final success =
        await ref.read(offerActionControllerProvider.notifier).acceptOffer(offerId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.offerAcceptedMsg),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _refresh();
    } else if (mounted) {
      final failure = ref.read(offerActionControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? l10n.offerAcceptFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleRejectOffer(String offerId) async {
    final l10n = context.l10n;
    final success =
        await ref.read(offerActionControllerProvider.notifier).rejectOffer(offerId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.offerRejectedMsg),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _refresh();
    } else if (mounted) {
      final failure = ref.read(offerActionControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? l10n.offerRejectFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
