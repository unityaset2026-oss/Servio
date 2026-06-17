import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

// Re-exported so the caller can retrieve the selected location.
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

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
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
          setState(() {
            _loading = false;
            _errorMessage =
                'Konum izni reddedildi. Lütfen ayarlardan izin veriniz.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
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
      setState(() {
        _currentPosition = position;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Konum alınamadı: $e';
      });
    }
  }

  void _confirmLocation() {
    if (_currentPosition == null) return;

    final result = EmergencyLocationResult(
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
    );
    ref.read(_locationResultProvider.notifier).state = result;

    if (mounted) context.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konumunu Seç'),
        actions: [
          TextButton.icon(
            onPressed:
                _currentPosition != null ? _confirmLocation : null,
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off_rounded,
                  size: 64, color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.md),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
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
                  // Allow manual pin; for MVP we use default Istanbul coords.
                  final fallback = EmergencyLocationResult(
                    latitude: _currentPosition?.latitude ?? 41.0082,
                    longitude: _currentPosition?.longitude ?? 28.9784,
                  );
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

    return Column(
      children: [
        Expanded(
          child: Container(
            color: AppColors.surfaceVariant,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_rounded,
                      size: 80, color: AppColors.secondary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Konumun Alındı',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.tertiary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${_currentPosition!.latitude.toStringAsFixed(6)}, '
                    '${_currentPosition!.longitude.toStringAsFixed(6)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Doğruluk: ${_currentPosition!.accuracy.toStringAsFixed(1)}m',
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: _confirmLocation,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Bu Konumu Kullan'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _determinePosition,
                  icon: const Icon(Icons.my_location_rounded),
                  label: const Text('Konumu Yenile'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
