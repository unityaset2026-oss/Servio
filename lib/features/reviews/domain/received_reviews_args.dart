import 'review.dart';

class ReceivedReviewsArgs {
  const ReceivedReviewsArgs({
    required this.revieweeId,
    required this.targetType,
  });

  final String revieweeId;
  final ReviewTargetType targetType;
}
