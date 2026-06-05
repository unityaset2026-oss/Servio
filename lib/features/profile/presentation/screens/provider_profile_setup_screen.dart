import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';

import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/profile_setup_step.dart';
import '../../domain/provider_profile_draft.dart';
import '../controllers/profile_setup_controller.dart';
import '../widgets/profile_setup_shell.dart';
import '../widgets/profile_step_header.dart';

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
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();

  final _districts = <String>{};

  final _ibanCtrl = TextEditingController();
  final _tcknCtrl = TextEditingController();
  final _accountNameCtrl = TextEditingController();

  final _categories = [
    'Ev Bakımı',
    'Araç Servisi',
    'Tesisat',
    'Elektronik',
    'Endüstriyel Bakım',
  ];
  final _selectedCategories = <String>{};
  bool _emergencyService = false;
  double? _emergencyRadius;
  String? _nameError;
  String? _phoneError;
  String? _titleError;
  String? _experienceError;
  String? _descriptionError;
  String? _categoryError;
  String? _cityError;
  String? _districtError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _titleCtrl.dispose();
    _experienceCtrl.dispose();
    _descCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _ibanCtrl.dispose();
    _tcknCtrl.dispose();
    _accountNameCtrl.dispose();
    super.dispose();
  }

  void _onNext() {
    if (ref.read(authControllerProvider).session == null) {
      context.go(RoutePaths.welcome);
      return;
    }

    final controller = ref.read(profileSetupControllerProvider.notifier);
    final step = ref.read(profileSetupControllerProvider).currentStep;

    if (!_validateStep(step)) return;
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
    final currentDraft = ref.read(profileSetupControllerProvider).providerDraft;
    final userId = ref.read(authControllerProvider).session?.user.id;
    if (userId == null) {
      context.go(RoutePaths.welcome);
      return;
    }
    _syncDistrictsFromText();

    final draft =
        (currentDraft ??
                ProviderProfileDraft(
                  userId: userId,
                  fullName: '',
                  phone: '',
                  title: '',
                  city: '',
                  district: '',
                ))
            .copyWith(
              userId: userId,
              fullName: _nameCtrl.text.isNotEmpty
                  ? _nameCtrl.text.trim()
                  : currentDraft?.fullName,
              phone: _phoneCtrl.text.isNotEmpty
                  ? _phoneCtrl.text.trim()
                  : currentDraft?.phone,
              title: _titleCtrl.text.isNotEmpty
                  ? _titleCtrl.text.trim()
                  : currentDraft?.title,
              experienceYears: _experienceCtrl.text.isNotEmpty
                  ? int.tryParse(_experienceCtrl.text.trim()) ?? 0
                  : currentDraft?.experienceYears,
              description: _descCtrl.text.trim().isNotEmpty
                  ? _descCtrl.text.trim()
                  : currentDraft?.description,
              city: _cityCtrl.text.trim().isNotEmpty
                  ? _cityCtrl.text.trim()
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
    setState(() {
      _nameError =
          Validators.required(_nameCtrl.text, 'Ad soyad') ??
          Validators.minLength(3, 'Ad soyad')(_nameCtrl.text);
      _phoneError =
          Validators.required(_phoneCtrl.text, 'Telefon') ??
          Validators.phone(_phoneCtrl.text);
      _titleError =
          Validators.required(_titleCtrl.text, 'Unvan') ??
          Validators.minLength(3, 'Unvan')(_titleCtrl.text);
      _experienceError = _validateExperience(_experienceCtrl.text);
      _descriptionError = _descCtrl.text.trim().length > 500
          ? 'Açıklama en fazla 500 karakter olabilir'
          : null;
    });
    return [
      _nameError,
      _phoneError,
      _titleError,
      _experienceError,
      _descriptionError,
    ].every((error) => error == null);
  }

  bool _validateServiceAreas() {
    _syncDistrictsFromText();
    setState(() {
      _categoryError = _selectedCategories.isEmpty
          ? 'En az bir hizmet alanı seçiniz'
          : null;
      _cityError = Validators.required(_cityCtrl.text, 'Hizmet şehri');
      _districtError = _districts.isEmpty
          ? 'En az bir hizmet ilçesi giriniz'
          : null;
    });
    return [
      _categoryError,
      _cityError,
      _districtError,
    ].every((error) => error == null);
  }

  String? _validateExperience(String value) {
    if (value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    if (parsed == null) return 'Tecrübe yılı tam sayı olmalıdır';
    if (parsed < 0) return 'Tecrübe yılı negatif olamaz';
    return null;
  }

  void _syncDistrictsFromText() {
    final values = _districtCtrl.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty);
    _districts
      ..clear()
      ..addAll(values);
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
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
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
              hintText: 'Örn: Ahmet Yılmaz veya ABC Tesisat',
              textCapitalization: TextCapitalization.words,
              errorText: _nameError,
              onChanged: (_) => setState(() => _nameError = null),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Telefon',
              controller: _phoneCtrl,
              hintText: '5XX XXX XX XX',
              keyboardType: TextInputType.phone,
              errorText: _phoneError,
              onChanged: (_) => setState(() => _phoneError = null),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Unvan',
              controller: _titleCtrl,
              hintText: 'Örn: Kombi Ustası, Çekici',
              textCapitalization: TextCapitalization.words,
              errorText: _titleError,
              onChanged: (_) => setState(() => _titleError = null),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Tecrübe (Yıl)',
              controller: _experienceCtrl,
              hintText: 'Örn: 5',
              keyboardType: TextInputType.number,
              errorText: _experienceError,
              onChanged: (_) => setState(() => _experienceError = null),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Kısa Tanıtım / Açıklama',
              controller: _descCtrl,
              hintText:
                  'Kendinizden, uzmanlık alanlarınızdan ve sunduğunuz hizmetlerden kısaca bahsedin.',
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              errorText: _descriptionError,
              onChanged: (_) => setState(() => _descriptionError = null),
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
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _categories.map((category) {
                final isSelected = _selectedCategories.contains(category);
                return FilterChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.surface : AppColors.text,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedCategories.add(category);
                      } else {
                        _selectedCategories.remove(category);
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
            AuthTextField(
              label: 'Hizmet Şehri',
              hintText: 'Şehir Seçin',
              controller: _cityCtrl,
              textCapitalization: TextCapitalization.words,
              errorText: _cityError,
              onChanged: (_) => setState(() => _cityError = null),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Hizmet İlçeleri',
              hintText: 'Kadıköy, Üsküdar, Beşiktaş',
              controller: _districtCtrl,
              textCapitalization: TextCapitalization.words,
              errorText: _districtError,
              onChanged: (_) => setState(() => _districtError = null),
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
        _buildDocTile(
          icon: Icons.credit_card_rounded,
          title: 'Kimlik / Yetkili Belgesi',
          subtitle: 'Kimlik kartınızın ön ve arka yüzü',
          status: 'Yakında',
        ),
        _buildDocTile(
          icon: Icons.description_outlined,
          title: 'Vergi Levhası',
          subtitle: 'Güncel vergi levhası kopyası',
          status: 'Yakında',
        ),
        _buildDocTile(
          icon: Icons.workspace_premium_outlined,
          title: 'Mesleki Belge',
          subtitle: 'Ustalık veya yeterlilik belgesi',
          status: 'Yakında',
        ),
        _buildDocTile(
          icon: Icons.directions_car_outlined,
          title: 'Araç Ruhsatı',
          subtitle: 'Araç hizmetleri için gerekli',
          status: 'Yakında',
          isOptional: true,
        ),
        _buildDocTile(
          icon: Icons.shield_outlined,
          title: 'Sigorta Poliçesi',
          subtitle: 'Mesleki sorumluluk sigortası',
          status: 'Yakında',
          isOptional: true,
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
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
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
              'Hizmet bedellerinizin sorunsuz yatırılması için bilgilerinizi '
              'eksiksiz girin.',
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
              enabled: false,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Ödeme bilgileri Iyzico entegrasyonu sırasında ayrıca alınacaktır.',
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
              enabled: false,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'TCKN veya Vergi Numarası',
              controller: _tcknCtrl,
              hintText: '11 Haneli TCKN veya Vergi No',
              keyboardType: TextInputType.number,
              enabled: false,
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
                  'Ödeme ve alt işletme bilgileri bu başvurudan sonra ayrı '
                  'bir doğrulama adımında tamamlanacaktır.',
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
            : const Text(
                'Başvuruyu Gönder',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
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
