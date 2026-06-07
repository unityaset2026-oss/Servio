class ServiceCity {
  const ServiceCity({
    required this.id,
    required this.name,
    required this.slug,
    this.plateCode,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String? plateCode;
  final int sortOrder;

  factory ServiceCity.fromJson(Map<String, dynamic> json) {
    return ServiceCity(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      plateCode: json['plate_code'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

class ServiceRegion {
  const ServiceRegion({
    required this.id,
    required this.cityId,
    required this.cityName,
    required this.districtId,
    required this.districtName,
    this.sortOrder = 0,
  });

  final String id;
  final String cityId;
  final String cityName;
  final String districtId;
  final String districtName;
  final int sortOrder;

  factory ServiceRegion.fromJson(Map<String, dynamic> json) {
    final city = json['cities'] as Map<String, dynamic>;
    final district = json['districts'] as Map<String, dynamic>;
    return ServiceRegion(
      id: json['id'] as String,
      cityId: json['city_id'] as String,
      cityName: city['name'] as String,
      districtId: json['district_id'] as String,
      districtName: district['name'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

class ProviderDocumentType {
  const ProviderDocumentType({
    required this.id,
    required this.code,
    required this.title,
    this.description,
    this.icon,
    this.isRequired = true,
    this.sortOrder = 0,
  });

  final String id;
  final String code;
  final String title;
  final String? description;
  final String? icon;
  final bool isRequired;
  final int sortOrder;

  factory ProviderDocumentType.fromJson(Map<String, dynamic> json) {
    return ProviderDocumentType(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      isRequired: json['is_required'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}
