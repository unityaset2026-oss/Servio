import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class ChatDayDivider extends StatelessWidget {
  const ChatDayDivider({
    super.key,
    required this.date,
    required this.today,
    required this.yesterday,
  });

  final DateTime date;
  final DateTime today;
  final DateTime yesterday;

  @override
  Widget build(BuildContext context) {
    final dateDay = DateTime(date.year, date.month, date.day);
    final label = dateDay == today
        ? context.l10n.today
        : dateDay == yesterday
        ? context.l10n.yesterday
        : DateFormat('d MMMM yyyy', 'tr').format(date);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
