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
import '../../domain/corporate_profile_draft.dart';
import '../../domain/profile_draft.dart';
import '../../domain/profile_setup_metadata.dart';
import '../controllers/profile_setup_controller.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import '../widgets/profile_setup_shell.dart';

class CustomerProfileSetupScreen extends ConsumerStatefulWidget {
  const CustomerProfileSetupScreen({super.key});

  @override
  ConsumerState<CustomerProfileSetupScreen> createState() =>
      _CustomerProfileSetupScreenState();
}

class _CustomerProfileSetupScreenState
    extends ConsumerState<CustomerProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _cityFocus = FocusNode();
  final _districtFocus = FocusNode();
  final _addressFocus = FocusNode();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final _selectedCategories = <String>{};

  // --- corporate controllers ---
  final _sectorCtrl = TextEditingController();
  final _authorizedPersonCtrl = TextEditingController();
  final _authorizedTitleCtrl = TextEditingController();
  final _taxOfficeCtrl = TextEditingController();
  final _taxNumberCtrl = TextEditingController();

  final _sectorFocus = FocusNode();
  final _authorizedPersonFocus = FocusNode();
  final _authorizedTitleFocus = FocusNode();
  final _taxOfficeFocus = FocusNode();
  final _taxNumberFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _prefillFromAuthSession();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _cityFocus.dispose();
    _districtFocus.dispose();
    _addressFocus.dispose();
    _sectorFocus.dispose();
    _authorizedPersonFocus.dispose();
    _authorizedTitleFocus.dispose();
    _taxOfficeFocus.dispose();
    _taxNumberFocus.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    _sectorCtrl.dispose();
    _authorizedPersonCtrl.dispose();
    _authorizedTitleCtrl.dispose();
    _taxOfficeCtrl.dispose();
    _taxNumberCtrl.dispose();
    super.dispose();
  }

  void _prefillFromAuthSession() {
    final setupState = ref.read(profileSetupControllerProvider);
    final draft = setupState.customerDraft;
    if (draft != null) {
      _nameCtrl.text = draft.fullName;
      _phoneCtrl.text = draft.phone;
      _emailCtrl.text = draft.email ?? '';
      _cityCtrl.text = draft.city ?? '';
      _districtCtrl.text = draft.district ?? '';
      _addressCtrl.text = draft.address ?? '';
      _selectedCategories
        ..clear()
        ..addAll(draft.preferredCategories);
    } else {
      final user = ref.read(authControllerProvider).session?.user;
      if (user != null) {
        _nameCtrl.text = user.fullName ?? '';
        _phoneCtrl.text = user.phone ?? '';
        _emailCtrl.text = user.email ?? '';
      }
    }

    final corporateDraft = setupState.corporateDraft;
    if (corporateDraft != null) {
      _sectorCtrl.text = corporateDraft.sector ?? '';
      _authorizedPersonCtrl.text =
          corporateDraft.authorizedPersonName ?? '';
      _authorizedTitleCtrl.text =
          corporateDraft.authorizedPersonTitle ?? '';
      _taxOfficeCtrl.text = corporateDraft.taxOffice ?? '';
      _taxNumberCtrl.text = corporateDraft.taxNumber ?? '';
    }
  }

  void _fillTestCorporateData() {
    const testData = {
      'sector': 'İnşaat',
      'authorizedPerson': 'Ahmet Yılmaz',
      'authorizedTitle': 'Genel Müdür',
      'taxOffice': 'Ankara Kurumlar',
      'taxNumber': '7351284960',
    };
    setState(() {
      _sectorCtrl.text = testData['sector']!;
      _authorizedPersonCtrl.text = testData['authorizedPerson']!;
      _authorizedTitleCtrl.text = testData['authorizedTitle']!;
      _taxOfficeCtrl.text = testData['taxOffice']!;
      _taxNumberCtrl.text = testData['taxNumber']!;
    });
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

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) {
      _scrollToFirstError();
      return;
    }

    final authState = ref.read(authControllerProvider);
    final session = authState.session;
    if (session == null) {
      context.go(RoutePaths.login);
      return;
    }
    final userId = session.user.id;

    final setupState = ref.read(profileSetupControllerProvider);
    final isCorporate = setupState.accountType == AccountType.corporate;
    final controller = ref.read(profileSetupControllerProvider.notifier);

    final draft = ProfileDraft(
      userId: userId,
      fullName: _nameCtrl.text.trim(),
      phone: normalizeTurkishMobileNumber(_phoneCtrl.text),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      customerType: isCorporate ? 'corporate' : 'individual',
      role: setupState.selectedRole,
      preferredCategories: _selectedCategories.toList(),
    );

    controller.updateCustomerDraft(draft);

    if (isCorporate) {
      final corporateDraft = CorporateProfileDraft(
        userId: userId,
        companyName: _nameCtrl.text.trim(),
        sector: _sectorCtrl.text.trim().isEmpty
            ? null
            : _sectorCtrl.text.trim(),
        authorizedPersonName: _authorizedPersonCtrl.text.trim().isEmpty
            ? null
            : _authorizedPersonCtrl.text.trim(),
        authorizedPersonTitle: _authorizedTitleCtrl.text.trim().isEmpty
            ? null
            : _authorizedTitleCtrl.text.trim(),
        taxOffice: _taxOfficeCtrl.text.trim().isEmpty
            ? null
            : _taxOfficeCtrl.text.trim(),
        taxNumber: _taxNumberCtrl.text.trim().isEmpty
            ? null
            : _taxNumberCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
      );
      controller.updateCorporateDraft(corporateDraft);
    }

    final success = isCorporate
        ? await controller.submitCorporateProfile()
        : await controller.submitCustomerProfile();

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
      context.go(RoutePaths.home);
    }
  }

  List<String> _customerDistricts(List<ServiceRegion> regions) {
    final selectedCity = _cityCtrl.text.trim();
    if (selectedCity.isEmpty) return const <String>[];
    return (regions
        .where((region) => region.cityName == selectedCity)
        .map((region) => region.districtName)
        .toSet()
        .toList()
      ..sort());
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(profileSetupControllerProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);
    final isCorporate = setupState.accountType == AccountType.corporate;
    final title = isCorporate
        ? 'Kurumsal Profilini Tamamla'
        : 'Profilini Tamamla';
    final subtitle = isCorporate
        ? 'İşletmenizin bilgilerini tamamlayarak teklif almaya başlayın.'
        : 'Size en uygun hizmetleri sunabilmemiz için\nbilgilerinizi tamamlayın.';

    return ProfileSetupShell(
      fallbackRoute: RoutePaths.profileSetup,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSectionCard(
              icon: Icons.person_rounded,
              title: 'Kişisel Bilgiler',
              children: [
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Ad Soyad',
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  hintText: isCorporate
                      ? 'Resmi Şirket Unvanı'
                      : 'Adınız Soyadınız',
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
                  onSubmitted: (_) => _emailFocus.requestFocus(),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'E-posta',
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  hintText: 'ornek@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _cityFocus.requestFocus(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (isCorporate)
              _buildSectionCard(
                icon: Icons.business_rounded,
                title: 'Şirket Bilgileri',
                trailing: TextButton(
                  onPressed: _fillTestCorporateData,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                    foregroundColor: AppColors.secondary,
                  ),
                  child: const Text(
                    'Test verisi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
                children: [
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Sektör',
                    controller: _sectorCtrl,
                    focusNode: _sectorFocus,
                    hintText: 'Örn: İnşaat, Tekstil, Gıda',
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) =>
                        _authorizedPersonFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Yetkili Kişi Ad Soyad',
                    controller: _authorizedPersonCtrl,
                    focusNode: _authorizedPersonFocus,
                    hintText: 'Şirket adına işlem yapacak kişi',
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) =>
                        _authorizedTitleFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Yetkili Kişi Unvanı',
                    controller: _authorizedTitleCtrl,
                    focusNode: _authorizedTitleFocus,
                    hintText: 'Örn: Genel Müdür, Şirket Yetkilisi',
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _taxOfficeFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Vergi Dairesi',
                    controller: _taxOfficeCtrl,
                    focusNode: _taxOfficeFocus,
                    hintText: 'Örn: Ankara Kurumlar',
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) =>
                        _taxNumberFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    label: 'Vergi Numarası',
                    controller: _taxNumberCtrl,
                    focusNode: _taxNumberFocus,
                    hintText: '10 haneli vergi numarası',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _cityFocus.requestFocus(),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            _buildSectionCard(
              icon: Icons.location_on_outlined,
              title: 'Adres & Konum',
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
                    final cityNames = cities.map((city) => city.name).toSet();
                    final selectedCity = cityNames.contains(_cityCtrl.text)
                        ? _cityCtrl.text
                        : null;
                    return DropdownButtonFormField<String>(
                      initialValue: selectedCity,
                      focusNode: _cityFocus,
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
                      validator: Validators.required,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _cityCtrl.text = value;
                          _districtCtrl.clear();
                        });
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(minHeight: 2),
                  error: (_, _) => const Text(
                    'Şehirler yüklenemedi. Daha sonra tekrar deneyin.',
                    style: TextStyle(fontSize: 13, color: AppColors.error),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                serviceRegionsAsync.when(
                  data: (regions) {
                    final districts = _customerDistricts(regions);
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
                      focusNode: _districtFocus,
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
                      validator: Validators.required,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _districtCtrl.text = value);
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(minHeight: 2),
                  error: (_, _) => const Text(
                    'İlçeler yüklenemedi. Daha sonra tekrar deneyin.',
                    style: TextStyle(fontSize: 13, color: AppColors.error),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Açık adres',
                  controller: _addressCtrl,
                  focusNode: _addressFocus,
                  hintText: 'Mahalle, sokak, bina ve daire no...',
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSectionCard(
              icon: Icons.category_rounded,
              title: 'Tercih ettiğiniz hizmet alanları',
              children: [
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'İlgilendiğiniz kategorileri seçerek size özel teklifler alabilirsiniz.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    height: 1.4,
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
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: setupState.isSubmitting ? null : _onSave,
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
                child: setupState.isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : const Text(
                        'Profili Kaydet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: setupState.isSubmitting
                    ? null
                    : () => context.go(RoutePaths.home),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text(
                  'Daha Sonra',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
    Widget? trailing,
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
              ?trailing,
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}
