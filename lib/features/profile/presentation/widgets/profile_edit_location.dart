import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/profile_setup_metadata.dart';
import 'profile_edit_section_card.dart';

class ProfileEditLocation extends StatelessWidget {
  const ProfileEditLocation({
    super.key,
    required this.cityController,
    required this.districtController,
    required this.addressController,
    required this.citiesAsync,
    required this.serviceRegionsAsync,
    required this.onCityChanged,
    required this.onDistrictChanged,
    required this.districtOptions,
  });

  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController addressController;
  final AsyncValue<List<ServiceCity>> citiesAsync;
  final AsyncValue<List<ServiceRegion>> serviceRegionsAsync;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<String?> onDistrictChanged;
  final List<String> Function(List<ServiceRegion>) districtOptions;

  @override
  Widget build(BuildContext context) {
    return ProfileEditSectionCard(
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
            final cityNames = cities.map((city) => city.name).toSet();
            final selectedCity = cityNames.contains(cityController.text)
                ? cityController.text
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
              onChanged: onCityChanged,
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Şehirler yüklenemedi.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        serviceRegionsAsync.when(
          data: (regions) {
            final districts = districtOptions(regions);
            if (districts.isEmpty) {
              return const Text(
                'Seçili şehir için aktif ilçe bulunamadı.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              );
            }
            final selectedDistrict = districts.contains(districtController.text)
                ? districtController.text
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
              onChanged: onDistrictChanged,
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'İlçeler yüklenemedi.',
            style: TextStyle(fontSize: 13, color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AuthTextField(
          label: 'Açık adres',
          controller: addressController,
          hintText: 'Mahalle, sokak, bina ve daire no...',
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
        ),
      ],
    );
  }
}
