import 'package:flutter/material.dart';

import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import 'profile_edit_section_card.dart';

class ProfileEditCorporate extends StatelessWidget {
  const ProfileEditCorporate({
    super.key,
    required this.companyNameController,
    required this.taxOfficeController,
    required this.taxNumberController,
    required this.sectorController,
    required this.authorizedPersonController,
  });

  final TextEditingController companyNameController;
  final TextEditingController taxOfficeController;
  final TextEditingController taxNumberController;
  final TextEditingController sectorController;
  final TextEditingController authorizedPersonController;

  @override
  Widget build(BuildContext context) {
    return ProfileEditSectionCard(
      icon: Icons.business_rounded,
      title: 'Şirket Bilgileri',
      children: [
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Firma Adı',
          controller: companyNameController,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Vergi Dairesi',
          controller: taxOfficeController,
          hintText: 'Örn: Ankara Kurumlar',
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Vergi Numarası',
          controller: taxNumberController,
          hintText: '10 haneli vergi numarası',
          keyboardType: TextInputType.number,
          inputFormatters: [NumericInputFormatters.digitsOnly(maxLength: 10)],
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Sektör',
          controller: sectorController,
          hintText: 'Örn: İnşaat, Tekstil, Gıda',
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Yetkili Kişi Ad Soyad',
          controller: authorizedPersonController,
          hintText: 'Şirket adına işlem yapacak kişi',
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }
}
