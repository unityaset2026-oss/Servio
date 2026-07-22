import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/formatters/iban_input_formatters.dart';
import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../controllers/profile_setup_controller.dart';
import 'profile_step_header.dart';
import 'provider_setup_helpers.dart';

class ProviderSetupPaymentInfoStep extends ConsumerStatefulWidget {
  const ProviderSetupPaymentInfoStep({super.key});

  @override
  ConsumerState<ProviderSetupPaymentInfoStep> createState() =>
      _ProviderSetupPaymentInfoStepState();
}

class _ProviderSetupPaymentInfoStepState
    extends ConsumerState<ProviderSetupPaymentInfoStep> {
  final _formKey = GlobalKey<FormState>();
  final _ibanCtrl = TextEditingController();
  final _tcknCtrl = TextEditingController();
  final _accountNameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillFromDraft();
  }

  @override
  void dispose() {
    _ibanCtrl.dispose();
    _tcknCtrl.dispose();
    _accountNameCtrl.dispose();
    super.dispose();
  }

  void _prefillFromDraft() {
    final draft = ref.read(profileSetupControllerProvider).providerDraft;
    if (draft != null) {
      _ibanCtrl.text = draft.iban?.isNotEmpty == true ? draft.iban! : 'TR';
      _tcknCtrl.text = draft.tckn ?? '';
      _accountNameCtrl.text = draft.accountHolderName ?? '';
    } else {
      _ibanCtrl.text = 'TR';
    }
  }

  String? _validateIdentityOrTaxNumber(BuildContext context, String? value) {
    final l10n = context.l10n;
    if (value == null || value.trim().isEmpty) {
      return l10n.identityOrTaxNumberRequired;
    }
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length == 10) return Validators.taxNumber(cleaned);
    if (cleaned.length == 11) return Validators.tckn(cleaned);
    return l10n.identityOrTaxNumberLengthError;
  }

  void _onBack() {
    ref.read(profileSetupControllerProvider.notifier).previousStep();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(profileSetupControllerProvider.notifier);
    final setupState = ref.read(profileSetupControllerProvider);
    final currentDraft = setupState.providerDraft;

    if (currentDraft != null) {
      final draft = currentDraft.copyWith(
        iban: _ibanCtrl.text.trim(),
        tckn: _tcknCtrl.text.trim(),
        accountHolderName: _accountNameCtrl.text.trim(),
      );
      controller.updateProviderDraft(draft);
    }

    final success = await controller.submitProviderProfile();

    if (!mounted) return;

    final failure = ref.read(profileSetupControllerProvider).failure;
    if (!success && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.localizedMessage(context.l10n)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (success && mounted) {
      context.go(RoutePaths.applicationSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          ProfileStepHeader(
            currentStep: 4,
            totalSteps: 4,
            title: l10n.paymentBankInfoTitle,
            subtitle: l10n.paymentBankInfoSubtitle,
          ),
          const SizedBox(height: AppSpacing.lg),
          ProviderSetupSectionCard(
            icon: Icons.account_balance_outlined,
            title: l10n.bankAccountInfo,
            children: [
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.accountHolderName,
                controller: _accountNameCtrl,
                hintText: l10n.fullNameHint,
                textCapitalization: TextCapitalization.words,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(
                    3,
                    l10n.accountHolderNameValidationLabel,
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.paymentInfoUsageNotice,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.ibanNumber,
                controller: _ibanCtrl,
                hintText: l10n.ibanHint,
                textCapitalization: TextCapitalization.none,
                inputFormatters: [IbanInputFormatters.trIban()],
                validator: Validators.compose([
                  Validators.required,
                  Validators.iban,
                ]),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.identityOrTaxNumber,
                controller: _tcknCtrl,
                hintText: l10n.identityOrTaxNumberHint,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  NumericInputFormatters.digitsOnly(maxLength: 11),
                ],
                validator: (value) =>
                    _validateIdentityOrTaxNumber(context, value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.tertiary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    color: AppColors.tertiary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.iyzicoVerificationNotice,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  child: Text(
                    l10n.backAction,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    final isSubmitting = ref
                        .watch(profileSetupControllerProvider)
                        .isSubmitting;
                    return ProviderSetupSubmitButton(
                      onPressed: _onSubmit,
                      isSubmitting: isSubmitting,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
