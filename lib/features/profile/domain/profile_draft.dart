import '../../auth/domain/user_role.dart';

class ProfileDraft {
  const ProfileDraft({
    required this.userId,
    required this.fullName,
    required this.phone,
    this.email,
    this.city,
    this.district,
    this.address,
    this.customerType = 'individual',
    this.role = UserRole.customer,
    this.preferredCategories = const <String>[],
  });

  final String userId;
  final String fullName;
  final String phone;
  final String? email;
  final String? city;
  final String? district;
  final String? address;
  final String customerType;
  final UserRole role;
  final List<String> preferredCategories;

  ProfileDraft copyWith({
    String? userId,
    String? fullName,
    String? phone,
    String? email,
    String? city,
    String? district,
    String? address,
    String? customerType,
    UserRole? role,
    List<String>? preferredCategories,
  }) {
    return ProfileDraft(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      customerType: customerType ?? this.customerType,
      role: role ?? this.role,
      preferredCategories: preferredCategories ?? this.preferredCategories,
    );
  }
}
