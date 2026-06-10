import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../domain/corporate_profile.dart';
import '../../domain/corporate_profile_draft.dart';
import '../../domain/profile.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_setup_metadata.dart';
import '../controllers/profile_providers.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import '../controllers/profile_view_providers.dart';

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

  // Corporate controllers
  final _companyNameCtrl = TextEditingController();
  final _taxOfficeCtrl = TextEditingController();
  final _taxNumberCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController();
  final _authorizedPersonCtrl = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl.text = p.fullName;
    _phoneCtrl.text = p.phone;
    _emailCtrl.text = p.email ?? '';
    _cityCtrl.text = p.city ?? '';
    _districtCtrl.text = p.district ?? '';
    _addressCtrl.text = p.address ?? '';
    _selectedCategories.addAll(p.preferredCategoryIds);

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

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = widget.profile;
    final userId = profile.id;
    final repository = ref.read(profileRepositoryProvider);

    setState(() => _saving = true);

    try {
      final draft = ProfileDraft(
        userId: userId,
        fullName: _nameCtrl.text.trim(),
        phone: normalizeTurkishMobileNumber(_phoneCtrl.text),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        address:
            _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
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
          address:
              _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
          district: _districtCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
        );

        final corpResult =
            await repository.upsertCorporateProfile(corporateDraft);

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
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profili Düzenle'),
      ),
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
              _buildSectionCard(
                icon: Icons.person_rounded,
                title: 'Kişisel Bilgiler',
                children: [
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: _isCorporate ? 'Resmi Şirket Unvanı' : 'Ad Soyad',
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Telefon',
                    controller: _phoneCtrl,
                    hintText: '5XX XXX XX XX',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [PhoneFormatter()],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'E-posta',
                    controller: _emailCtrl,
                    hintText: 'ornek@email.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_isCorporate)
                _buildSectionCard(
                  icon: Icons.business_rounded,
                  title: 'Şirket Bilgileri',
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      label: 'Firma Adı',
                      controller: _companyNameCtrl,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      label: 'Vergi Dairesi',
                      controller: _taxOfficeCtrl,
                      hintText: 'Örn: Ankara Kurumlar',
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      label: 'Vergi Numarası',
                      controller: _taxNumberCtrl,
                      hintText: '10 haneli vergi numarası',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      label: 'Sektör',
                      controller: _sectorCtrl,
                      hintText: 'Örn: İnşaat, Tekstil, Gıda',
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      label: 'Yetkili Kişi Ad Soyad',
                      controller: _authorizedPersonCtrl,
                      hintText: 'Şirket adına işlem yapacak kişi',
                      textCapitalization: TextCapitalization.words,
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),
              _buildSectionCard(
                icon: Icons.location_on_outlined,
                title: 'Adres',
                children: [
                  const SizedBox(height: AppSpacing.md),
                  citiesAsync.when(
                    data: (cities) {
                      if (cities.isEmpty) {
                        return const Text(
                          'Şehir listesi yüklenemedi.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        );
                      }
                      final cityNames =
                          cities.map((city) => city.name).toSet();
                      final selectedCity = cityNames.contains(_cityCtrl.text)
                          ? _cityCtrl.text
                          : null;
                      return DropdownButtonFormField<String>(
                        initialValue: selectedCity,
                        decoration: const InputDecoration(
                          labelText: 'Şehir',
                          border: OutlineInputBorder(),
                        ),
                        items: cities
                            .map(
                              (city) => DropdownMenuItem(
                                value: city.name,
                                child: Text(city.name),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _cityCtrl.text = value;
                            _districtCtrl.clear();
                          });
                        },
                      );
                    },
                    loading: () =>
                        const LinearProgressIndicator(minHeight: 2),
                    error: (_, _) => const Text(
                      'Şehirler yüklenemedi.',
                      style: TextStyle(fontSize: 13, color: AppColors.error),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  serviceRegionsAsync.when(
                    data: (regions) {
                      final districts = _districtOptions(regions);
                      if (districts.isEmpty) {
                        return const Text(
                          'Seçili şehir için aktif ilçe bulunamadı.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        );
                      }
                      final selectedDistrict =
                          districts.contains(_districtCtrl.text)
                              ? _districtCtrl.text
                              : null;
                      return DropdownButtonFormField<String>(
                        initialValue: selectedDistrict,
                        decoration: const InputDecoration(
                          labelText: 'İlçe',
                          border: OutlineInputBorder(),
                        ),
                        items: districts
                            .map(
                              (district) => DropdownMenuItem(
                                value: district,
                                child: Text(district),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _districtCtrl.text = value);
                        },
                      );
                    },
                    loading: () =>
                        const LinearProgressIndicator(minHeight: 2),
                    error: (_, _) => const Text(
                      'İlçeler yüklenemedi.',
                      style: TextStyle(fontSize: 13, color: AppColors.error),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Açık adres',
                    controller: _addressCtrl,
                    hintText: 'Mahalle, sokak, bina ve daire no...',
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildSectionCard(
                icon: Icons.category_rounded,
                title: 'Tercih Edilen Kategoriler',
                children: [
                  const SizedBox(height: AppSpacing.md),
                  categoriesAsync.when(
                    data: (categories) {
                      if (categories.isEmpty) {
                        return const Text(
                          'Gösterilecek hizmet alanı bulunamadı.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        );
                      }
                      return Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: categories.map((category) {
                          final isSelected =
                              _selectedCategories.contains(category.id);
                          return FilterChip(
                            label: Text(
                              category.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? AppColors.surface
                                    : AppColors.text,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedCategories.add(category.id);
                                } else {
                                  _selectedCategories.remove(category.id);
                                }
                              });
                            },
                            backgroundColor: AppColors.surfaceVariant,
                            selectedColor: AppColors.secondary,
                            checkmarkColor: AppColors.surface,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm + 2,
                              vertical: AppSpacing.xs + 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () =>
                        const LinearProgressIndicator(minHeight: 2),
                    error: (_, _) => const Text(
                      'Kategoriler yüklenemedi.',
                      style: TextStyle(fontSize: 13, color: AppColors.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _onSave,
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
                  child: _saving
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}
