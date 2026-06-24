import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ServioLogo extends StatelessWidget {
  const ServioLogo({
    super.key,
    this.color = AppColors.primary,
    this.accentColor = AppColors.secondary,
    this.fontSize = 32,
    this.showIoUnderline = false,
  });

  final Color color;
  final Color accentColor;
  final double fontSize;
  final bool showIoUnderline;

  @override
  Widget build(BuildContext context) {
    final logo = RichText(
      text: TextSpan(
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          height: 1,
        ),
        children: [
          const TextSpan(text: 'SERV'),
          TextSpan(
            text: 'IO',
            style: TextStyle(color: accentColor),
          ),
        ],
      ),
    );

    if (!showIoUnderline) return logo;

    final underlineHeight = fontSize * 0.055 < 2 ? 2.0 : fontSize * 0.055;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        logo,
        SizedBox(height: fontSize * 0.18),
        Container(
          width: fontSize * 1.52,
          height: underlineHeight,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(underlineHeight),
          ),
        ),
      ],
    );
  }
}
