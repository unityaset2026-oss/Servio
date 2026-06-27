import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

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
                title: const Text('Düzenle'),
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
                title: const Text(
                  'Sil',
                  style: TextStyle(color: AppColors.error),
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
        title: const Text('Mesajı Sil'),
        content: const Text('Bu mesaj silinecek. Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isDeleted) {
      return _buildDeletedBubble();
    }

    final hasText = message.text != null && message.text!.isNotEmpty;
    final hasImage = message.imageUrl != null;
    final hasActions = isMe && (onEdit != null || onDelete != null);
    final sharedLocation = _sharedLocation;

    return GestureDetector(
      onLongPress: hasActions ? () => _showContextMenu(context) : null,
      child: Align(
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
                  child: sharedLocation != null
                      ? _LocationMessageCard(
                          location: sharedLocation,
                          isMe: isMe,
                        )
                      : Text(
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
                    if (message.editedAt != null)
                      Text(
                        'düzenlendi ',
                        style: TextStyle(
                          color: (isMe ? Colors.white70 : AppColors.textMuted)
                              .withValues(alpha: 0.58),
                          fontSize: 10,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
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
      ),
    );
  }

  Widget _buildDeletedBubble() {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isMe ? 72 : 0,
          right: isMe ? 0 : AppSpacing.xxl,
          bottom: AppSpacing.xs,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.block_rounded,
              size: 14,
              color: AppColors.textMuted.withValues(alpha: 0.7),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Bu mesaj silindi.',
              style: TextStyle(
                color: AppColors.textMuted.withValues(alpha: 0.7),
                fontSize: 13,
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
      ).showSnackBar(const SnackBar(content: Text('Konum açılamadı.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = isMe ? Colors.white : AppColors.text;
    final secondary = isMe
        ? Colors.white.withValues(alpha: 0.72)
        : AppColors.textSecondary;
    final fill = isMe
        ? Colors.white.withValues(alpha: 0.10)
        : AppColors.surfaceVariant.withValues(alpha: 0.8);
    final border = isMe
        ? Colors.white.withValues(alpha: 0.18)
        : AppColors.border.withValues(alpha: 0.8);

    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.14)
                    : AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: isMe ? Colors.white : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Konum paylaşıldı',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    location.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: secondary,
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Haritada aç',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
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

  static _SharedLocation? tryParse(String text) {
    if (!text.startsWith('Konum paylaşıldı')) return null;

    final uriMatch = RegExp(
      r'https://www\.google\.com/maps/search/\?api=1&query=(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)',
    ).firstMatch(text);
    if (uriMatch == null) return null;

    final lat = uriMatch.group(1)!;
    final lng = uriMatch.group(2)!;
    final address = text
        .replaceFirst('Konum paylaşıldı:', '')
        .replaceFirst('Konum paylaşıldı', '')
        .replaceAll(uriMatch.group(0)!, '')
        .trim();

    return _SharedLocation(
      address: address.isEmpty ? '$lat, $lng' : address,
      uri: Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
      ),
    );
  }
}
