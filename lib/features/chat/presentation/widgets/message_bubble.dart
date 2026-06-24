import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/message.dart';

/// Displays a single chat message bubble with optional image.
///
/// Supports three modes:
/// - Text-only (message.text is non-null, no imageUrl)
/// - Image-only (message.imageUrl is non-null, no text)
/// - Text + image (both present)
///
/// Tapping the image opens a fullscreen dialog with InteractiveViewer.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.isMe});

  final Message message;
  final bool isMe;

  void _showFullscreen(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: InteractiveViewer(
            child: Center(
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.broken_image, size: 48, color: Colors.white54),
                      SizedBox(height: AppSpacing.sm),
                      Text(
                        'Görsel yüklenemedi',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = message.text != null && message.text!.isNotEmpty;
    final hasImage = message.imageUrl != null;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isMe ? 72 : 0,
          right: isMe ? 0 : AppSpacing.xxl,
          bottom: AppSpacing.xs,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: hasImage ? AppSpacing.xs : AppSpacing.sm,
          vertical: hasImage ? AppSpacing.xs : AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md).copyWith(
            bottomRight: isMe ? const Radius.circular(AppRadius.xs) : null,
            bottomLeft: isMe ? null : const Radius.circular(AppRadius.xs),
          ),
          border: isMe
              ? null
              : Border.all(color: AppColors.border.withValues(alpha: 0.9)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: isMe ? 0.08 : 0.16),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (hasImage)
              GestureDetector(
                onTap: () => _showFullscreen(context, message.imageUrl!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Image.network(
                    message.imageUrl!,
                    fit: BoxFit.cover,
                    width: 210,
                    height: hasText ? 140 : 168,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        width: 210,
                        height: 140,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        width: 210,
                        height: 112,
                        child: Icon(Icons.broken_image, size: 40),
                      );
                    },
                  ),
                ),
              ),
            if (hasText) ...[
              if (hasImage) const SizedBox(height: AppSpacing.xxs),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: hasImage ? AppSpacing.xs : AppSpacing.xs,
                  vertical: hasImage ? AppSpacing.xxs : 0,
                ),
                child: Text(
                  message.text!,
                  style: TextStyle(
                    color: isMe ? Colors.white : AppColors.text,
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxs),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: hasImage ? AppSpacing.xs : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('HH:mm').format(message.createdAt!),
                    style: TextStyle(
                      color: (isMe ? Colors.white : AppColors.textMuted)
                          .withValues(alpha: 0.68),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      message.isRead
                          ? Icons.done_all_rounded
                          : Icons.done_rounded,
                      color: Colors.white.withValues(alpha: 0.68),
                      size: 13,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
