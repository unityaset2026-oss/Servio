import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';

class OfferForm extends StatelessWidget {
  const OfferForm({
    super.key,
    required this.formKey,
    required this.priceController,
    required this.durationController,
    required this.durationUnit,
    required this.onDurationUnitChanged,
    required this.descriptionController,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController priceController;
  final TextEditingController durationController;
  final OfferDurationUnit durationUnit;
  final ValueChanged<OfferDurationUnit> onDurationUnitChanged;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OfferTextField(
            label: context.l10n.offerAmount,
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [NumericInputFormatters.moneyAmount()],
            validator: Validators.compose([
              Validators.required,
              (value) {
                final price = double.tryParse(value ?? '');
                if (price == null || price <= 0) {
                  return context.l10n.enterValidAmount;
                }
                return null;
              },
            ]),
            prefixIcon: Icons.payments_outlined,
            suffixText: '₺',
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          _OfferDurationField(
            controller: durationController,
            unit: durationUnit,
            onUnitChanged: onDurationUnitChanged,
          ),
          const SizedBox(height: AppSpacing.md),
          _OfferTextField(
            label: context.l10n.descriptionLabel,
            controller: descriptionController,
            hintText: context.l10n.jobScopeHint,
            maxLines: 5,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            textCapitalization: TextCapitalization.sentences,
            prefixIcon: Icons.notes_rounded,
            textInputAction: TextInputAction.newline,
          ),
        ],
      ),
    );
  }
}

enum OfferDurationUnit {
  day,
  week,
  month;
}

class _OfferDurationField extends StatelessWidget {
  const _OfferDurationField({
    required this.controller,
    required this.unit,
    required this.onUnitChanged,
  });

  final TextEditingController controller;
  final OfferDurationUnit unit;
  final ValueChanged<OfferDurationUnit> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unitLabels = {
      OfferDurationUnit.day: l10n.dayUnit,
      OfferDurationUnit.week: l10n.weekUnit,
      OfferDurationUnit.month: l10n.monthUnit,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _OfferTextField(
            label: l10n.estimatedDuration,
            controller: controller,
            hintText: context.l10n.durationExample(2),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) return null;
              final amount = int.tryParse(trimmed);
              if (amount == null || amount <= 0) {
                return l10n.enterValidDuration;
              }
              return null;
            },
            prefixIcon: Icons.timer_outlined,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 124,
          child: DropdownButtonFormField<OfferDurationUnit>(
            initialValue: unit,
            decoration: InputDecoration(
              labelText: l10n.unit,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(
                  color: AppColors.secondary,
                  width: 1.8,
                ),
              ),
            ),
            items: OfferDurationUnit.values
                .map(
                  (unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unitLabels[unit]!),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onUnitChanged(value);
            },
          ),
        ),
      ],
    );
  }
}

class _OfferTextField extends StatelessWidget {
  const _OfferTextField({
    required this.label,
    required this.controller,
    required this.prefixIcon,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.suffixText,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final IconData prefixIcon;
  final String? hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String? value)? validator;
  final String? suffixText;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        suffixText: suffixText,
        prefixIcon: Icon(prefixIcon, size: 22),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.secondary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.error, width: 1.8),
        ),
      ),
    );
  }
}
