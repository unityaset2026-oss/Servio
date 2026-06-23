class LocationResult {
  const LocationResult({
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

  String get formatted =>
      [city, district].whereType<String>().join(' / ');

  String get fullAddress {
    final parts = <String>[];
    if (address != null && address!.isNotEmpty) parts.add(address!);
    if (city != null) parts.add(city!);
    if (district != null) parts.add('$district');
    return parts.join(', ');
  }
}
