class ProviderProfileDraft {
  const ProviderProfileDraft({
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.title,
    required this.city,
    required this.district,
    this.email,
    this.avatarUrl,
    this.experienceYears = 0,
    this.description,
    this.categoryId,
    this.workingDistricts = const <String>[],
    this.address,
    this.emergencyService = false,
    this.emergencyRadius,
    this.iban,
    this.tckn,
    this.accountHolderName,
  });

  final String userId;
  final String fullName;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String title;
  final String city;
  final String district;
  final String? address;
  final int experienceYears;
  final String? description;
  final String? categoryId;
  final List<String> workingDistricts;
  final bool emergencyService;
  final double? emergencyRadius;
  final String? iban;
  final String? tckn;
  final String? accountHolderName;

  ProviderProfileDraft copyWith({
    String? userId,
    String? fullName,
    String? phone,
    String? email,
    String? avatarUrl,
    String? title,
    String? city,
    String? district,
    String? address,
    int? experienceYears,
    String? description,
    String? categoryId,
    List<String>? workingDistricts,
    bool? emergencyService,
    double? emergencyRadius,
    String? iban,
    String? tckn,
    String? accountHolderName,
  }) {
    return ProviderProfileDraft(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      title: title ?? this.title,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      experienceYears: experienceYears ?? this.experienceYears,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      workingDistricts: workingDistricts ?? this.workingDistricts,
      emergencyService: emergencyService ?? this.emergencyService,
      emergencyRadius: emergencyRadius ?? this.emergencyRadius,
      iban: iban ?? this.iban,
      tckn: tckn ?? this.tckn,
      accountHolderName: accountHolderName ?? this.accountHolderName,
    );
  }
}
