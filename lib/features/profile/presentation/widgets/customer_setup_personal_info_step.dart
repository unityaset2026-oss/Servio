import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import 'customer_setup_section_card.dart';

class CustomerSetupPersonalInfoStep extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final FocusNode nameFocus;
  final FocusNode phoneFocus;
  final FocusNode emailFocus;
  final FocusNode nextFocus;

  const CustomerSetupPersonalInfoStep({
    super.key,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.nameFocus,
    required this.phoneFocus,
    required this.emailFocus,
    required this.nextFocus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return CustomerSetupSectionCard(
      icon: Icons.person_rounded,
      title: l10n.personalInfo,
      children: [
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: l10n.fullName,
          controller: nameCtrl,
          focusNode: nameFocus,
          hintText: l10n.fullNameHint,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required,
            Validators.minLength(3, l10n.fullNameValidationLabel),
          ]),
          onSubmitted: (_) => phoneFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: l10n.phone,
          controller: phoneCtrl,
          focusNode: phoneFocus,
          hintText: l10n.phoneHint,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          inputFormatters: [PhoneFormatter()],
          validator: Validators.compose([
            Validators.required,
            Validators.phone,
          ]),
          onSubmitted: (_) => emailFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: l10n.email,
          controller: emailCtrl,
          focusNode: emailFocus,
          hintText: l10n.emailHint,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => nextFocus.requestFocus(),
        ),
      ],
    );
  }
}
