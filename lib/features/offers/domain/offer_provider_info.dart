class OfferProviderInfo {
  const OfferProviderInfo({
    required this.providerId,
    required this.title,
    this.fullName,
    this.avgRating,
    this.totalReviews,
    this.city,
    this.district,
    this.avatarUrl,
    this.phone,
  });

  final String providerId;
  final String title;
  final String? fullName;
  final double? avgRating;
  final int? totalReviews;
  final String? city;
  final String? district;
  final String? avatarUrl;
  final String? phone;

  factory OfferProviderInfo.fromJson(Map<String, dynamic> json) {
    return OfferProviderInfo(
      providerId: json['provider_id'] as String,
      title: json['provider_title'] as String? ?? '',
      fullName: json['provider_full_name'] as String?,
      avgRating: (json['provider_avg_rating'] as num?)?.toDouble(),
      totalReviews: (json['provider_total_reviews'] as num?)?.toInt(),
      city: json['provider_city'] as String?,
      district: json['provider_district'] as String?,
      avatarUrl: json['provider_avatar_url'] as String?,
      phone: json['provider_phone'] as String?,
    );
  }
}
