import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/portfolio_collection.dart';
import '../../domain/portfolio_item.dart';

class PortfolioCollectionCard extends StatelessWidget {
  const PortfolioCollectionCard({
    super.key,
    required this.collection,
    required this.items,
    required this.index,
    required this.isExpanded,
    required this.isUploading,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onAddImage,
    required this.onDeleteImage,
    required this.onReorderImages,
  });

  final PortfolioCollection collection;
  final List<PortfolioItem> items;
  final int index;
  final bool isExpanded;
  final bool isUploading;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddImage;
  final void Function(String itemId) onDeleteImage;
  final void Function(int oldIndex, int newIndex) onReorderImages;

  static const _accentColors = [
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFFEC4899),
    Color(0xFF6366F1),
  ];

  Color get _accent => _accentColors[index % _accentColors.length];

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isExpanded
              ? _accent.withValues(alpha: 0.2)
              : AppColors.border.withValues(alpha: 0.3),
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isExpanded
                ? _accent.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: isExpanded ? 16 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${items.length}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _accent,
                              height: 1,
                            ),
                          ),
                          Text(
                            context.l10n.imageCounter(items.length),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: _accent.withValues(alpha: 0.7),
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                              height: 1.25,
                              letterSpacing: -0.1,
                            ),
                          ),
                          if (collection.description != null &&
                              collection.description!.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                collection.description!.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    AnimatedRotation(
                      duration: const Duration(milliseconds: 250),
                      turns: isExpanded ? 0.5 : 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(
                  height: 1,
                  indent: AppSpacing.md,
                  endIndent: AppSpacing.md,
                ),
                if (items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      onReorder: onReorderImages,
                      buildDefaultDragHandles: false,
                      proxyDecorator: (child, index, animation) {
                        return AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) {
                            final scale = 1.0 + (animation.value * 0.03);
                            return Transform.scale(
                              scale: scale,
                              child: Material(
                                elevation: 4,
                                shadowColor: AppColors.primary
                                    .withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                child: child,
                              ),
                            );
                          },
                          child: child,
                        );
                      },
                      itemBuilder: (context, idx) {
                        final item = items[idx];
                        return Padding(
                          key: ValueKey(item.id),
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Container(
                            height: 72,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.surfaceVariant.withValues(alpha: 0.4),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(AppRadius.md),
                                  ),
                                  child: SizedBox(
                                    width: 80,
                                    height: 72,
                                    child: AppCachedImage(
                                      imageUrl: item.imageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.l10n.imageNumber(idx + 1),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        context.l10n.orderFormat(
                                          idx + 1,
                                          items.length,
                                        ),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _IconButton(
                                  icon: Icons.close_rounded,
                                  color: AppColors.error,
                                  size: 16,
                                  onTap: () => onDeleteImage(item.id),
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                ReorderableDragStartListener(
                                  index: idx,
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.sm,
                                    ),
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: AppColors.textMuted
                                          .withValues(alpha: 0.4),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: items.isEmpty ? AppSpacing.md : AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: isUploading ? null : onAddImage,
                            icon: Icon(
                              isUploading
                                  ? Icons.hourglass_empty_rounded
                                  : Icons.add_photo_alternate_rounded,
                              size: 16,
                            ),
                            label: Text(
                              isUploading
                                  ? context.l10n.uploading
                                  : context.l10n.addImageButton,
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _accent,
                              side: BorderSide(
                                color: _accent.withValues(alpha: 0.25),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _IconButton(
                        icon: Icons.edit_rounded,
                        onTap: onEdit,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      _IconButton(
                        icon: Icons.delete_outline_rounded,
                        color: AppColors.error,
                        onTap: onDelete,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    this.color = AppColors.textMuted,
    this.size = 18,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: color, size: size),
        ),
      ),
    );
  }
}
