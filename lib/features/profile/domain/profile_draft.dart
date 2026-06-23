import '../../auth/domain/user_role.dart';

class ProfileDraft {
  const ProfileDraft({
    required this.userId,
    required this.fullName,
    this.phone,
    this.email,
    this.avatarUrl,
    this.city,
    this.district,
    this.address,
    this.latitude,
    this.longitude,
    this.customerType = 'individual',
    this.role = UserRole.customer,
    this.preferredCategories = const <String>[],
  });

  final String userId;
  final String fullName;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final String? city;
  final String? district;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String customerType;
  final UserRole role;
  final List<String> preferredCategories;

  ProfileDraft copyWith({
    String? userId,
    String? fullName,
    String? phone,
    String? email,
    String? avatarUrl,
    String? city,
    String? district,
    String? address,
    double? latitude,
    double? longitude,
    String? customerType,
    UserRole? role,
    List<String>? preferredCategories,
  }) {
    return ProfileDraft(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      customerType: customerType ?? this.customerType,
      role: role ?? this.role,
      preferredCategories: preferredCategories ?? this.preferredCategories,
    );
  }
}
