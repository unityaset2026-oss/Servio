import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/widgets/location_picker_tile.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import 'customer_setup_section_card.dart';

class CustomerSetupLocationStep extends ConsumerStatefulWidget {
  final TextEditingController cityCtrl;
  final TextEditingController districtCtrl;
  final TextEditingController addressCtrl;
  final double? latitude;
  final double? longitude;
  final void Function(LocationResult result) onLocationSelected;
  final FocusNode cityFocus;
  final FocusNode districtFocus;
  final FocusNode addressFocus;

  const CustomerSetupLocationStep({
    super.key,
    required this.cityCtrl,
    required this.districtCtrl,
    required this.addressCtrl,
    this.latitude,
    this.longitude,
    required this.onLocationSelected,
    required this.cityFocus,
    required this.districtFocus,
    required this.addressFocus,
  });

  @override
  ConsumerState<CustomerSetupLocationStep> createState() =>
      _CustomerSetupLocationStepState();
}

class _CustomerSetupLocationStepState
    extends ConsumerState<CustomerSetupLocationStep> {
  bool get _hasLocation =>
      widget.latitude != null &&
      widget.longitude != null &&
      widget.latitude != 0 &&
      widget.longitude != 0;

  @override
  Widget build(BuildContext context) {
    final selected = _hasLocation
        ? LocationResult(
            latitude: widget.latitude!,
            longitude: widget.longitude!,
            city: widget.cityCtrl.text.isNotEmpty ? widget.cityCtrl.text : null,
            district: widget.districtCtrl.text.isNotEmpty
                ? widget.districtCtrl.text
                : null,
            address: widget.addressCtrl.text.isNotEmpty
                ? widget.addressCtrl.text
                : null,
          )
        : null;

    return CustomerSetupSectionCard(
      icon: Icons.location_on_outlined,
      title: context.l10n.addressAndLocation,
      children: [
        const SizedBox(height: AppSpacing.md),
        LocationPickerTile(
          selected: selected,
          required: true,
          onSelected: (result) {
            widget.cityCtrl.text = result.city ?? '';
            widget.districtCtrl.text = result.district ?? '';
            widget.addressCtrl.text = result.address ?? '';
            widget.onLocationSelected(result);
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
