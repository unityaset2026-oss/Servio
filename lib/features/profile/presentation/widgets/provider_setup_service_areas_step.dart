import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/profile_setup_metadata.dart';
import '../../domain/provider_profile_draft.dart';
import '../controllers/profile_setup_controller.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import 'profile_step_header.dart';
import 'provider_setup_category_grid.dart';
import 'provider_setup_helpers.dart';

class ProviderSetupServiceAreasStep extends ConsumerStatefulWidget {
  const ProviderSetupServiceAreasStep({super.key});

  @override
  ConsumerState<ProviderSetupServiceAreasStep> createState() =>
      _ProviderSetupServiceAreasStepState();
}

class _ProviderSetupServiceAreasStepState
    extends ConsumerState<ProviderSetupServiceAreasStep> {
  String _selectedCity = 'İstanbul';
  final _districts = <String>{};
  final _selectedCategories = <String>{};
  bool _emergencyService = false;
  double? _emergencyRadius;
  final _districtSearchCtrl = TextEditingController();

  String? _categoryError;
  String? _cityError;
  String? _districtError;

  @override
  void initState() {
    super.initState();
    _prefillFromDraft();
  }

  @override
  void dispose() {
    _districtSearchCtrl.dispose();
    super.dispose();
  }

  void _prefillFromDraft() {
    final setupState = ref.read(profileSetupControllerProvider);
    final draft = setupState.providerDraft;
    if (draft != null) {
      _selectedCity = draft.city.isEmpty ? _selectedCity : draft.city;
      if (draft.district.isNotEmpty) _districts.add(draft.district);
      if (draft.workingDistricts.isNotEmpty) {
        _districts.addAll(draft.workingDistricts);
      }
      if (draft.categoryId != null) _selectedCategories.add(draft.categoryId!);
      _emergencyService = draft.emergencyService;
      _emergencyRadius = draft.emergencyRadius;
    }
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

  void _onNext() {
    if (!_validateServiceAreas()) {
      return;
    }

    final controller = ref.read(profileSetupControllerProvider.notifier);
    final setupState = ref.read(profileSetupControllerProvider);
    final currentDraft = setupState.providerDraft;
    final customerDraft = setupState.customerDraft;
    final session = ref.read(authControllerProvider).session;

    if (session == null) return;
    final userId = session.user.id;

    final draft = (currentDraft ??
            ProviderProfileDraft(
              userId: userId,
              fullName: '',
              phone: '',
              title: '',
              city: '',
              district: '',
              email: customerDraft?.email ?? session.user.email ?? '',
            ))
        .copyWith(
      city: _selectedCity.isNotEmpty ? _selectedCity : currentDraft?.city,
      district:
          _districts.isNotEmpty ? _districts.first : currentDraft?.district,
      workingDistricts:
          _districts.isNotEmpty ? _districts.toList() : currentDraft?.workingDistricts,
      categoryId: _selectedCategories.isNotEmpty
          ? _selectedCategories.first
          : currentDraft?.categoryId,
      emergencyService: _emergencyService,
      emergencyRadius: _emergencyRadius,
    );

    controller.updateProviderDraft(draft);
    controller.nextStep();
  }

  void _onBack() {
    ref.read(profileSetupControllerProvider.notifier).previousStep();
  }

  List<String> _filteredDistricts(List<ServiceRegion> regions) {
    final query = _districtSearchCtrl.text.toLowerCase().trim();
    final districts = regions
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

  @override
  Widget build(BuildContext context) {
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
        ProviderSetupSectionCard(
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
            ProviderSetupCategoryGrid(
              selectedCategories: _selectedCategories,
              categoryError: _categoryError,
              onChanged: () => setState(() => _categoryError = null),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProviderSetupSectionCard(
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
        ProviderSetupSectionCard(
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
            Expanded(
              child: ProviderSetupNextButton(
                label: 'Devam Et',
                onPressed: _onNext,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
