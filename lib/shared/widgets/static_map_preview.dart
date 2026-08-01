import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/route_paths.dart';
import '../../core/localization/l10n_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../domain/location_view_extra.dart';

class StaticMapPreview extends StatelessWidget {
  const StaticMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.width = double.infinity,
    this.height = 160,
    this.zoom = 15,
    this.onTap,
    this.city,
    this.district,
    this.address,
  });

  final double latitude;
  final double longitude;
  final double width;
  final double height;
  final int zoom;
  final VoidCallback? onTap;
  final String? city;
  final String? district;
  final String? address;

  static const _apiKey = AppConfig.googleMapsApiKey;

  String get _staticMapUrl {
    if (_apiKey.isEmpty) return '';
    const apiWidth = 600;
    const apiHeight = 400;
    return 'https://maps.googleapis.com/maps/api/staticmap'
        '?center=$latitude,$longitude'
        '&zoom=$zoom'
        '&size=${apiWidth}x$apiHeight'
        '&scale=2'
        '&markers=color:0x7C4DFF%7C$latitude,$longitude'
        '&key=$_apiKey';
  }

  @override
  Widget build(BuildContext context) {
    if (_apiKey.isEmpty) {
      return _buildFallback(context);
    }

    final widget = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.network(
            _staticMapUrl,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, e, s) => _buildFallback(context),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildLoadingPlaceholder();
            },
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fullscreen_rounded,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.showOnMap,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: widget);
    }

    return GestureDetector(
      onTap: () {
        context.push(
          RoutePaths.locationView,
          extra: LocationViewExtra(
            latitude: latitude,
            longitude: longitude,
            city: city,
            district: district,
            address: address,
          ),
        );
      },
      child: widget,
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  Widget _buildFallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_outlined, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(
            context.l10n.viewOnMap,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
