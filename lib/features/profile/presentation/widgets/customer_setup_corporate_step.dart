import 'package:flutter/material.dart';

import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import 'customer_setup_section_card.dart';

class CustomerSetupCorporateStep extends StatelessWidget {
  final TextEditingController sectorCtrl;
  final TextEditingController authorizedPersonCtrl;
  final TextEditingController authorizedTitleCtrl;
  final TextEditingController taxOfficeCtrl;
  final TextEditingController taxNumberCtrl;

  final FocusNode sectorFocus;
  final FocusNode authorizedPersonFocus;
  final FocusNode authorizedTitleFocus;
  final FocusNode taxOfficeFocus;
  final FocusNode taxNumberFocus;
  final FocusNode nextFocus;

  const CustomerSetupCorporateStep({
    super.key,
    required this.sectorCtrl,
    required this.authorizedPersonCtrl,
    required this.authorizedTitleCtrl,
    required this.taxOfficeCtrl,
    required this.taxNumberCtrl,
    required this.sectorFocus,
    required this.authorizedPersonFocus,
    required this.authorizedTitleFocus,
    required this.taxOfficeFocus,
    required this.taxNumberFocus,
    required this.nextFocus,
  });

  @override
  Widget build(BuildContext context) {
    return CustomerSetupSectionCard(
      icon: Icons.business_rounded,
      title: 'Şirket Bilgileri',
      children: [
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Sektör',
          controller: sectorCtrl,
          focusNode: sectorFocus,
          hintText: 'Örn: İnşaat, Tekstil, Gıda',
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => authorizedPersonFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Yetkili Kişi Ad Soyad',
          controller: authorizedPersonCtrl,
          focusNode: authorizedPersonFocus,
          hintText: 'Şirket adına işlem yapacak kişi',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => authorizedTitleFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Yetkili Kişi Unvanı',
          controller: authorizedTitleCtrl,
          focusNode: authorizedTitleFocus,
          hintText: 'Örn: Genel Müdür, Şirket Yetkilisi',
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => taxOfficeFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Vergi Dairesi',
          controller: taxOfficeCtrl,
          focusNode: taxOfficeFocus,
          hintText: 'Örn: Ankara Kurumlar',
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => taxNumberFocus.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Vergi Numarası',
          controller: taxNumberCtrl,
          focusNode: taxNumberFocus,
          hintText: '10 haneli vergi numarası',
          keyboardType: TextInputType.number,
          inputFormatters: [NumericInputFormatters.digitsOnly(maxLength: 10)],
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => nextFocus.requestFocus(),
        ),
      ],
    );
  }
}
