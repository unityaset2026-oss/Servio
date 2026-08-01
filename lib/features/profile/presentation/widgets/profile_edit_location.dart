import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/widgets/location_picker_tile.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import 'profile_edit_section_card.dart';

class ProfileEditLocation extends StatelessWidget {
  const ProfileEditLocation({
    super.key,
    required this.cityController,
    required this.districtController,
    required this.addressController,
    this.latitude,
    this.longitude,
    required this.onLocationSelected,
  });

  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController addressController;
  final double? latitude;
  final double? longitude;
  final void Function(LocationResult result) onLocationSelected;

  bool get _hasLocation =>
      latitude != null && longitude != null &&
      latitude != 0 && longitude != 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = _hasLocation
        ? LocationResult(
            latitude: latitude!,
            longitude: longitude!,
            city: cityController.text.isNotEmpty ? cityController.text : null,
            district: districtController.text.isNotEmpty
                ? districtController.text
                : null,
            address: addressController.text.isNotEmpty
                ? addressController.text
                : null,
          )
        : null;

    return ProfileEditSectionCard(
      icon: Icons.location_on_outlined,
      title: l10n.profileEditAddress,
      children: [
        const SizedBox(height: AppSpacing.md),
        LocationPickerTile(
          selected: selected,
          onSelected: (result) {
            cityController.text = result.city ?? '';
            districtController.text = result.district ?? '';
            addressController.text = result.address ?? '';
            onLocationSelected(result);
          },
        ),
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: StaticMapPreview(
              latitude: selected.latitude,
              longitude: selected.longitude,
              height: 140,
              city: selected.city,
              district: selected.district,
              address: selected.address,
            ),
          ),
        ],
      ],
    );
  }
}
