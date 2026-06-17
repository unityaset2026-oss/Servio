import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../jobs/domain/job_status.dart';
import '../../../jobs/domain/job.dart';
import '../controllers/offer_create_controller.dart';
import '../widgets/offer_form.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';

class OfferCreateScreen extends ConsumerStatefulWidget {
  const OfferCreateScreen({super.key, required this.job});

  final Job job;

  @override
  ConsumerState<OfferCreateScreen> createState() => _OfferCreateScreenState();
}

class _OfferCreateScreenState extends ConsumerState<OfferCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  @override
  void dispose() {
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = double.tryParse(_priceCtrl.text);
    if (price == null) return;

    final currentUserId = ref.read(authControllerProvider).session?.user.id;
    if (currentUserId == null) return;

    if (widget.job.status != JobStatus.pending &&
        widget.job.status != JobStatus.offered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu talep teklif almaya kapalı.')),
      );
      return;
    }

    final profileView = await ref.read(
      profileViewProvider(currentUserId).future,
    );
    if (!mounted) return;

    final providerProfile = profileView.providerProfile;
    if (providerProfile?.verificationStatus !=
        ProviderVerificationStatus.approved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.',
          ),
        ),
      );
      return;
    }

    if (providerProfile?.categoryId != widget.job.categoryId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu talep hizmet kategorinizle eşleşmiyor.'),
        ),
      );
      return;
    }

    final providerId = providerProfile?.id;

    if (providerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hizmet veren bilgisi bulunamadı.')),
      );
      return;
    }

    final success = await ref
        .read(offerCreateControllerProvider.notifier)
        .submitOffer(
          jobId: widget.job.id,
          providerId: providerId,
          price: price,
          description: _descriptionCtrl.text,
          estimatedDuration: _durationCtrl.text,
        );

    if (success != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teklifiniz başarıyla gönderildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } else if (mounted) {
      final failure = ref.read(offerCreateControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? 'Teklif gönderilemedi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerCreateControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Teklif Ver'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl + 88,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _JobSummaryCard(job: widget.job),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Teklif Bilgileri',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Müşterinin değerlendirebilmesi için net ve uygulanabilir bir teklif girin.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OfferForm(
              formKey: _formKey,
              priceController: _priceCtrl,
              durationController: _durationCtrl,
              descriptionController: _descriptionCtrl,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _SubmitBar(
        isSubmitting: state.isSubmitting,
        onSubmit: _submit,
      ),
    );
  }
}

class _JobSummaryCard extends StatelessWidget {
  const _JobSummaryCard({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final location = [
      if (job.district != null && job.district!.isNotEmpty) job.district!,
      if (job.city != null && job.city!.isNotEmpty) job.city!,
    ].join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.work_outline_rounded,
                  color: AppColors.secondary,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  job.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (location.isNotEmpty)
                _SummaryPill(icon: Icons.location_on_outlined, label: location),
              if (job.preferredDate != null)
                _SummaryPill(
                  icon: Icons.event_outlined,
                  label: DateFormat(
                    'd MMM yyyy',
                    'tr',
                  ).format(job.preferredDate!),
                ),
              _SummaryPill(
                icon: Icons.payments_outlined,
                label: _budgetText(job),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _budgetText(Job job) {
    final min = job.budgetMin;
    final max = job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return 'Bütçe belirtilmedi';
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.isSubmitting, required this.onSubmit});

  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.96),
          border: Border(
            top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.surface,
              disabledBackgroundColor: AppColors.surfaceVariant,
              disabledForegroundColor: AppColors.textMuted,
              elevation: 0,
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
                : const Text(
                    'Teklifi Gönder',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ),
    );
  }
}
