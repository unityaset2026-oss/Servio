import 'job.dart';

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
    );
  }

  Job toJob(String customerId) {
    return Job(
      id: '', // ignored by Supabase (auto-generated UUID)
      customerId: customerId,
      categoryId: categoryId!,
      title: title,
      description: description,
      isUrgent: isUrgent,
      city: city,
      district: district,
      address: address,
      latitude: latitude,
      longitude: longitude,
      imageUrls: imagePaths, // paths converted to URLs after upload
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      preferredDate: preferredDate,
    );
  }
}
