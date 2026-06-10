import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import 'profile_edit_section_card.dart';

class ProfileEditPersonalInfo extends StatelessWidget {
  const ProfileEditPersonalInfo({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.isCorporate,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final bool isCorporate;

  @override
  Widget build(BuildContext context) {
    return ProfileEditSectionCard(
      icon: Icons.person_rounded,
      title: 'Kişisel Bilgiler',
      children: [
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: isCorporate ? 'Resmi Şirket Unvanı' : 'Ad Soyad',
          controller: nameController,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Telefon',
          controller: phoneController,
          hintText: '5XX XXX XX XX',
          keyboardType: TextInputType.phone,
          inputFormatters: [PhoneFormatter()],
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'E-posta',
          controller: emailController,
          hintText: 'ornek@email.com',
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }
}
