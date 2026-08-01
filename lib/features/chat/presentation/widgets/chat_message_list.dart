import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_day_divider.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.currentUserId,
    required this.scrollController,
    required this.onScrollToBottom,
  });

  final List<Message> messages;
  final String? currentUserId;
  final ScrollController scrollController;
  final VoidCallback onScrollToBottom;

  @override
  Widget build(BuildContext context) {
    onScrollToBottom();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.background),
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        reverse: false,
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          final isMe = message.senderId == currentUserId;

          final showDayDivider =
              index == 0 ||
              !_isSameDay(messages[index - 1].createdAt!, message.createdAt!);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDayDivider)
                ChatDayDivider(
                  date: message.createdAt!,
                  today: today,
                  yesterday: yesterday,
                ),
              MessageBubble(message: message, isMe: isMe),
            ],
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
