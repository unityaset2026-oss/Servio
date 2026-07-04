import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/widgets/location_picker_tile.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import '../controllers/emergency_request_controller.dart';

class EmergencyLocationPicker extends ConsumerWidget {
  const EmergencyLocationPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(emergencyRequestControllerProvider);

    final selected = (state.latitude != null && state.longitude != null)
        ? LocationResult(
            latitude: state.latitude!,
            longitude: state.longitude!,
            city: state.city,
            district: state.district,
            address: state.address,
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationPickerTile(
          selected: selected,
          required: true,
          pickerRoute: RoutePaths.emergencyLocationPicker,
          onSelected: (result) {
            ref
                .read(emergencyRequestControllerProvider.notifier)
                .setLocation(
                  latitude: result.latitude,
                  longitude: result.longitude,
                  city: result.city,
                  district: result.district,
                  address: result.address,
                );
          },
        ),
        if (state.locatingCurrentLocation) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                context.l10n.gpsFetching,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
        if (state.locationErrorMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            state.locationErrorMessage!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.sm),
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
