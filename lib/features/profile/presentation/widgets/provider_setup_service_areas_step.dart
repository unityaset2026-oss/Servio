import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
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
  bool _submitted = false;

  String? _categoryError(BuildContext context) =>
      _submitted && _selectedCategories.isEmpty
      ? context.l10n.serviceAreaRequired
      : null;
  String? _cityError(BuildContext context) =>
      _submitted && _selectedCity.isEmpty
      ? context.l10n.serviceCityRequired
      : null;
  String? _districtError(BuildContext context) =>
      _submitted && _districts.isEmpty
      ? context.l10n.serviceDistrictRequired
      : null;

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

  void _onNext() async {
    setState(() => _submitted = true);

    if (_categoryError(context) != null ||
        _cityError(context) != null ||
        _districtError(context) != null) {
      return;
    }

    final controller = ref.read(profileSetupControllerProvider.notifier);
    final setupState = ref.read(profileSetupControllerProvider);
    final currentDraft = setupState.providerDraft;
    final customerDraft = setupState.customerDraft;
    final session = ref.read(authControllerProvider).session;

    if (session == null) return;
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
                  email: customerDraft?.email ?? session.user.email ?? '',
                ))
            .copyWith(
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
            );

    controller.updateProviderDraft(draft);
    await controller.nextStep();
  }

  void _onBack() {
    ref.read(profileSetupControllerProvider.notifier).previousStep();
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

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);
    final l10n = context.l10n;
    final categoryError = _categoryError(context);
    final cityError = _cityError(context);
    final districtError = _districtError(context);

    // Listen for cities loading to correct invalid city selection.
    ref.listen(activeServiceCitiesProvider, (prev, next) {
      next.whenOrNull(
        data: (cities) {
          if (cities.isEmpty) return;
          final cityNames = cities.map((city) => city.name).toSet();
          if (!cityNames.contains(_selectedCity)) {
            setState(() => _selectedCity = cities.first.name);
          }
        },
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        ProfileStepHeader(
          currentStep: 2,
          totalSteps: 4,
          title: l10n.serviceAreasAndRegion,
          subtitle: l10n.providerServiceAreasSubtitle,
        ),
        const SizedBox(height: AppSpacing.lg),
        ProviderSetupSectionCard(
          icon: Icons.build_circle_outlined,
          title: l10n.serviceAreas,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.multipleSelectionHint,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ProviderSetupCategoryGrid(
              selectedCategories: _selectedCategories,
              categoryError: categoryError,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ProviderSetupSectionCard(
          icon: Icons.map_outlined,
          title: l10n.serviceRegion,
          children: [
            const SizedBox(height: AppSpacing.md),
            citiesAsync.when(
              data: (cities) {
                if (cities.isEmpty) {
                  return Text(
                    l10n.serviceCityLoadFailed,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }
                return DropdownButtonFormField<String>(
                  initialValue: _selectedCity,
                  decoration: InputDecoration(
                    labelText: l10n.serviceCity,
                    border: const OutlineInputBorder(),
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
                      });
                    }
                  },
                );
              },
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => Text(
                l10n.serviceCitiesLoadFailed,
                style: const TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ),
            if (cityError != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  cityError,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              _districts.isNotEmpty
                  ? l10n.serviceDistrictsWithCount(_districts.length)
                  : l10n.serviceDistricts,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.serviceDistrictsDescription,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _districtSearchCtrl,
              decoration: InputDecoration(
                hintText: l10n.searchDistrictHint,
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
                  return Text(
                    l10n.noActiveServiceRegionForCity,
                    style: const TextStyle(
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
              error: (_, _) => Text(
                l10n.serviceRegionsLoadFailed,
                style: const TextStyle(fontSize: 13, color: AppColors.error),
              ),
            ),
            if (districtError != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  districtError,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),
        ProviderSetupSectionCard(
          icon: Icons.emergency_outlined,
          title: l10n.emergencyServiceStatus,
          children: [
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _emergencyService
                    ? l10n.emergencyServiceEnabled
                    : l10n.emergencyServiceDisabled,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              subtitle: Text(
                l10n.emergencyServiceQuestion,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              value: _emergencyService,
              activeThumbColor: AppColors.secondary,
              onChanged: (value) => setState(() => _emergencyService = value),
            ),
            if (_emergencyService) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.emergencyServiceRadius,
                style: const TextStyle(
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
                child: Text(
                  l10n.backAction,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ProviderSetupNextButton(
                label: l10n.continueAction,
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
