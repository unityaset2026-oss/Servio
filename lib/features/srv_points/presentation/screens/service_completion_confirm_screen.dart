import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_action_controller.dart';
import '../widgets/srv_widgets.dart';

class ServiceCompletionConfirmScreen extends ConsumerStatefulWidget {
  const ServiceCompletionConfirmScreen({
    super.key,
    required this.jobId,
    required this.appointmentId,
  });

  final String jobId;
  final String appointmentId;

  @override
  ConsumerState<ServiceCompletionConfirmScreen> createState() =>
      _ServiceCompletionConfirmScreenState();
}

class _ServiceCompletionConfirmScreenState
    extends ConsumerState<ServiceCompletionConfirmScreen> {
  int? _selectedIndex;

  static List<({String title, String description, IconData icon, Color color, String srvImpact})> _optionsFor(BuildContext context) {
    final l10n = context.l10n;
    return [
      (
        title: l10n.satisfiedOption,
        description: l10n.satisfiedDesc,
        icon: Icons.sentiment_satisfied_alt_rounded,
        color: AppColors.tertiary,
        srvImpact: l10n.satisfiedSrvImpact,
      ),
      (
        title: l10n.neutralOption,
        description: l10n.neutralDesc,
        icon: Icons.sentiment_neutral_rounded,
        color: AppColors.warning,
        srvImpact: l10n.neutralSrvImpact,
      ),
      (
        title: l10n.dissatisfiedOption,
        description: l10n.dissatisfiedDesc,
        icon: Icons.sentiment_dissatisfied_rounded,
        color: AppColors.error,
        srvImpact: l10n.dissatisfiedSrvImpact,
      ),
    ];
  }

  Future<void> _confirm() async {
    if (_selectedIndex == null) return;

    final satisfactions = ['satisfied', 'neutral', 'dissatisfied'];

    final result = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .confirmServiceCompletion(
          jobId: widget.jobId,
          appointmentId: widget.appointmentId,
          satisfaction: satisfactions[_selectedIndex!],
        );

    if (!mounted) return;

    if (result != null) {
      await _showSuccessDialog(result);
    } else {
      final error = ref.read(srvPointsActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _showSuccessDialog(Map<String, dynamic> result) async {
    final earned = result['points_earned'] ?? 10;
    final total = result['wallet_total'] ?? 0;
    final l10n = context.l10n;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 56,
                color: AppColors.tertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.serviceConfirmedTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.srvPointsEarned(earned, total),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tertiarySwatch.last,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  l10n.totalSrvBalance(total),
                  style: const TextStyle(
                    color: AppColors.tertiary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ctx.pop();
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.okAction),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSubmitting = ref.watch(srvPointsActionControllerProvider).isSubmitting;
    final options = _optionsFor(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.serviceConfirmationTitle)),
      body: isSubmitting
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.confirming,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.jobSummary,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.jobNumber(widget.jobId),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.serviceCompletePrompt,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SrvInfoNotice(
                    icon: Icons.info_outline_rounded,
                    message: l10n.srvPointsInfo,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...List.generate(options.length, (index) {
                    final option = options[index];
                    final isSelected = _selectedIndex == index;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < options.length - 1 ? AppSpacing.sm : 0,
                      ),
                      child: SatisfactionChoiceCard(
                        title: option.title,
                        description: option.description,
                        icon: option.icon,
                        color: option.color,
                        srvImpact: option.srvImpact,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed:
                          _selectedIndex != null && !isSubmitting
                              ? _confirm
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.surfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: Text(
                        l10n.confirmButton,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton.icon(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) {
                          final dialogL10n = ctx.l10n;
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            title: Text(dialogL10n.reportIssue),
                            content: Text(dialogL10n.reportIssueDescription),
                            actions: [
                              TextButton(
                                onPressed: () => ctx.pop(),
                                child: Text(dialogL10n.closeAction),
                              ),
                              FilledButton(
                                onPressed: () {
                                  ctx.pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(dialogL10n.supportNotified),
                                    ),
                                  );
                                },
                                child: Text(dialogL10n.reportButton),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    icon: const Icon(
                      Icons.report_problem_outlined,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    label: Text(
                      l10n.reportIssue,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
