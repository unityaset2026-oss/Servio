class LocationViewExtra {
  const LocationViewExtra({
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
