import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../jobs/domain/job_status.dart';
import '../../../jobs/domain/job.dart';
import '../controllers/offer_create_controller.dart';
import '../controllers/offer_providers.dart';
import '../widgets/offer_form.dart';
import '../../domain/offer.dart';
import '../../domain/offer_status.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../srv_points/presentation/controllers/srv_providers.dart';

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
  OfferDurationUnit _durationUnit = OfferDurationUnit.day;

  String get _durationUnitLabel {
    return switch (_durationUnit) {
      OfferDurationUnit.day => context.l10n.dayUnit,
      OfferDurationUnit.week => context.l10n.weekUnit,
      OfferDurationUnit.month => context.l10n.monthUnit,
    };
  }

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
        SnackBar(content: Text(context.l10n.offerClosedForOffers)),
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
        SnackBar(
          content: Text(context.l10n.offerNeedApplication),
        ),
      );
      return;
    }

    if (providerProfile?.categoryId != widget.job.categoryId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.offerCategoryMismatch),
        ),
      );
      return;
    }

    final providerId = providerProfile?.id;

    if (providerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.offerProviderInfoNotFound)),
      );
      return;
    }

    final durationAmount = _durationCtrl.text.trim();

    final success = await ref
        .read(offerCreateControllerProvider.notifier)
        .submitOffer(
          jobId: widget.job.id,
          providerId: providerId,
          price: price,
          description: _descriptionCtrl.text,
          estimatedDuration: durationAmount.isEmpty
              ? null
              : '$durationAmount $_durationUnitLabel',
        );

    if (success != null && mounted) {
      ref.invalidate(providerOfferForJobProvider(widget.job.id));
      ref.invalidate(offerControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.offerSentSuccessfully),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop(true);
    } else if (mounted) {
      final failure = ref.read(offerCreateControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? context.l10n.offerNotSent),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(offerCreateControllerProvider);
    final existingOffer = ref.watch(providerOfferForJobProvider(widget.job.id));
    final hasBlockingOffer =
        existingOffer.valueOrNull != null &&
        existingOffer.valueOrNull!.status != OfferStatus.cancelled;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          existingOffer.valueOrNull?.status == OfferStatus.cancelled
              ? l10n.resendOffer
              : l10n.sendOffer,
        ),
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
      body: hasBlockingOffer
          ? _ExistingOfferBlockedView(offer: existingOffer.valueOrNull!)
          : SingleChildScrollView(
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
                  if (widget.job.campaignId != null)
                    _CampaignInfoBanner(campaignId: widget.job.campaignId!),
                  if (existingOffer.valueOrNull?.status ==
                      OfferStatus.cancelled) ...[
                    const SizedBox(height: AppSpacing.md),
                    const _ReofferBanner(),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.offerInfoTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.offerGuidance,
                    style: const TextStyle(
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
                    durationUnit: _durationUnit,
                    onDurationUnitChanged: (unit) {
                      setState(() => _durationUnit = unit);
                    },
                    descriptionController: _descriptionCtrl,
                  ),
                ],
              ),
            ),
      bottomNavigationBar: hasBlockingOffer
          ? null
          : _SubmitBar(isSubmitting: state.isSubmitting, onSubmit: _submit),
    );
  }
}

class _ExistingOfferBlockedView extends StatelessWidget {
  const _ExistingOfferBlockedView({required this.offer});

  final Offer offer;

  String _statusLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (offer.status) {
      OfferStatus.pending => l10n.pendingFilter,
      OfferStatus.accepted => l10n.acceptedFilter,
      OfferStatus.rejected => l10n.rejectedFilter,
      OfferStatus.cancelled => l10n.offerCancelledStatus,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final priceStr = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: '\u20BA',
      decimalDigits: 0,
    ).format(offer.price);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xl),
          Icon(
            Icons.gpp_maybe_rounded,
            size: 64,
            color: AppColors.warning.withValues(alpha: 0.8),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.alreadyOfferedTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.7),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.offerAmountLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      priceStr,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.offerStatusSection,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                        child: Text(
                          _statusLabel(context),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.needCancelExistingOffer,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
              child: Text(l10n.goBackButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReofferBanner extends StatelessWidget {
  const _ReofferBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.infoBg.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.infoBorder.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              context.l10n.reofferBanner,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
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
                label: _budgetText(job, context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _budgetText(Job job, BuildContext context) {
    final min = job.budgetMin;
    final max = job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} \u20BA - ${max.toStringAsFixed(0)} \u20BA';
    }
    return context.l10n.budgetNotSpecified;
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
                : Text(
                    context.l10n.submitOfferButton,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CampaignInfoBanner extends ConsumerWidget {
  const _CampaignInfoBanner({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignAsync = ref.watch(campaignDetailProvider(campaignId));

    return campaignAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (campaign) {
        if (campaign == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.campaign_rounded,
                  color: AppColors.secondary,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kampanya: ${campaign.title}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        '%${campaign.discountRate.toStringAsFixed(0)} indirim',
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
          ),
        );
      },
    );
  }
}
