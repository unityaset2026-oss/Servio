import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../domain/profile.dart';
import '../../domain/profile_draft.dart';
import '../controllers/profile_edit_controller.dart';
import '../controllers/profile_view_providers.dart';
import '../widgets/profile_edit_categories.dart';
import '../widgets/profile_edit_location.dart';
import '../widgets/profile_edit_personal_info.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({required this.profile, super.key});

  final Profile profile;

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final _selectedCategories = <String>{};
  double? _latitude;
  double? _longitude;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl.text = p.fullName;
    _phoneCtrl.text = p.phone ?? '';
    _emailCtrl.text = p.email ?? '';
    _cityCtrl.text = p.city ?? '';
    _districtCtrl.text = p.district ?? '';
    _addressCtrl.text = p.address ?? '';
    _latitude = p.latitude;
    _longitude = p.longitude;
    _selectedCategories.addAll(p.preferredCategoryIds);
    _avatarUrl = p.avatarUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _onAvatarChanged() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 512,
      maxHeight: 512,
    );

    if (image == null) return;

    final file = File(image.path);
    final fileName = p.basename(image.path);
    final contentType = lookupMimeType(image.path) ?? 'image/jpeg';

    final url = await ref
        .read(profileEditControllerProvider.notifier)
        .uploadAvatar(
          entityId: widget.profile.id,
          file: file,
          fileName: fileName,
          contentType: contentType,
        );

    if (url != null && mounted) {
      setState(() => _avatarUrl = url);
    } else if (mounted) {
      final error = ref.read(profileEditControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.localizedMessage(context.l10n))));
      }
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = widget.profile;
    final userId = profile.id;

    final draft = ProfileDraft(
      userId: userId,
      fullName: _nameCtrl.text.trim(),
      phone: normalizePhoneNumber(_phoneCtrl.text),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      avatarUrl: _avatarUrl,
      city: _cityCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      customerType: 'individual',
      role: profile.role,
      preferredCategories: _selectedCategories.toList(),
    );

    final result = await ref
        .read(profileEditControllerProvider.notifier)
        .saveProfile(draft: draft);

    if (!mounted) return;

    if (result != null) {
      ref.invalidate(profileViewProvider(userId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileUpdated),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } else {
      final error = ref.read(profileEditControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.localizedMessage(context.l10n)),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final editState = ref.watch(profileEditControllerProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileEditPersonalInfo(
                nameController: _nameCtrl,
                phoneController: _phoneCtrl,
                emailController: _emailCtrl,
                avatarUrl: _avatarUrl,
                onAvatarChanged: _onAvatarChanged,
                isUploadingAvatar: editState.isUploadingAvatar,
              ),
              const SizedBox(height: AppSpacing.lg),
              ProfileEditLocation(
                cityController: _cityCtrl,
                districtController: _districtCtrl,
                addressController: _addressCtrl,
                latitude: _latitude,
                longitude: _longitude,
                onLocationSelected: (result) {
                  _latitude = result.latitude;
                  _longitude = result.longitude;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              ProfileEditCategories(
                categoriesAsync: categoriesAsync,
                selectedCategories: _selectedCategories,
                onCategorySelected: (categoryId, selected) {
                  setState(() {
                    if (selected) {
                      _selectedCategories.add(categoryId);
                    } else {
                      _selectedCategories.remove(categoryId);
                    }
                  });
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: editState.isSaving ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    disabledBackgroundColor: AppColors.surfaceVariant,
                    disabledForegroundColor: AppColors.textMuted,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  child: editState.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.surface,
                          ),
                        )
                      : Text(
                          l10n.saveChanges,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
