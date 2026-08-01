import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/conversation_summary.dart';

class ChatAppBar extends StatelessWidget {
  const ChatAppBar({super.key, required this.summary, this.onTap});

  final ConversationSummary? summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = summary?.otherPartyName ?? 'Servio Sohbeti';
    final subTitle = context.l10n.messaging;
    final jobTitle = summary?.jobTitle;

    final row = Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundImage: summary?.otherPartyAvatarUrl != null
              ? NetworkImage(summary!.otherPartyAvatarUrl!)
              : null,
          backgroundColor: AppColors.primary.withValues(alpha: 0.08),
          child: summary?.otherPartyAvatarUrl == null
              ? Text(
                  _initials(name),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                jobTitle ?? subTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: row,
      );
    }
    return row;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}
