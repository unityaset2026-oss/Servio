import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/validators/validators.dart';

import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../domain/profile_setup_step.dart';
import '../../domain/profile_setup_metadata.dart';
import '../../domain/provider_profile_draft.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import '../controllers/profile_setup_controller.dart';
import 'profile_setup_shell.dart';
import 'profile_step_header.dart';

class ProviderProfileSetupScreen extends ConsumerStatefulWidget {
  const ProviderProfileSetupScreen({super.key});

  @override
  ConsumerState<ProviderProfileSetupScreen> createState() =>
      _ProviderProfileSetupScreenState();
}

class _ProviderProfileSetupScreenState
    extends ConsumerState<ProviderProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _ibanCtrl = TextEditingController();
  final _tcknCtrl = TextEditingController();
  final _accountNameCtrl = TextEditingController();
  final _districtSearchCtrl = TextEditingController();

  String _selectedCity = 'İstanbul';
  final _districts = <String>{};

  final _selectedCategories = <String>{};
  bool _emergencyService = false;
  double? _emergencyRadius;
  // Focus nodes for keyboard traversal
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _titleFocus = FocusNode();
  final _experienceFocus = FocusNode();
  final _descFocus = FocusNode();

  String? _categoryError;
  String? _cityError;
  String? _districtError;

  @override
  void initState() {
    super.initState();
    _prefillFromAuthSession();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _titleFocus.dispose();
    _experienceFocus.dispose();
    _descFocus.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _titleCtrl.dispose();
    _experienceCtrl.dispose();
    _descCtrl.dispose();
    _districtSearchCtrl.dispose();
    _ibanCtrl.dispose();
    _tcknCtrl.dispose();
    _accountNameCtrl.dispose();
    super.dispose();
  }

  void _prefillFromAuthSession() {
    final draft = ref.read(profileSetupControllerProvider).providerDraft;
    if (draft != null) {
      _nameCtrl.text = draft.fullName;
      _phoneCtrl.text = draft.phone;
      _titleCtrl.text = draft.title;
      _selectedCity = draft.city.isEmpty ? _selectedCity : draft.city;
      if (draft.district.isNotEmpty) _districts.add(draft.district);
      return;
    }

    final customerDraft = ref
        .read(profileSetupControllerProvider)
        .customerDraft;
    if (customerDraft != null) {
      _nameCtrl.text = customerDraft.fullName;
      _phoneCtrl.text = customerDraft.phone;
      return;
    }

    final user = ref.read(authControllerProvider).session?.user;
    if (user == null) return;

    _nameCtrl.text = user.fullName ?? '';
    _phoneCtrl.text = user.phone ?? '';
  }

  void _onNext() {
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final step = ref.read(profileSetupControllerProvider).currentStep;

    if (!_validateStep(step)) {
      _scrollToFirstError();
      return;
    }
    _saveStepToDraft(step);

    if (step == ProfileSetupStep.paymentInfo) {
      _onSubmit();
      return;
    }

    controller.nextStep();
  }

  void _onBack() {
    ref.read(profileSetupControllerProvider.notifier).previousStep();
  }

  void _saveStepToDraft(ProfileSetupStep step) {
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final setupState = ref.read(profileSetupControllerProvider);
    final currentDraft = setupState.providerDraft;
    final customerDraft = setupState.customerDraft;
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      context.go(RoutePaths.login);
      return;
    }
    final userId = session.user.id;
    final draft =
        (currentDraft ??
                ProviderProfileDraft(
                  userId: userId,
                  fullName: '',
                  phone: '',
                  title: '',
                  city: '',
                  district: '',
                  email: customerDraft?.email ?? session.user.email,
                ))
            .copyWith(
              userId: userId,
              fullName: _nameCtrl.text.isNotEmpty
                  ? _nameCtrl.text.trim()
                  : currentDraft?.fullName,
              phone: _phoneCtrl.text.isNotEmpty
                  ? normalizeTurkishMobileNumber(_phoneCtrl.text)
                  : currentDraft?.phone,
              email:
                  currentDraft?.email ??
                  customerDraft?.email ??
                  session.user.email,
              title: _titleCtrl.text.isNotEmpty
                  ? _titleCtrl.text.trim()
                  : currentDraft?.title,
              experienceYears: _experienceCtrl.text.isNotEmpty
                  ? int.tryParse(_experienceCtrl.text.trim()) ?? 0
                  : currentDraft?.experienceYears,
              description: _descCtrl.text.trim().isNotEmpty
                  ? _descCtrl.text.trim()
                  : currentDraft?.description,
              city: _selectedCity.isNotEmpty
                  ? _selectedCity
                  : currentDraft?.city,
              district: _districts.isNotEmpty
                  ? _districts.first
                  : currentDraft?.district,
              workingDistricts: _districts.isNotEmpty
                  ? _districts.toList()
                  : currentDraft?.workingDistricts,
              categoryId: _selectedCategories.isNotEmpty
                  ? _selectedCategories.first
                  : currentDraft?.categoryId,
              emergencyService: _emergencyService,
              emergencyRadius: _emergencyRadius,
              iban: _ibanCtrl.text.trim().isNotEmpty
                  ? _ibanCtrl.text.trim()
                  : currentDraft?.iban,
              tckn: _tcknCtrl.text.trim().isNotEmpty
                  ? _tcknCtrl.text.trim()
                  : currentDraft?.tckn,
              accountHolderName: _accountNameCtrl.text.trim().isNotEmpty
                  ? _accountNameCtrl.text.trim()
                  : currentDraft?.accountHolderName,
            );

    controller.updateProviderDraft(draft);
  }

  bool _validateStep(ProfileSetupStep step) {
    return switch (step) {
      ProfileSetupStep.personalInfo => _validatePersonalInfo(),
      ProfileSetupStep.serviceAreas => _validateServiceAreas(),
      ProfileSetupStep.documents => true,
      ProfileSetupStep.paymentInfo => true,
    };
  }

  bool _validatePersonalInfo() {
    return _formKey.currentState!.validate();
  }

  bool _validateServiceAreas() {
    setState(() {
      _categoryError = _selectedCategories.isEmpty
          ? 'En az bir hizmet alanı seçiniz'
          : null;
      _cityError = _selectedCity.isEmpty ? 'Hizmet şehri seçiniz' : null;
      _districtError = _districts.isEmpty
          ? 'En az bir hizmet ilçesi seçiniz'
          : null;
    });
    return [
      _categoryError,
      _cityError,
      _districtError,
    ].every((error) => error == null);
  }

  String? _validateIdentityOrTaxNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length == 10) return Validators.taxNumber(cleaned);
    if (cleaned.length == 11) return Validators.tckn(cleaned);
    return 'TCKN 11 haneli, vergi numarası 10 haneli olmalıdır';
  }

  void _scrollToFirstError() {
    final context = _formKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.1,
    );
  }

  List<String> _filteredDistricts(List<ServiceRegion> regions) {
    final query = _districtSearchCtrl.text.toLowerCase().trim();
    final districts =
        regions
            .where((region) => region.cityName == _selectedCity)
            .map((region) => region.districtName)
            .toSet()
            .toList()
          ..sort();
    if (query.isEmpty) return districts;
    return districts
        .where((district) => district.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _onSubmit() async {
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final draft = ref.read(profileSetupControllerProvider).providerDraft;
    if (draft == null) return;

    final success = await controller.submitProviderProfile();

    if (!mounted) return;

    final failure = ref.read(profileSetupControllerProvider).failure;
    if (!success && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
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
    final step = ref.watch(profileSetupControllerProvider).currentStep;

    return ProfileSetupShell(
      fallbackRoute: RoutePaths.profileSetup,
      showBackButton: step == ProfileSetupStep.personalInfo,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (step != ProfileSetupStep.personalInfo)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _onBack,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),
              ),
            _buildStepContent(step),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(ProfileSetupStep step) {
    switch (step) {
      case ProfileSetupStep.personalInfo:
        return _buildPersonalInfoStep();
      case ProfileSetupStep.serviceAreas:
        return _buildServiceAreasStep();
      case ProfileSetupStep.documents:
        return _buildDocumentsStep();
      case ProfileSetupStep.paymentInfo:
        return _buildPaymentInfoStep();
    }
  }

  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        const ProfileStepHeader(
          currentStep: 1,
          totalSteps: 4,
          title: 'Temel Bilgiler',
          subtitle:
              'Müşterilerinize güven vermek için profilinizi eksiksiz doldurun.',
          titleSize: 28,
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.camera_alt_outlined,
          title: 'Profil Fotoğrafı',
          children: [
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Icon(
                    Icons.add_a_photo_outlined,
                    size: 28,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Net, aydınlık ve profesyonel bir fotoğraf yükleyin.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Maksimum 5MB (JPG, PNG)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: const Text(
                'Fotoğraf Yükleme Yakında',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.badge_outlined,
          title: 'Kimlik Bilgileri',
          children: [
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Ad Soyad veya Firma Adı',
              controller: _nameCtrl,
              focusNode: _nameFocus,
              hintText: 'Örn: Ahmet Yılmaz veya ABC Tesisat',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: Validators.compose([
                Validators.required,
                Validators.minLength(3, 'Ad soyad'),
              ]),
              onSubmitted: (_) => _phoneFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Telefon',
              controller: _phoneCtrl,
              focusNode: _phoneFocus,
              hintText: '5XX XXX XX XX',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [PhoneFormatter()],
              validator: Validators.compose([
                Validators.required,
                Validators.phone,
              ]),
              onSubmitted: (_) => _titleFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Unvan',
              controller: _titleCtrl,
              focusNode: _titleFocus,
              hintText: 'Örn: Kombi Ustası, Çekici',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: Validators.compose([
                Validators.required,
                Validators.minLength(3, 'Unvan'),
              ]),
              onSubmitted: (_) => _experienceFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Tecrübe (Yıl)',
              controller: _experienceCtrl,
              focusNode: _experienceFocus,
              hintText: 'Örn: 5',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final parsed = int.tryParse(value.trim());
                if (parsed == null) return 'Tecrübe yılı tam sayı olmalıdır';
                if (parsed < 0) return 'Tecrübe yılı negatif olamaz';
                return null;
              },
              onSubmitted: (_) => _descFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Kısa Tanıtım / Açıklama',
              controller: _descCtrl,
              focusNode: _descFocus,
              hintText:
                  'Kendinizden, uzmanlık alanlarınızdan ve sunduğunuz hizmetlerden kısaca bahsedin.',
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value != null && value.trim().length > 500) {
                  return 'Açıklama en fazla 500 karakter olabilir';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xxs),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_descCtrl.text.length} / 500',
                style: TextStyle(
                  fontSize: 12,
                  color: _descCtrl.text.length > 500
                      ? AppColors.error
                      : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildNextButton('Devam Et'),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildServiceAreasStep() {
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        const ProfileStepHeader(
          currentStep: 2,
          totalSteps: 4,
          title: 'Hizmet Alanları\nve Bölge',
          subtitle:
              'Müşterilerin size ulaşabilmesi için uzmanlık alanlarınızı '
              've hizmet verdiğiniz bölgeleri belirleyin.',
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.build_circle_outlined,
          title: 'Hizmet Alanları',
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Birden fazla alan seçebilirsiniz.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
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
                    final isSelected = _selectedCategories.contains(
                      category.id,
                    );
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
                          _categoryError = null;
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
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => const Text(
                'Kategoriler yüklenemedi. Daha sonra tekrar deneyin.',
                style: TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ),
            if (_categoryError != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _categoryError!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.map_outlined,
          title: 'Hizmet Bölgesi',
          children: [
            const SizedBox(height: AppSpacing.md),
            citiesAsync.when(
              data: (cities) {
                if (cities.isEmpty) {
                  return const Text(
                    'Hizmet şehri listesi yüklenemedi.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }
                final cityNames = cities.map((city) => city.name).toSet();
                final selectedCity = cityNames.contains(_selectedCity)
                    ? _selectedCity
                    : cities.first.name;
                if (selectedCity != _selectedCity) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() => _selectedCity = selectedCity);
                  });
                }
                return DropdownButtonFormField<String>(
                  initialValue: selectedCity,
                  decoration: const InputDecoration(
                    labelText: 'Hizmet Şehri',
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
                    if (value != null) {
                      setState(() {
                        _selectedCity = value;
                        _districts.clear();
                        _cityError = null;
                        _districtError = null;
                      });
                    }
                  },
                );
              },
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => const Text(
                'Hizmet şehirleri yüklenemedi. Daha sonra tekrar deneyin.',
                style: TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ),
            if (_cityError != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  _cityError!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Hizmet İlçeleri${_districts.isNotEmpty ? " (${_districts.length})" : ""}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Hizmet verdiğiniz ilçeleri seçin. Birden fazla seçebilirsiniz.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _districtSearchCtrl,
              decoration: InputDecoration(
                hintText: 'İlçe ara...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _districtSearchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _districtSearchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_districts.isNotEmpty) ...[
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: _districts.map((district) {
                  return Chip(
                    label: Text(
                      district,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.surface,
                      ),
                    ),
                    deleteIcon: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.surface,
                    ),
                    onDeleted: () {
                      setState(() {
                        _districts.remove(district);
                        _districtError = null;
                      });
                    },
                    backgroundColor: AppColors.primary,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.xs),
            ],
            serviceRegionsAsync.when(
              data: (regions) {
                final districts = _filteredDistricts(regions);
                if (districts.isEmpty) {
                  return const Text(
                    'Bu şehir için aktif hizmet bölgesi bulunamadı.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }
                return SizedBox(
                  height: 200,
                  child: ListView(
                    children: districts.map((district) {
                      final isSelected = _districts.contains(district);
                      return CheckboxListTile(
                        visualDensity: VisualDensity.compact,
                        title: Text(
                          district,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.text,
                          ),
                        ),
                        value: isSelected,
                        activeColor: AppColors.secondary,
                        onChanged: (selected) {
                          setState(() {
                            if (selected == true) {
                              _districts.add(district);
                            } else {
                              _districts.remove(district);
                            }
                            _districtError = null;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                );
              },
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => const Text(
                'Hizmet bölgeleri yüklenemedi. Daha sonra tekrar deneyin.',
                style: TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ),
            if (_districtError != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  _districtError!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.emergency_outlined,
          title: 'Acil Hizmet Durumu',
          children: [
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _emergencyService
                    ? 'Acil Hizmet Veriyorum'
                    : 'Acil Hizmet Vermiyorum',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              subtitle: const Text(
                'Acil durumlarda 7/24 hizmet veriyor musunuz?',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              value: _emergencyService,
              activeThumbColor: AppColors.secondary,
              onChanged: (value) => setState(() => _emergencyService = value),
            ),
            if (_emergencyService) ...[
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Acil Hizmet Yarıçapı',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                children: [5.0, 10.0, 20.0].map((radius) {
                  final isSelected = _emergencyRadius == radius;
                  return ChoiceChip(
                    label: Text(
                      '$radius km',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.surface : AppColors.text,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(
                        () => _emergencyRadius = selected ? radius : null,
                      );
                    },
                    backgroundColor: AppColors.surfaceVariant,
                    selectedColor: AppColors.secondary,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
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
                child: const Text(
                  'Geri',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _buildNextButton('Devam Et')),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildDocumentsStep() {
    final documentTypesAsync = ref.watch(activeProviderDocumentTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        const ProfileStepHeader(
          currentStep: 3,
          totalSteps: 4,
          title: 'Belge ve Evrak\nYükleme',
          subtitle:
              'Profesyonel hesabınızı doğrulamak için gerekli belgeleri yükleyin.',
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.secondary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Belgelerinizin aslına uygun ve okunabilir olduğundan emin olun. '
                  'Onay süreci genellikle 24 saat sürmektedir.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        documentTypesAsync.when(
          data: (documentTypes) {
            if (documentTypes.isEmpty) {
              return const Text(
                'Belge türleri yüklenemedi.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              );
            }
            return Column(
              children: documentTypes.map((documentType) {
                return _buildDocTile(
                  icon: _documentIcon(documentType.icon),
                  title: documentType.title,
                  subtitle: documentType.description ?? '',
                  status: 'Yakında',
                  isOptional: !documentType.isRequired,
                );
              }).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Belge türleri yüklenemedi. Daha sonra tekrar deneyin.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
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
                child: const Text(
                  'Geri',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _buildNextButton('Devam Et')),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  IconData _documentIcon(String? icon) {
    return switch (icon) {
      'credit_card' => Icons.credit_card_rounded,
      'description' => Icons.description_outlined,
      'workspace_premium' => Icons.workspace_premium_outlined,
      'directions_car' => Icons.directions_car_outlined,
      'shield' => Icons.shield_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
  }

  Widget _buildDocTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    bool isOptional = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 20, color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      if (isOptional) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: const Text(
                            'İsteğe Bağlı',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              constraints: const BoxConstraints(minWidth: 72),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        const ProfileStepHeader(
          currentStep: 4,
          totalSteps: 4,
          title: 'Ödeme ve Banka\nBilgileri',
          subtitle:
              'Bu alanları şimdilik boş bırakabilirsiniz. Doldurursanız '
              'başvurunuzla birlikte güvenli şekilde saklanır.',
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildSectionCard(
          icon: Icons.account_balance_outlined,
          title: 'Banka Hesap Bilgileri',
          children: [
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Hesap Sahibi Adı Soyadı',
              controller: _accountNameCtrl,
              hintText: 'Adınız Soyadınız',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Ödeme bilgileri opsiyoneldir; Iyzico entegrasyonu sırasında '
              'tekrar doğrulanacaktır.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'IBAN Numarası',
              controller: _ibanCtrl,
              hintText: 'TR00 0000 0000 0000 0000 0000 00',
              textCapitalization: TextCapitalization.characters,
              validator: Validators.iban,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'TCKN veya Vergi Numarası',
              controller: _tcknCtrl,
              hintText: '11 Haneli TCKN veya Vergi No',
              keyboardType: TextInputType.number,
              validator: _validateIdentityOrTaxNumber,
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
              const Expanded(
                child: Text(
                  'Ödeme ve alt işletme bilgileri bu başvurudan sonra Iyzico '
                  'tarafında ayrıca doğrulanacaktır.',
                  style: TextStyle(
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
                child: const Text(
                  'Geri',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _buildSubmitButton()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildNextButton(String label) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final isSubmitting = ref.watch(profileSetupControllerProvider).isSubmitting;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : _onNext,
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
        child: isSubmitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.surface,
                ),
              )
            : const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Başvuruyu Gönder',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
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
