import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ServioLogo extends StatelessWidget {
  const ServioLogo({
    super.key,
    this.color = AppColors.primary,
    this.accentColor = AppColors.secondary,
    this.fontSize = 32,
  });

  final Color color;
  final Color accentColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          height: 1,
        ),
        children: [
          const TextSpan(text: 'S'),
          TextSpan(
            text: 'E',
            style: TextStyle(color: accentColor),
          ),
          const TextSpan(text: 'RVIO'),
        ],
      ),
    );
  }
}
