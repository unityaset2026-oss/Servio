import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/profile_setup_metadata.dart';
import '../controllers/profile_setup_metadata_providers.dart';
import 'customer_setup_section_card.dart';

class CustomerSetupLocationStep extends ConsumerStatefulWidget {
  final TextEditingController cityCtrl;
  final TextEditingController districtCtrl;
  final TextEditingController addressCtrl;
  final FocusNode cityFocus;
  final FocusNode districtFocus;
  final FocusNode addressFocus;

  const CustomerSetupLocationStep({
    super.key,
    required this.cityCtrl,
    required this.districtCtrl,
    required this.addressCtrl,
    required this.cityFocus,
    required this.districtFocus,
    required this.addressFocus,
  });

  @override
  ConsumerState<CustomerSetupLocationStep> createState() =>
      _CustomerSetupLocationStepState();
}

class _CustomerSetupLocationStepState extends ConsumerState<CustomerSetupLocationStep> {
  List<String> _customerDistricts(List<ServiceRegion> regions) {
    final selectedCity = widget.cityCtrl.text.trim();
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
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final serviceRegionsAsync = ref.watch(activeServiceRegionsProvider);

    return CustomerSetupSectionCard(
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
            final selectedCity = cityNames.contains(widget.cityCtrl.text)
                ? widget.cityCtrl.text
                : null;
            return DropdownButtonFormField<String>(
              initialValue: selectedCity,
              focusNode: widget.cityFocus,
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
                  widget.cityCtrl.text = value;
                  widget.districtCtrl.clear();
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
            final selectedDistrict = districts.contains(widget.districtCtrl.text)
                ? widget.districtCtrl.text
                : null;
            return DropdownButtonFormField<String>(
              initialValue: selectedDistrict,
              focusNode: widget.districtFocus,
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
                setState(() => widget.districtCtrl.text = value);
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
          controller: widget.addressCtrl,
          focusNode: widget.addressFocus,
          hintText: 'Mahalle, sokak, bina ve daire no...',
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
        ),
      ],
    );
  }
}
