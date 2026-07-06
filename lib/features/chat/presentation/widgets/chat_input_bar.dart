import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.messageCtrl,
    required this.isUploading,
    required this.isSending,
    required this.onSend,
    required this.onPickImage,
    required this.onChanged,
  });

  final TextEditingController messageCtrl;
  final bool isUploading;
  final bool isSending;
  final VoidCallback onSend;
  final VoidCallback onPickImage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final canSend = messageCtrl.text.trim().isNotEmpty && !isSending;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border.withValues(alpha: 0.55)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              tooltip: context.l10n.sendImage,
              icon: isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_rounded, size: 22),
              color: AppColors.primary,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceVariant.withValues(
                  alpha: 0.55,
                ),
                minimumSize: const Size(40, 40),
              ),
              onPressed: isUploading || isSending ? null : onPickImage,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: messageCtrl,
                  minLines: 1,
                  maxLines: 5,
                  enabled: !isSending && !isUploading,
                  decoration: InputDecoration(
                    hintText: context.l10n.writeMessage,
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 11,
                    ),
                  ),
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    height: 1.25,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => onChanged(),
                  onSubmitted: (_) => onSend(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: context.l10n.send,
              icon: isSending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.secondary,
                      ),
                    )
                  : Icon(
                      Icons.send_rounded,
                      size: 20,
                      color: canSend ? Colors.white : AppColors.textMuted,
                    ),
              style: IconButton.styleFrom(
                backgroundColor: canSend
                    ? AppColors.secondary
                    : AppColors.surfaceVariant,
                disabledBackgroundColor: AppColors.surfaceVariant,
                minimumSize: const Size(42, 42),
              ),
              onPressed: canSend ? onSend : null,
            ),
          ],
        ),
      ),
    );
  }
}
