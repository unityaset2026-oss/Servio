import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onEdit,
    this.onDelete,
  });

  final Message message;
  final bool isMe;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  bool get _isDeleted => message.deletedAt != null;

  _SharedLocation? get _sharedLocation {
    final text = message.text;
    if (text == null || text.isEmpty) return null;
    return _SharedLocation.tryParse(text);
  }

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
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.broken_image, size: 48, color: Colors.white54),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        context.l10n.imageLoadFailed,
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

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (onEdit != null)
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: Text(context.l10n.editMessage),
                onTap: () {
                  Navigator.of(context).pop();
                  onEdit?.call();
                },
              ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                title: Text(
                  context.l10n.delete,
                  style: const TextStyle(color: AppColors.error),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _showDeleteConfirm(context);
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.deleteMessage),
        content: Text(context.l10n.deleteMessageConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isDeleted) {
      return _buildDeletedBubble(context);
    }

    final hasText = message.text != null && message.text!.isNotEmpty;
    final hasImage = message.imageUrl != null;
    final hasActions = isMe && (onEdit != null || onDelete != null);
    final sharedLocation = _sharedLocation;

    final isShortMessage = hasText && !hasImage && message.text!.length < 20;

    return GestureDetector(
      onLongPress: hasActions ? () => _showContextMenu(context) : null,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(
            left: isMe ? 56 : 0,
            right: isMe ? 0 : 56,
            bottom: AppSpacing.xs,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: hasImage ? AppSpacing.xs : AppSpacing.md,
            vertical: hasImage
                ? AppSpacing.xs
                : isShortMessage
                ? AppSpacing.xs
                : AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadius.lg),
              topRight: const Radius.circular(AppRadius.lg),
              bottomLeft: Radius.circular(isMe ? AppRadius.lg : AppRadius.xs),
              bottomRight: Radius.circular(isMe ? AppRadius.xs : AppRadius.lg),
            ),
            border: isMe
                ? null
                : Border.all(color: AppColors.border.withValues(alpha: 0.65)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withValues(alpha: isMe ? 0.08 : 0.10),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.76,
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
                    horizontal: hasImage ? AppSpacing.xs : 0,
                    vertical: hasImage ? AppSpacing.xxs : 0,
                  ),
                  child: sharedLocation != null
                      ? _LocationMessageCard(
                          location: sharedLocation,
                          isMe: isMe,
                        )
                      : Text(
                          message.text!,
                          style: TextStyle(
                            color: isMe ? Colors.white : AppColors.text,
                            fontSize: 15,
                            height: 1.35,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                ),
              ],
              const SizedBox(height: AppSpacing.xxs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.editedAt != null)
                    Text(
                      context.l10n.editedSuffix,
                      style: TextStyle(
                        color: (isMe ? Colors.white70 : AppColors.textMuted)
                            .withValues(alpha: 0.5),
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  Text(
                    DateFormat('HH:mm').format(message.createdAt!),
                    style: TextStyle(
                      color: (isMe ? Colors.white : AppColors.textMuted)
                          .withValues(alpha: 0.62),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      message.isRead
                          ? Icons.done_all_rounded
                          : Icons.done_rounded,
                      color: Colors.white.withValues(alpha: 0.62),
                      size: 13,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeletedBubble(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isMe ? 64 : 0,
          right: isMe ? 0 : 56,
          bottom: AppSpacing.xs,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.block_rounded,
              size: 13,
              color: AppColors.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              context.l10n.messageDeleted,
              style: TextStyle(
                color: AppColors.textMuted.withValues(alpha: 0.5),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationMessageCard extends StatelessWidget {
  const _LocationMessageCard({required this.location, required this.isMe});

  final _SharedLocation location;
  final bool isMe;

  Future<void> _open(BuildContext context) async {
    final opened = await launchUrl(
      location.uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.locationUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = isMe ? Colors.white : AppColors.text;
    final secondary = isMe
        ? Colors.white.withValues(alpha: 0.7)
        : AppColors.textSecondary;
    final fill = isMe
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.primary.withValues(alpha: 0.04);
    final borderColor = isMe
        ? Colors.white.withValues(alpha: 0.1)
        : AppColors.border.withValues(alpha: 0.5);

    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.1)
                    : AppColors.primary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: isMe ? Colors.white : AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.locationShared,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    location.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 13,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          context.l10n.openInMap,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.open_in_new_rounded,
                        color: foreground.withValues(alpha: 0.85),
                        size: 14,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharedLocation {
  const _SharedLocation({required this.address, required this.uri});

  final String address;
  final Uri uri;

  /// Parses location-share messages in both Turkish and English.
  /// Uses structured content matching rather than language-dependent prefixes.
  static _SharedLocation? tryParse(String text) {
    if (!text.startsWith('Konum paylaşıldı') && !text.startsWith('Location shared')) {
      return null;
    }

    final uriMatch = RegExp(
      r'https://www\.google\.com/maps/search/\?api=1&query=(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)',
    ).firstMatch(text);
    if (uriMatch == null) return null;

    final lat = uriMatch.group(1)!;
    final lng = uriMatch.group(2)!;

    final prefixRemoved = text
        .replaceFirst(RegExp(r'^(Konum paylaşıldı[:]?|Location shared[:]?)'), '')
        .replaceAll(uriMatch.group(0)!, '')
        .trim();

    final coordText = prefixRemoved.isEmpty
        ? '${double.parse(lat).toStringAsFixed(6)}, ${double.parse(lng).toStringAsFixed(6)}'
        : prefixRemoved;

    return _SharedLocation(
      address: coordText,
      uri: Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
      ),
    );
  }
}
