import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../domain/corporate_profile.dart';
import '../../domain/corporate_profile_draft.dart';
import '../../domain/profile.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_setup_metadata.dart';
import '../controllers/profile_providers.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import '../controllers/profile_view_providers.dart';
import '../widgets/profile_edit_categories.dart';
import '../widgets/profile_edit_corporate.dart';
import '../widgets/profile_edit_location.dart';
import '../widgets/profile_edit_personal_info.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({
    required this.profile,
    this.corporateProfile,
    super.key,
  });

  final Profile profile;
  final CorporateProfile? corporateProfile;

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
  String? _avatarUrl;
  bool _isUploadingAvatar = false;

  // Corporate controllers
  final _companyNameCtrl = TextEditingController();
  final _taxOfficeCtrl = TextEditingController();
  final _taxNumberCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController();
  final _authorizedPersonCtrl = TextEditingController();

  final _saving = ValueNotifier<bool>(false);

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
    _selectedCategories.addAll(p.preferredCategoryIds);
    _avatarUrl = p.avatarUrl;

    final cp = widget.corporateProfile;
    if (cp != null) {
      _companyNameCtrl.text = cp.companyName;
      _taxOfficeCtrl.text = cp.taxOffice ?? '';
      _taxNumberCtrl.text = cp.taxNumber ?? '';
      _sectorCtrl.text = cp.sector ?? '';
      _authorizedPersonCtrl.text = cp.authorizedPersonName ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    _companyNameCtrl.dispose();
    _taxOfficeCtrl.dispose();
    _taxNumberCtrl.dispose();
    _sectorCtrl.dispose();
    _authorizedPersonCtrl.dispose();
    _saving.dispose();
    super.dispose();
  }

  bool get _isCorporate => widget.corporateProfile != null;

  List<String> _districtOptions(List<ServiceRegion> regions) {
    final selectedCity = _cityCtrl.text.trim();
    if (selectedCity.isEmpty) return const <String>[];
    return (regions
        .where((region) => region.cityName == selectedCity)
        .map((region) => region.districtName)
        .toSet()
        .toList()
      ..sort());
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

    setState(() => _isUploadingAvatar = true);

    try {
      final mediaRepo = ref.read(mediaRepositoryProvider);
      final file = File(image.path);
      final fileName = p.basename(image.path);
      final contentType = lookupMimeType(image.path) ?? 'image/jpeg';

      final mediaFile = await mediaRepo.uploadMedia(
        entityType: MediaEntityType.avatar,
        entityId: widget.profile.id,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );

      setState(() => _avatarUrl = mediaFile.url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Avatar yüklenemedi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = widget.profile;
    final userId = profile.id;
    final repository = ref.read(profileRepositoryProvider);

    _saving.value = true;

    try {
      final draft = ProfileDraft(
        userId: userId,
        fullName: _nameCtrl.text.trim(),
        phone: normalizeTurkishMobileNumber(_phoneCtrl.text),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        avatarUrl: _avatarUrl,
        city: _cityCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim(),
        customerType: profile.customerType ?? 'individual',
        role: profile.role,
        preferredCategories: _selectedCategories.toList(),
      );

      final result = await repository.upsertProfile(draft);

      final profileUpdated = result.when(
        success: (_) => true,
        failure: (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failure.message),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
          return false;
        },
      );

      if (!profileUpdated) return;

      if (_isCorporate) {
        final corporateDraft = CorporateProfileDraft(
          userId: userId,
          companyName: _companyNameCtrl.text.trim(),
          taxOffice: _taxOfficeCtrl.text.trim().isEmpty
              ? null
              : _taxOfficeCtrl.text.trim(),
          taxNumber: _taxNumberCtrl.text.trim().isEmpty
              ? null
              : _taxNumberCtrl.text.trim(),
          sector: _sectorCtrl.text.trim().isEmpty
              ? null
              : _sectorCtrl.text.trim(),
          authorizedPersonName: _authorizedPersonCtrl.text.trim().isEmpty
              ? null
              : _authorizedPersonCtrl.text.trim(),
          address: _addressCtrl.text.trim().isEmpty
              ? null
              : _addressCtrl.text.trim(),
          district: _districtCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
        );

        final corpResult = await repository.upsertCorporateProfile(
          corporateDraft,
        );

        final corpUpdated = corpResult.when(
          success: (_) => true,
          failure: (failure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
            return false;
          },
        );

        if (!corpUpdated) return;
      }

      ref.invalidate(profileViewProvider(userId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil güncellendi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) _saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profili Düzenle')),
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
                isCorporate: _isCorporate,
                avatarUrl: _avatarUrl,
                onAvatarChanged: _onAvatarChanged,
                isUploadingAvatar: _isUploadingAvatar,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_isCorporate) ...[
                ProfileEditCorporate(
                  companyNameController: _companyNameCtrl,
                  taxOfficeController: _taxOfficeCtrl,
                  taxNumberController: _taxNumberCtrl,
                  sectorController: _sectorCtrl,
                  authorizedPersonController: _authorizedPersonCtrl,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              ProfileEditLocation(
                cityController: _cityCtrl,
                districtController: _districtCtrl,
                addressController: _addressCtrl,
                citiesAsync: citiesAsync,
                serviceRegionsAsync: serviceRegionsAsync,
                districtOptions: _districtOptions,
                onCityChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _cityCtrl.text = value;
                    _districtCtrl.clear();
                  });
                },
                onDistrictChanged: (value) {
                  if (value == null) return;
                  setState(() => _districtCtrl.text = value);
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
                child: ValueListenableBuilder<bool>(
                  valueListenable: _saving,
                  builder: (context, saving, child) {
                    return ElevatedButton(
                      onPressed: saving ? null : _onSave,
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
                      child: saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Text(
                              'Değişiklikleri Kaydet',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
