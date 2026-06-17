import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.maxRating = AppConstants.maxReviewRating,
    this.size = 24,
    this.activeColor = Colors.amber,
    this.inactiveColor = Colors.grey,
    this.onChanged,
  });

  final int rating;
  final int maxRating;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<int>? onChanged;

  bool get _isInteractive => onChanged != null;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starIndex = index + 1;
        final isFilled = starIndex <= rating;
        return GestureDetector(
          onTap: _isInteractive ? () => onChanged?.call(starIndex) : null,
          behavior: _isInteractive ? HitTestBehavior.opaque : null,
          child: Padding(
            padding: EdgeInsets.only(right: index < maxRating - 1 ? 2 : 0),
            child: Icon(
              isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: isFilled ? activeColor : inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}
