import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../profile/presentation/controllers/profile_setup_metadata_providers.dart';
import '../controllers/job_create_controller.dart';

class JobLocationForm extends ConsumerStatefulWidget {
  const JobLocationForm({super.key});

  @override
  ConsumerState<JobLocationForm> createState() => _JobLocationFormState();
}

class _JobLocationFormState extends ConsumerState<JobLocationForm> {
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(jobCreateControllerProvider.select((s) => s.draft));
    if (draft != null) {
      _addressCtrl.text = draft.address ?? '';
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final regionsAsync = ref.watch(activeServiceRegionsProvider);
    final draft = ref.watch(jobCreateControllerProvider.select((s) => s.draft));
    final selectedCity = draft?.city;
    final selectedDistrict = draft?.district;

    return _buildSectionCard(
      icon: Icons.location_on_outlined,
      title: 'Konum Bilgisi',
      children: [
        citiesAsync.when(
          data: (cities) {
            return DropdownButtonFormField<String>(
              key: ValueKey('city_$selectedCity'),
              initialValue: selectedCity,
              decoration: const InputDecoration(
                labelText: 'Şehir',
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
              items: cities.map((city) {
                return DropdownMenuItem(
                  value: city.name,
                  child: Text(city.name),
                );
              }).toList(),
              onChanged: (value) {
                ref
                    .read(jobCreateControllerProvider.notifier)
                    .updateDraft(
                      (d) => d.copyWith(
                        city: value,
                        district: null,
                        clearDistrict: true,
                      ),
                    );
              },
              validator: Validators.compose([Validators.required]),
            );
          },
          loading: () => const LinearProgressIndicator(minHeight: 2),
          error: (_, _) => const Text(
            'Şehirler yüklenemedi.',
            style: TextStyle(color: AppColors.error),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (selectedCity != null)
          regionsAsync.when(
            data: (regions) {
              final districtOptions =
                  regions
                      .where((r) => r.cityName == selectedCity)
                      .map((r) => r.districtName)
                      .toSet()
                      .toList()
                    ..sort();
              if (districtOptions.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('district_${selectedCity}_$selectedDistrict'),
                    initialValue: selectedDistrict,
                    decoration: const InputDecoration(
                      labelText: 'İlçe',
                      prefixIcon: Icon(Icons.map_outlined),
                    ),
                    items: districtOptions.map((district) {
                      return DropdownMenuItem(
                        value: district,
                        child: Text(district),
                      );
                    }).toList(),
                    onChanged: (value) {
                      ref
                          .read(jobCreateControllerProvider.notifier)
                          .updateDraft((d) => d.copyWith(district: value));
                    },
                    validator: Validators.compose([Validators.required]),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: LinearProgressIndicator(minHeight: 2),
            ),
            error: (_, _) => const SizedBox.shrink(),
          ),
        AuthTextField(
          label: 'Adres',
          controller: _addressCtrl,
          hintText: 'Sokak, cadde, bina no, daire no...',
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3,
          validator: Validators.compose([
            Validators.required,
            Validators.minLength(5, 'Adres'),
          ]),
          onChanged: (value) {
            ref
                .read(jobCreateControllerProvider.notifier)
                .updateDraft(
                  (d) => d.copyWith(
                    address: value.isEmpty ? null : value,
                    clearAddress: value.isEmpty,
                  ),
                );
          },
        ),
      ],
    );
  }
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
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}
