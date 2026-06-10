import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import 'customer_setup_section_card.dart';

class CustomerSetupPersonalInfoStep extends StatelessWidget {
  final bool isCorporate;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final FocusNode nameFocus;
  final FocusNode phoneFocus;
  final FocusNode emailFocus;
  final FocusNode nextFocus;

  const CustomerSetupPersonalInfoStep({
    super.key,
    required this.isCorporate,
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
    return CustomerSetupSectionCard(
      icon: Icons.person_rounded,
      title: 'Kişisel Bilgiler',
      children: [
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Ad Soyad',
          controller: nameCtrl,
          focusNode: nameFocus,
          hintText: isCorporate ? 'Resmi Şirket Unvanı' : 'Adınız Soyadınız',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required,
            Validators.minLength(3, 'Ad soyad'),
          ]),
          onSubmitted: (_) => phoneFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Telefon',
          controller: phoneCtrl,
          focusNode: phoneFocus,
          hintText: '5XX XXX XX XX',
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
          label: 'E-posta',
          controller: emailCtrl,
          focusNode: emailFocus,
          hintText: 'ornek@email.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => nextFocus.requestFocus(),
        ),
      ],
    );
  }
}
