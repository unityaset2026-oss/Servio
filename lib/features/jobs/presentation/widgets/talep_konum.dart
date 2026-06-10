import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../profile/presentation/controllers/profile_setup_metadata_providers.dart';
import '../controllers/talep_olusturma_controller.dart';

class TalepKonum extends ConsumerStatefulWidget {
  const TalepKonum({super.key});

  @override
  ConsumerState<TalepKonum> createState() => _TalepKonumState();
}

class _TalepKonumState extends ConsumerState<TalepKonum> {
  final _addressCtrl = TextEditingController();
  String? _selectedCity;
  String? _selectedDistrict;

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(
      talepOlusturmaControllerProvider.select((s) => s.draft),
    );

    // Initialize from draft
    if (_selectedCity == null && draft?.city != null) {
      _selectedCity = draft!.city;
    }
    if (_selectedDistrict == null && draft?.district != null) {
      _selectedDistrict = draft!.district;
    }
    if (_addressCtrl.text.isEmpty && draft?.address != null) {
      _addressCtrl.text = draft!.address!;
    }

    final citiesAsync = ref.watch(activeServiceCitiesProvider);
    final regionsAsync = ref.watch(activeServiceRegionsProvider);

    return _buildSectionCard(
      icon: Icons.location_on_outlined,
      title: 'Konum Bilgisi',
      children: [
        citiesAsync.when(
          data: (cities) {
            return DropdownButtonFormField<String>(
              initialValue: _selectedCity,
              decoration: const InputDecoration(
                labelText: 'Şehir',
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
              items:
                  cities.map((city) {
                    return DropdownMenuItem(
                      value: city.name,
                      child: Text(city.name),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCity = value;
                  _selectedDistrict = null;
                });
                _updateDraft();
              },
              validator: Validators.compose([Validators.required]),
            );
          },
          loading:
              () => const LinearProgressIndicator(minHeight: 2),
          error:
              (_, __) => const Text(
                'Şehirler yüklenemedi.',
                style: TextStyle(color: AppColors.error),
              ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_selectedCity != null)
          regionsAsync.when(
            data: (regions) {
              final districtOptions =
                  regions
                      .where(
                        (r) => r.cityName == _selectedCity,
                      )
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
                    initialValue: _selectedDistrict,
                    decoration: const InputDecoration(
                      labelText: 'İlçe',
                      prefixIcon: Icon(Icons.map_outlined),
                    ),
                    items:
                        districtOptions.map((district) {
                          return DropdownMenuItem(
                            value: district,
                            child: Text(district),
                          );
                        }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedDistrict = value);
                      _updateDraft();
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              );
            },
            loading:
                () => const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        AuthTextField(
          label: 'Adres',
          controller: _addressCtrl,
          hintText: 'Sokak, cadde, bina no, daire no...',
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3,
          onChanged: (_) => _updateDraft(),
        ),
      ],
    );
  }

  void _updateDraft() {
    final notifier = ref.read(
      talepOlusturmaControllerProvider.notifier,
    );
    notifier.updateDraft(
      (d) => d.copyWith(
        city: _selectedCity,
        district: _selectedDistrict,
        address: _addressCtrl.text.isEmpty ? null : _addressCtrl.text,
        clearCity: _selectedCity == null,
        clearDistrict: _selectedDistrict == null,
        clearAddress: _addressCtrl.text.isEmpty,
      ),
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
