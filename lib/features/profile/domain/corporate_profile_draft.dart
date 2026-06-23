class CorporateProfileDraft {
  const CorporateProfileDraft({
    required this.userId,
    required this.companyName,
    this.taxOffice,
    this.taxNumber,
    this.sector,
    this.authorizedPersonName,
    this.authorizedPersonTitle,
    this.address,
    this.district,
    this.city,
    this.latitude,
    this.longitude,
  });

  final String userId;
  final String companyName;
  final String? taxOffice;
  final String? taxNumber;
  final String? sector;
  final String? authorizedPersonName;
  final String? authorizedPersonTitle;
  final String? address;
  final String? district;
  final String? city;
  final double? latitude;
  final double? longitude;

  CorporateProfileDraft copyWith({
    String? userId,
    String? companyName,
    String? taxOffice,
    String? taxNumber,
    String? sector,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? address,
    String? district,
    String? city,
    double? latitude,
    double? longitude,
  }) {
    return CorporateProfileDraft(
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      taxOffice: taxOffice ?? this.taxOffice,
      taxNumber: taxNumber ?? this.taxNumber,
      sector: sector ?? this.sector,
      authorizedPersonName: authorizedPersonName ?? this.authorizedPersonName,
      authorizedPersonTitle:
          authorizedPersonTitle ?? this.authorizedPersonTitle,
      address: address ?? this.address,
      district: district ?? this.district,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
