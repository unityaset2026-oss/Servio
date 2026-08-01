import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/phone_call_tile.dart';

class PublicProviderInfo extends StatelessWidget {
  const PublicProviderInfo({
    super.key,
    this.categoryName,
    this.phone,
    required this.experienceYears,
    this.city,
    this.district,
    required this.workingDistricts,
    required this.emergencyService,
    required this.emergencyRadiusKm,
  });

  final String? categoryName;
  final String? phone;
  final int experienceYears;
  final String? city;
  final String? district;
  final List<String> workingDistricts;
  final bool emergencyService;
  final double emergencyRadiusKm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            if (categoryName != null) ...[
              _InfoRow(
                icon: Icons.category_rounded,
                label: l10n.category,
                value: categoryName!,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (phone != null && phone!.trim().isNotEmpty) ...[
              PhoneCallTile(phone: phone, label: l10n.providerPhone),
              const SizedBox(height: AppSpacing.md),
            ],
            _InfoRow(
              icon: Icons.work_history_rounded,
              label: l10n.experience,
              value: experienceYears > 0
                  ? l10n.experienceYearsValue(experienceYears)
                  : l10n.newProvider,
            ),
            if (city != null && district != null) ...[
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.location_on_rounded,
                label: l10n.region,
                value: '$district, $city',
              ),
            ],
            if (workingDistricts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.map_rounded,
                label: l10n.serviceRegions,
                value: workingDistricts.join(', '),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _InfoRow(
              icon: Icons.emergency_rounded,
              label: l10n.emergencyService,
              value: emergencyService
                  ? l10n.openWithKm(emergencyRadiusKm.toStringAsFixed(0))
                  : l10n.closed,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
