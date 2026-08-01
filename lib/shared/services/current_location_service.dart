import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/location_result.dart';

class CurrentLocationService {
  const CurrentLocationService();

  Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const CurrentLocationException(
        'Location service is disabled. Please enable it in device settings.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const CurrentLocationException(
          'Location permission denied. Please allow it from settings.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const CurrentLocationException(
        'Location permission permanently denied. You can enable it from settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    final address = await _reverseGeocode(
      position.latitude,
      position.longitude,
    );

    return LocationResult(
      latitude: position.latitude,
      longitude: position.longitude,
      city: address.city,
      district: address.district,
      address: address.address,
    );
  }

  Future<_LocationAddress> _reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return const _LocationAddress();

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

      return _LocationAddress(
        city: p.administrativeArea,
        district: p.subAdministrativeArea,
        address: parts.join(', '),
      );
    } catch (_) {
      return const _LocationAddress();
    }
  }
}

class CurrentLocationException implements Exception {
  const CurrentLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _LocationAddress {
  const _LocationAddress({this.city, this.district, this.address});

  final String? city;
  final String? district;
  final String? address;
}

final currentLocationServiceProvider = Provider<CurrentLocationService>(
  (ref) => const CurrentLocationService(),
);
