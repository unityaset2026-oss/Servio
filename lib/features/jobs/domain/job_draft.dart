class JobDraft {
  const JobDraft({
    this.categoryId,
    this.categoryName,
    this.title = '',
    this.description,
    this.isUrgent = false,
    this.city,
    this.district,
    this.address,
    this.latitude,
    this.longitude,
    this.imagePaths = const <String>[],
    this.budgetMin,
    this.budgetMax,
    this.preferredDate,
    this.campaignId,
  });

  final String? categoryId;
  final String? categoryName;
  final String title;
  final String? description;
  final bool isUrgent;
  final String? city;
  final String? district;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String> imagePaths;
  final double? budgetMin;
  final double? budgetMax;
  final DateTime? preferredDate;
  final String? campaignId;

  JobDraft copyWith({
    String? categoryId,
    String? categoryName,
    String? title,
    String? description,
    bool? isUrgent,
    String? city,
    String? district,
    String? address,
    double? latitude,
    double? longitude,
    List<String>? imagePaths,
    double? budgetMin,
    double? budgetMax,
    DateTime? preferredDate,
    String? campaignId,
    bool clearDescription = false,
    bool clearCity = false,
    bool clearDistrict = false,
    bool clearAddress = false,
    bool clearBudgetMin = false,
    bool clearBudgetMax = false,
    bool clearPreferredDate = false,
    bool clearLatitude = false,
    bool clearLongitude = false,
  }) {
    return JobDraft(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      title: title ?? this.title,
      description: clearDescription ? null : (description ?? this.description),
      isUrgent: isUrgent ?? this.isUrgent,
      city: clearCity ? null : (city ?? this.city),
      district: clearDistrict ? null : (district ?? this.district),
      address: clearAddress ? null : (address ?? this.address),
      latitude: clearLatitude ? null : (latitude ?? this.latitude),
      longitude: clearLongitude ? null : (longitude ?? this.longitude),
      imagePaths: imagePaths ?? this.imagePaths,
      budgetMin: clearBudgetMin ? null : (budgetMin ?? this.budgetMin),
      budgetMax: clearBudgetMax ? null : (budgetMax ?? this.budgetMax),
      preferredDate:
          clearPreferredDate ? null : (preferredDate ?? this.preferredDate),
      campaignId: campaignId ?? this.campaignId,
    );
  }

  /// Returns a clean insert map without server-generated fields
  /// (id, status, created_at, updated_at are handled by the database).
  Map<String, dynamic> toInsertMap(String customerId) {
    final data = <String, dynamic>{
      'customer_id': customerId,
      'category_id': categoryId!,
      'title': title,
      'is_urgent': isUrgent,
      // image_urls is handled separately after job creation in Faz 2
      'image_urls': [],
    };

    if (description != null && description!.isNotEmpty) {
      data['description'] = description;
    }
    if (city != null) data['city'] = city;
    if (district != null) data['district'] = district;
    if (address != null) data['address'] = address;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (budgetMin != null) data['budget_min'] = budgetMin;
    if (budgetMax != null) data['budget_max'] = budgetMax;
    if (preferredDate != null) data['preferred_date'] = preferredDate!.toIso8601String().split('T').first;
    if (campaignId != null) data['campaign_id'] = campaignId;

    return data;
  }
}
