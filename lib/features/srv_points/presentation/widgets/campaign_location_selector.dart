import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../profile/domain/profile_setup_metadata.dart';
import '../../../profile/presentation/controllers/profile_setup_metadata_providers.dart';

class CampaignLocationSelector extends ConsumerWidget {
  const CampaignLocationSelector({
    super.key,
    required this.selectedCity,
    required this.selectedDistricts,
    required this.onCityChanged,
    required this.onDistrictsChanged,
  });

  final String? selectedCity;
  final Set<String> selectedDistricts;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<Set<String>> onDistrictsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final regionsAsync = ref.watch(activeServiceRegionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        citiesAsync.when(
          data: (cities) {
            final cityNames = cities.map((city) => city.name).toSet();
            final value = cityNames.contains(selectedCity)
                ? selectedCity
                : null;

            return DropdownButtonFormField<String>(
              initialValue: value,
              decoration: _inputDecoration('Şehir'),
              items: cities
                  .map(
                    (city) => DropdownMenuItem(
                      value: city.name,
                      child: Text(city.name),
                    ),
                  )
                  .toList(),
              onChanged: (city) {
                onCityChanged(city);
                onDistrictsChanged(<String>{});
              },
              hint: const Text('Şehir seçin'),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Şehirler yüklenemedi.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        regionsAsync.when(
          data: (regions) => _DistrictSelector(
            selectedCity: selectedCity,
            regions: regions,
            selectedDistricts: selectedDistricts,
            onChanged: onDistrictsChanged,
          ),
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Hizmet bölgeleri yüklenemedi.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.md),
    );
  }
}

class _DistrictSelector extends StatelessWidget {
  const _DistrictSelector({
    required this.selectedCity,
    required this.regions,
    required this.selectedDistricts,
    required this.onChanged,
  });

  final String? selectedCity;
  final List<ServiceRegion> regions;
  final Set<String> selectedDistricts;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    if (selectedCity == null || selectedCity!.trim().isEmpty) {
      return const Text(
        'Hizmet bölgelerini seçmek için önce şehir seçin.',
        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      );
    }

    final districts =
        regions
            .where((region) => region.cityName == selectedCity)
            .map((region) => region.districtName)
            .toSet()
            .toList()
          ..sort();

    if (districts.isEmpty) {
      return const Text(
        'Bu şehir için hizmet bölgesi bulunamadı.',
        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hizmet Bölgeleri${selectedDistricts.isNotEmpty ? " (${selectedDistricts.length})" : ""}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: districts.map((district) {
            final selected = selectedDistricts.contains(district);
            return FilterChip(
              label: Text(district),
              selected: selected,
              onSelected: (value) {
                final next = {...selectedDistricts};
                if (value) {
                  next.add(district);
                } else {
                  next.remove(district);
                }
                onChanged(next);
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.12),
              checkmarkColor: AppColors.primary,
              side: BorderSide(
                color: selected
                    ? AppColors.primary
                    : AppColors.border.withValues(alpha: 0.7),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
