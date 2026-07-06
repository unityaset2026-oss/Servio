import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../controllers/job_create_controller.dart';

class JobBudgetDateForm extends ConsumerStatefulWidget {
  const JobBudgetDateForm({super.key});

  @override
  ConsumerState<JobBudgetDateForm> createState() => _JobBudgetDateFormState();
}

class _JobBudgetDateFormState extends ConsumerState<JobBudgetDateForm> {
  final _budgetMinCtrl = TextEditingController();
  final _budgetMaxCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(jobCreateControllerProvider.select((s) => s.draft));
    if (draft != null) {
      if (draft.budgetMin != null) {
        _budgetMinCtrl.text = draft.budgetMin!.toStringAsFixed(0);
      }
      if (draft.budgetMax != null) {
        _budgetMaxCtrl.text = draft.budgetMax!.toStringAsFixed(0);
      }
    }
  }

  @override
  void dispose() {
    _budgetMinCtrl.dispose();
    _budgetMaxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(jobCreateControllerProvider.select((s) => s.draft));
    final selectedDate = draft?.preferredDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          icon: Icons.payments_outlined,
          title: l10n.budgetRangeTitle,
          subtitle: l10n.requiredField,
          children: [
            Row(
              children: [
                Expanded(
                  child: AuthTextField(
                    label: l10n.minBudgetLabel,
                    controller: _budgetMinCtrl,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [NumericInputFormatters.digitsOnly()],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.minBudgetRequired;
                      }
                      if (value.isNotEmpty && _budgetMaxCtrl.text.isEmpty) {
                        return l10n.enterMaxBudget;
                      }
                      if (value.isNotEmpty) {
                        return Validators.positiveNumber(value, l10n.minBudgetLabel);
                      }
                      return null;
                    },
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        right: AppSpacing.sm,
                      ),
                      child: Text(
                        '₺',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    onChanged: (_) => _updateDraft(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AuthTextField(
                    label: l10n.maxBudgetLabel,
                    controller: _budgetMaxCtrl,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [NumericInputFormatters.digitsOnly()],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.maxBudgetRequired;
                      }
                      if (value.isNotEmpty && _budgetMinCtrl.text.isEmpty) {
                        return l10n.enterMinBudget;
                      }
                      if (value.isNotEmpty) {
                        final positiveError = Validators.positiveNumber(
                          value,
                          l10n.maxBudgetLabel,
                        );
                        if (positiveError != null) return positiveError;
                        return Validators.budgetRange(
                          _budgetMinCtrl.text,
                          value,
                        );
                      }
                      return null;
                    },
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        right: AppSpacing.sm,
                      ),
                      child: Text(
                        '₺',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    onChanged: (_) => _updateDraft(),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _buildSectionCard(
          icon: Icons.calendar_today_outlined,
          title: l10n.preferredDateTitle,
          subtitle: l10n.requiredField,
          children: [
            GestureDetector(
              onTap: () => _pickDate(context, selectedDate, l10n),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 20,
                      color: selectedDate != null
                          ? AppColors.secondary
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        selectedDate != null
                            ? DateFormat(
                                'd MMMM yyyy, EEEE',
                                'tr',
                              ).format(selectedDate)
                            : l10n.selectDateHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: selectedDate != null
                              ? AppColors.text
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                    if (selectedDate != null)
                      GestureDetector(
                        onTap: () {
                          ref
                              .read(jobCreateControllerProvider.notifier)
                              .updateDraft(
                                (d) => d.copyWith(
                                  preferredDate: null,
                                  clearPreferredDate: true,
                                ),
                              );
                        },
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (selectedDate == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.preferredDateRequired,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.error.withValues(alpha: 0.8),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context, DateTime? currentDate, dynamic l10n) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: l10n.selectPreferredDate,
      cancelText: l10n.cancelledShort,
      confirmText: l10n.selectAction,
    );
    if (picked != null) {
      ref
          .read(jobCreateControllerProvider.notifier)
          .updateDraft((d) => d.copyWith(preferredDate: picked));
    }
  }

  void _updateDraft() {
    final minText = _budgetMinCtrl.text.trim();
    final maxText = _budgetMaxCtrl.text.trim();
    ref
        .read(jobCreateControllerProvider.notifier)
        .updateDraft(
          (d) => d.copyWith(
            budgetMin: minText.isEmpty ? null : double.tryParse(minText),
            budgetMax: maxText.isEmpty ? null : double.tryParse(maxText),
            clearBudgetMin: minText.isEmpty,
            clearBudgetMax: maxText.isEmpty,
          ),
        );
  }
}

Widget _buildSectionCard({
  required IconData icon,
  required String title,
  String? subtitle,
  required List<Widget> children,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadow.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: AppColors.secondary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}
