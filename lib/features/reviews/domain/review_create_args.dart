import 'review.dart';

class ReviewCreateArgs {
  const ReviewCreateArgs({
    required this.jobId,
    required this.reviewerId,
    required this.revieweeId,
    required this.targetType,
    required this.revieweeName,
    this.providerId,
    this.appointmentId,
  });

  final String jobId;
  final String reviewerId;
  final String revieweeId;
  final ReviewTargetType targetType;
  final String revieweeName;
  final String? providerId;
  final String? appointmentId;
}
