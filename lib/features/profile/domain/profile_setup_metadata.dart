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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'plate_code': plateCode,
      'sort_order': sortOrder,
    };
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
    final city = json['cities'];
    final district = json['districts'];
    return ServiceRegion(
      id: json['id'] as String,
      cityId: json['city_id'] as String,
      cityName: city is Map<String, dynamic>
          ? city['name'] as String? ?? ''
          : json['city_name'] as String? ?? '',
      districtId: json['district_id'] as String,
      districtName: district is Map<String, dynamic>
          ? district['name'] as String? ?? ''
          : json['district_name'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city_id': cityId,
      'city_name': cityName,
      'district_id': districtId,
      'district_name': districtName,
      'sort_order': sortOrder,
    };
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'icon': icon,
      'is_required': isRequired,
      'sort_order': sortOrder,
    };
  }
}
