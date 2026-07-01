import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../srv_points/presentation/controllers/srv_providers.dart';
import '../../domain/job_step.dart';
import '../controllers/job_providers.dart';
import '../controllers/job_create_controller.dart';
import '../widgets/job_budget_date_form.dart';
import '../widgets/job_details_form.dart';
import '../widgets/job_category_selection.dart';
import '../widgets/job_location_form.dart';
import '../widgets/job_media_upload.dart';
import '../widgets/job_summary_review.dart';
import '../widgets/job_shell.dart';
import '../widgets/job_step_header.dart';

class JobCreateScreen extends ConsumerStatefulWidget {
  const JobCreateScreen({super.key});

  @override
  ConsumerState<JobCreateScreen> createState() => _JobCreateScreenState();
}

class _JobCreateScreenState extends ConsumerState<JobCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _campaignId;
  bool _didReadRouteParams = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didReadRouteParams) return;
    _didReadRouteParams = true;

    final Uri uri;
    try {
      uri = GoRouterState.of(context).uri;
    } catch (_) {
      return;
    }

    _campaignId = uri.queryParameters['campaignId'];
    if (_campaignId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(jobCreateControllerProvider.notifier)
            .updateDraft((draft) => draft.copyWith(campaignId: _campaignId));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobCreateControllerProvider);
    final totalSteps = JobStep.values.length;

    final campaignAsync = _campaignId != null
        ? ref.watch(campaignDetailProvider(_campaignId!))
        : null;

    return JobShell(
      fallbackRoute: RoutePaths.home,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (campaignAsync != null)
              campaignAsync.when(
                loading: () => const SizedBox(
                  height: 44,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (campaign) {
                  if (campaign == null) return const SizedBox.shrink();
                  return _buildCampaignBanner(campaign);
                },
              ),
            JobStepHeader(
              currentStep: state.currentStep.index + 1,
              totalSteps: totalSteps,
              title: _titleForStep(state.currentStep),
              subtitle: _subtitleForStep(state.currentStep),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildStepContent(state.currentStep),
            const SizedBox(height: AppSpacing.xl),
            _buildBottomButtons(state),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignBanner(dynamic campaign) {
    final discountRate = (campaign as dynamic).discountRate ?? 10;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.campaign_rounded,
            color: AppColors.secondary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kampanya: ${(campaign as dynamic).title ?? ""}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  '%${discountRate.toStringAsFixed(0)} indirim uygulanacak',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _titleForStep(JobStep step) {
    return switch (step) {
      JobStep.category => 'Kategori Seçimi',
      JobStep.details => 'İş Detayları',
      JobStep.location => 'Konum Bilgisi',
      JobStep.media => 'Fotoğraf Ekle',
      JobStep.budgetDate => 'Bütçe ve Tarih',
      JobStep.summaryReview => 'Özet ve Onay',
    };
  }

  String _subtitleForStep(JobStep step) {
    return switch (step) {
      JobStep.category => 'Hangi alanda hizmete ihtiyacınız var?',
      JobStep.details => 'İşinizin başlığını ve detaylarını girin.',
      JobStep.location => 'Hizmetin verileceği konumu belirtin.',
      JobStep.media => 'İşle ilgili fotoğraflar ekleyebilirsiniz.',
      JobStep.budgetDate => 'Bütçe aralığını ve tercih ettiğiniz tarihi girin.',
      JobStep.summaryReview => 'Göndermeden önce bilgilerinizi kontrol edin.',
    };
  }

  Widget _buildStepContent(JobStep step) {
    return switch (step) {
      JobStep.category => const JobCategorySelection(),
      JobStep.details => const JobDetailsForm(),
      JobStep.location => const JobLocationForm(),
      JobStep.media => const JobMediaUpload(),
      JobStep.budgetDate => const JobBudgetDateForm(),
      JobStep.summaryReview => const JobSummaryReview(),
    };
  }

  Widget _buildBottomButtons(JobCreateState state) {
    final step = state.currentStep;
    final isFirstStep = step == JobStep.category;
    final isLastStep = step == JobStep.summaryReview;

    if (isLastStep) {
      return _buildSubmitButton(state);
    }

    return Column(
      children: [
        _buildNextButton(),
        if (!isFirstStep) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildBackButton(),
        ],
      ],
    );
  }

  Widget _buildNextButton() {
    final state = ref.read(jobCreateControllerProvider);
    final canProceed = _canProceed(state.currentStep, state.draft);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canProceed ? _onNext : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: const Text(
          'Devam Et',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _onBack,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: const Text(
          'Geri',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(JobCreateState state) {
    final isSubmitting = state.isSubmitting;
    final isConfirmed = state.isSummaryConfirmed;
    final isEnabled = !isSubmitting && isConfirmed;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isEnabled ? _onSubmit : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          disabledBackgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              )
            : const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Talebi Oluştur',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }

  bool _canProceed(JobStep step, draft) {
    return switch (step) {
      JobStep.category => draft?.categoryId != null,
      JobStep.details =>
        (draft?.title.isNotEmpty ?? false) && draft!.title.length >= 5,
      JobStep.location => draft?.latitude != null && draft?.longitude != null,
      JobStep.media => true, // All fields optional
      JobStep.budgetDate => () {
        final min = draft?.budgetMin;
        final max = draft?.budgetMax;
        final preferredDate = draft?.preferredDate;
        if (min == null || max == null || preferredDate == null) return false;
        if (min != null && max == null) return false;
        if (min == null && max != null) return false;
        if (min != null && max != null && min > max) return false;
        return true;
      }(),
      JobStep.summaryReview => false, // Uses submit button instead
    };
  }

  void _onNext() {
    final controller = ref.read(jobCreateControllerProvider.notifier);
    final step = ref.read(jobCreateControllerProvider).currentStep;

    // Validate form fields for detail, location, and budgetDate steps
    if (step == JobStep.details || step == JobStep.budgetDate) {
      if (!_formKey.currentState!.validate()) {
        _scrollToFirstError();
        return;
      }
    }

    controller.nextStep();
  }

  void _onBack() {
    ref.read(jobCreateControllerProvider.notifier).previousStep();
  }

  Future<void> _onSubmit() async {
    final authState = ref.read(authControllerProvider);
    final userId = authState.session?.user.id;
    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Oturum bulunamadı. Lütfen tekrar giriş yapın.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final controller = ref.read(jobCreateControllerProvider.notifier);
    final jobId = await controller.submitJob(userId);

    if (!mounted) return;

    final failure = ref.read(jobCreateControllerProvider).failure;
    if (jobId == null && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (jobId != null && mounted) {
      ref.invalidate(profileViewProvider(userId));
      ref.invalidate(jobControllerProvider);
      context.go(RoutePaths.home);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Talebiniz başarıyla oluşturuldu.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _scrollToFirstError() {
    final context = _formKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.1,
    );
  }
}
