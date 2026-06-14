import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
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
    this.avatarUrl,
    this.onAvatarChanged,
    this.isUploadingAvatar = false,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final bool isCorporate;
  final String? avatarUrl;
  final VoidCallback? onAvatarChanged;
  final bool isUploadingAvatar;

  @override
  Widget build(BuildContext context) {
    return ProfileEditSectionCard(
      icon: Icons.person_rounded,
      title: 'Kişisel Bilgiler',
      children: [
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    width: 4,
                  ),
                ),
                child: ClipOval(
                  child: isUploadingAvatar
                      ? const Center(child: CircularProgressIndicator())
                      : avatarUrl != null
                          ? AppCachedImage(
                              imageUrl: avatarUrl,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppColors.surfaceVariant,
                              child: const Icon(
                                Icons.person_rounded,
                                size: 50,
                                color: AppColors.textMuted,
                              ),
                            ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: isUploadingAvatar ? null : onAvatarChanged,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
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
