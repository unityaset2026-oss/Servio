import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/widgets/location_picker_tile.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import '../controllers/job_create_controller.dart';

class JobLocationForm extends ConsumerWidget {
  const JobLocationForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(jobCreateControllerProvider.select((s) => s.draft));

    LocationResult? selected;
    if (draft != null &&
        draft.latitude != null &&
        draft.longitude != null) {
      selected = LocationResult(
        latitude: draft.latitude!,
        longitude: draft.longitude!,
        city: draft.city,
        district: draft.district,
        address: draft.address,
      );
    }

    return _buildSectionCard(
      icon: Icons.location_on_outlined,
      title: context.l10n.locationInfoStep,
      children: [
        LocationPickerTile(
          selected: selected,
          required: true,
          onSelected: (result) {
            ref
                .read(jobCreateControllerProvider.notifier)
                .updateDraft(
                  (d) => d.copyWith(
                    latitude: result.latitude,
                    longitude: result.longitude,
                    city: result.city,
                    district: result.district,
                    address: result.address,
                  ),
                );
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
        ] else ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.dragMapToSetLocation,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
            ),
          ),
        ],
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
