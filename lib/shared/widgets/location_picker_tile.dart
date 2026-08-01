import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_paths.dart';
import '../../core/localization/l10n_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../domain/location_result.dart';

class LocationPickerTile extends StatelessWidget {
  const LocationPickerTile({
    super.key,
    this.selected,
    this.onSelected,
    this.required = false,
    this.pickerRoute,
  });

  final LocationResult? selected;
  final void Function(LocationResult result)? onSelected;
  final bool required;
  final String? pickerRoute;

  bool get _hasLocation =>
      selected != null && selected!.latitude != 0 && selected!.longitude != 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        _hasLocation ? Icons.location_on_rounded : Icons.location_off_rounded,
        color: _hasLocation ? AppColors.tertiary : AppColors.textMuted,
      ),
      title: Text(
        _hasLocation
            ? (selected!.fullAddress.isNotEmpty
                  ? selected!.fullAddress
                  : l10n.locationSelected)
            : (required ? l10n.selectLocationRequired : l10n.selectLocation),
        style: theme.textTheme.bodyLarge?.copyWith(
          color: _hasLocation ? AppColors.tertiary : AppColors.text,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        _hasLocation ? l10n.tapToChangeLocation : l10n.selectLocationFromMap,
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: _hasLocation ? AppColors.tertiary : AppColors.border,
        ),
      ),
      onTap: () async {
        final route = pickerRoute ?? RoutePaths.locationPicker;
        final result = await context.push<LocationResult>(
          route,
          extra: _hasLocation
              ? (selected!.latitude, selected!.longitude)
              : null,
        );
        if (result != null) {
          onSelected?.call(result);
        }
      },
    );
  }
}
