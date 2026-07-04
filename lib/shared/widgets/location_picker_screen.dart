import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/localization/l10n_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../domain/location_result.dart';

class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.title,
    this.readOnly = false,
    this.initialCity,
    this.initialDistrict,
    this.initialAddress,
  });

  final double? initialLatitude;
  final double? initialLongitude;
  final String? title;
  final bool readOnly;
  final String? initialCity;
  final String? initialDistrict;
  final String? initialAddress;

  @override
  ConsumerState<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  Position? _currentPosition;
  bool _loading = true;
  String? _errorMessage;

  LatLng? _selectedLatLng;
  LatLng? _initialLatLng;

  String? _addressText;
  String? _city;
  String? _district;

  GoogleMapController? _mapController;

  static const _markerId = MarkerId('selected_location');

  bool get _hasChanges {
    if (widget.readOnly || _initialLatLng == null || _selectedLatLng == null) {
      return false;
    }
    const eps = 0.000001;
    return (_selectedLatLng!.latitude - _initialLatLng!.latitude).abs() > eps ||
        (_selectedLatLng!.longitude - _initialLatLng!.longitude).abs() > eps;
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      final pos = LatLng(widget.initialLatitude!, widget.initialLongitude!);
      _selectedLatLng = pos;
      _initialLatLng = pos;
      _loading = false;
      if (widget.initialCity != null || widget.initialAddress != null) {
        _city = widget.initialCity;
        _district = widget.initialDistrict;
        _addressText = widget.initialAddress;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animateCameraTo(pos);
        if (_addressText == null) _reverseGeocode(pos);
      });
    } else {
      _determinePosition();
    }
  }

  @override
  void dispose() {
    _mapController = null;
    super.dispose();
  }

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
          _errorMessage = context.l10n.locationServiceDisabled;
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
            _errorMessage = context.l10n.locationPermissionDenied;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _errorMessage = context.l10n.locationPermissionPermanentlyDenied;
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
        if (_selectedLatLng == null) {
          _selectedLatLng = latLng;
          _initialLatLng = latLng;
        }
        _loading = false;
      });

      await _animateCameraTo(latLng);
      _reverseGeocode(latLng);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = context.l10n.locationCouldNotBeRetrieved('$e');
      });
    }
  }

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
    } catch (e) {
      debugPrint('LocationPicker: reverse geocode failed: $e');
      if (mounted) {
        setState(() {
          _addressText = context.l10n.addressCouldNotBeRetrieved;
          _city = null;
          _district = null;
        });
      }
    }
  }

  void _onMapTap(LatLng pos) {
    setState(() => _selectedLatLng = pos);
    _reverseGeocode(pos);
  }

  void _onMarkerDragEnd(LatLng pos) {
    setState(() => _selectedLatLng = pos);
    _reverseGeocode(pos);
  }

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

  void _confirmLocation() {
    final pos = _selectedLatLng;
    if (pos == null) return;

    final result = LocationResult(
      latitude: pos.latitude,
      longitude: pos.longitude,
      city: _city,
      district: _district,
      address: _addressText,
    );

    if (mounted) context.pop(result);
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.unsavedChangesTitle),
        content: Text(context.l10n.unsavedLocationChangesDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.exitAction),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.readOnly
                ? l10n.location
                : widget.title ?? l10n.chooseYourLocation,
          ),
          actions: widget.readOnly
              ? null
              : [
                  TextButton.icon(
                    onPressed: _selectedLatLng != null
                        ? _confirmLocation
                        : null,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.confirm),
                  ),
                ],
        ),
        body: _buildBody(theme),
      ),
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
                    draggable: !widget.readOnly,
                    onDragEnd: widget.readOnly ? null : _onMarkerDragEnd,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueViolet,
                    ),
                  ),
                },
                onTap: widget.readOnly ? null : _onMapTap,
                onCameraIdle: widget.readOnly ? null : _onCameraIdle,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
              ),
              if (!widget.readOnly)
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
              label: Text(context.l10n.tryAgain),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () {
                final pos =
                    _selectedLatLng ??
                    LatLng(
                      _currentPosition?.latitude ?? 41.0082,
                      _currentPosition?.longitude ?? 28.9784,
                    );
                final result = LocationResult(
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  city: _city,
                  district: _district,
                  address: _addressText,
                );
                context.pop(result);
              },
              icon: const Icon(Icons.edit_location_alt_rounded),
              label: Text(context.l10n.continueManualSelection),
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
            if (!widget.readOnly) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.locationDragHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: _confirmLocation,
                icon: const Icon(Icons.check_rounded),
                label: Text(context.l10n.useThisLocation),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: _determinePosition,
                icon: const Icon(Icons.my_location_rounded),
                label: Text(context.l10n.returnToGpsLocation),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
