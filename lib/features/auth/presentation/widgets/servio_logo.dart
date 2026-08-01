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

  static const assetPath = 'assets/images/servio-logo.png';

  final Color color;
  final Color accentColor;
  final double fontSize;
  final bool showIoUnderline;

  @override
  Widget build(BuildContext context) {
    final size = fontSize * 2.4;
    final logo = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => Text(
        'SERVIO',
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );

    if (!showIoUnderline) return logo;

    final underlineHeight = fontSize * 0.055 < 2 ? 2.0 : fontSize * 0.055;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        logo,
        SizedBox(height: fontSize * 0.08),
        Container(
          width: fontSize * 1.35,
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
