import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Result returned from the location picker.
class EmergencyLocationResult {
  const EmergencyLocationResult({
    required this.latitude,
    required this.longitude,
    this.city,
    this.district,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String? city;
  final String? district;
  final String? address;
}

final _locationResultProvider = StateProvider<EmergencyLocationResult?>(
  (ref) => null,
);

class EmergencyLocationPickerScreen extends ConsumerStatefulWidget {
  const EmergencyLocationPickerScreen({super.key});

  @override
  ConsumerState<EmergencyLocationPickerScreen> createState() =>
      _EmergencyLocationPickerScreenState();
}

class _EmergencyLocationPickerScreenState
    extends ConsumerState<EmergencyLocationPickerScreen> {
  Position? _currentPosition;
  bool _loading = true;
  String? _errorMessage;

  // The currently selected coordinate (may differ from GPS if user dragged).
  LatLng? _selectedLatLng;

  // Reverse-geocoded values.
  String? _addressText;
  String? _city;
  String? _district;

  GoogleMapController? _mapController;

  // Marker ID for the selected position.
  static const _markerId = MarkerId('selected_location');

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  @override
  void dispose() {
    _mapController = null;
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // GPS
  // ---------------------------------------------------------------------------

  Future<void> _determinePosition() async {
    _mapController = null;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _errorMessage =
              'Konum servisi kapalı. Lütfen cihaz ayarlarından açınız.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          setState(() {
            _loading = false;
            _errorMessage =
                'Konum izni reddedildi. Lütfen ayarlardan izin veriniz.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _errorMessage =
              'Konum izni kalıcı olarak reddedilmiş. Ayarlardan açabilirsiniz.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final latLng = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _selectedLatLng = latLng;
        _loading = false;
      });

      await _animateCameraTo(latLng);

      // Reverse geocode the GPS position.
      _reverseGeocode(latLng);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Konum alınamadı: $e';
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Reverse Geocoding
  // ---------------------------------------------------------------------------

  Future<void> _reverseGeocode(LatLng pos) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[];
        if (p.street != null && p.street!.isNotEmpty) parts.add(p.street!);
        if (p.subAdministrativeArea != null &&
            p.subAdministrativeArea!.isNotEmpty) {
          parts.add(p.subAdministrativeArea!);
        }
        if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty) {
          parts.add(p.administrativeArea!);
        }
        if (!mounted) return;
        setState(() {
          _addressText = parts.join(', ');
          _city = p.administrativeArea;
          _district = p.subAdministrativeArea;
        });
      }
    } catch (_) {
      // Reverse geocoding is non-critical; silently ignore.
    }
  }

  // ---------------------------------------------------------------------------
  // Map Interactions
  // ---------------------------------------------------------------------------

  /// User tapped a new position on the map. Move the marker there.
  void _onMapTap(LatLng pos) {
    setState(() => _selectedLatLng = pos);
    _reverseGeocode(pos);
  }

  /// User dragged the marker to a new position.
  void _onMarkerDragEnd(LatLng pos) {
    setState(() => _selectedLatLng = pos);
    _reverseGeocode(pos);
  }

  /// Camera stopped moving (e.g. after a pan). Update the selected position
  /// to the center of the visible region.
  void _onCameraIdle() async {
    final controller = _mapController;
    if (controller == null) return;

    final LatLngBounds bounds;
    try {
      bounds = await controller.getVisibleRegion();
    } on StateError {
      return;
    }

    if (!mounted) return;
    if (!identical(controller, _mapController)) return;

    final center = LatLng(
      (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
      (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
    );
    setState(() => _selectedLatLng = center);
    _reverseGeocode(center);
  }

  Future<void> _animateCameraTo(LatLng pos) async {
    final controller = _mapController;
    if (controller == null) return;

    try {
      await controller.animateCamera(CameraUpdate.newLatLng(pos));
    } on StateError {
      if (identical(controller, _mapController)) {
        _mapController = null;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Confirm
  // ---------------------------------------------------------------------------

  void _confirmLocation() {
    final pos = _selectedLatLng;
    if (pos == null) return;

    final result = EmergencyLocationResult(
      latitude: pos.latitude,
      longitude: pos.longitude,
      city: _city,
      district: _district,
      address: _addressText,
    );
    ref.read(_locationResultProvider.notifier).state = result;

    if (mounted) context.pop(result);
  }

  /// Build the result from the current selected position (GPS or manual).
  EmergencyLocationResult _buildResultFromPosition() {
    final pos =
        _selectedLatLng ??
        LatLng(
          _currentPosition?.latitude ?? 41.0082,
          _currentPosition?.longitude ?? 28.9784,
        );
    return EmergencyLocationResult(
      latitude: pos.latitude,
      longitude: pos.longitude,
      city: _city,
      district: _district,
      address: _addressText,
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konumunu Seç'),
        actions: [
          TextButton.icon(
            onPressed: _selectedLatLng != null ? _confirmLocation : null,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Onayla'),
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorState(theme);
    }

    final pos = _selectedLatLng!;

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              GoogleMap(
                onMapCreated: (controller) {
                  _mapController = controller;
                },
                initialCameraPosition: CameraPosition(target: pos, zoom: 16),
                markers: {
                  Marker(
                    markerId: _markerId,
                    position: pos,
                    draggable: true,
                    onDragEnd: _onMarkerDragEnd,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueViolet,
                    ),
                  ),
                },
                onTap: _onMapTap,
                onCameraIdle: _onCameraIdle,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
              ),
              // Center crosshair indicating the pick point.
              const Center(
                child: Icon(
                  Icons.location_on_rounded,
                  size: 40,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
        _buildBottomSheet(theme, pos),
      ],
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_rounded,
              size: 64,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _determinePosition,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () {
                // Manual fallback: use default Istanbul as a starting point.
                // The user will be taken to the map where they can drag the
                // marker to their actual location.
                final fallback = _buildResultFromPosition();
                ref.read(_locationResultProvider.notifier).state = fallback;
                context.pop(fallback);
              },
              icon: const Icon(Icons.edit_location_alt_rounded),
              label: const Text('Manuel Seçime Devam Et'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheet(ThemeData theme, LatLng pos) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Reverse-geocoded address.
            if (_addressText != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        _addressText!,
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            // Coordinate display.
            Text(
              '${pos.latitude.toStringAsFixed(6)}, '
              '${pos.longitude.toStringAsFixed(6)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            if (_city != null)
              Text(
                '$_city${_district != null ? ', $_district' : ''}',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium,
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Haritaya dokunarak veya iğneyi sürükleyerek '
              'konumu değiştirebilirsiniz.',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: _confirmLocation,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Bu Konumu Kullan'),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _determinePosition,
              icon: const Icon(Icons.my_location_rounded),
              label: const Text('GPS Konumuna Dön'),
            ),
          ],
        ),
      ),
    );
  }
}
