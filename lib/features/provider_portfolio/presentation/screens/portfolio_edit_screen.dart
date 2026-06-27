import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/portfolio_collection.dart';
import '../../domain/portfolio_item.dart';
import '../controllers/portfolio_controller.dart';

class PortfolioEditScreen extends ConsumerStatefulWidget {
  const PortfolioEditScreen({required this.providerId, super.key});

  final String providerId;

  @override
  ConsumerState<PortfolioEditScreen> createState() =>
      _PortfolioEditScreenState();
}

class _PortfolioEditScreenState extends ConsumerState<PortfolioEditScreen> {
  String? _expandedCollectionId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(portfolioControllerProvider.notifier)
          .loadPortfolio(widget.providerId);
    });
  }

  Future<void> _createCollection() async {
    final result = await _showCollectionDialog();
    if (result == null || !mounted) return;

    await ref.read(portfolioControllerProvider.notifier).createCollection(
          providerId: widget.providerId,
          title: result.title,
          description: result.description,
        );
  }

  Future<void> _editCollection(PortfolioCollection collection) async {
    final result = await _showCollectionDialog(
      title: collection.title,
      description: collection.description,
    );
    if (result == null || !mounted) return;

    await ref.read(portfolioControllerProvider.notifier).updateCollection(
          collectionId: collection.id,
          title: result.title,
          description: result.description,
        );
  }

  Future<void> _deleteCollection(PortfolioCollection collection) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Koleksiyonu Sil'),
        content: Text(
          '"${collection.title}" koleksiyonu ve içindeki tüm görseller '
          'kalıcı olarak silinecek. Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(portfolioControllerProvider.notifier)
          .deleteCollection(collection.id);
    }
  }

  Future<void> _addImage(String collectionId) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1080,
    );
    if (image == null || !mounted) return;

    if (!mounted) return;
    await ref.read(portfolioControllerProvider.notifier).addImageToCollection(
          providerId: widget.providerId,
          collectionId: collectionId,
          file: File(image.path),
        );
  }

  Future<void> _deleteImage(String itemId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Görseli Sil'),
        content: const Text('Bu görsel kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(portfolioControllerProvider.notifier).deleteImage(itemId);
    }
  }

  Future<({String title, String? description})?> _showCollectionDialog({
    String? title,
    String? description,
  }) async {
    return showDialog<({String title, String? description})>(
      context: context,
      builder: (ctx) =>
          _CollectionDialog(initialTitle: title, initialDescription: description),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(portfolioControllerProvider);
    final notifier = ref.read(portfolioControllerProvider.notifier);

    ref.listen(portfolioControllerProvider, (prev, next) {
      if (next.failure != null && prev?.failure != next.failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final hasContent = state.collections.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolyo Yönetimi'),
        actions: [
          TextButton.icon(
            onPressed: _createCollection,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Ekle'),
          ),
        ],
      ),
      body: state.isLoading && !hasContent
          ? const Center(child: CircularProgressIndicator())
          : !hasContent
              ? _CollectionEmptyState(onAdd: _createCollection)
              : Column(
                  children: [
                    if (state.isUploading) const LinearProgressIndicator(),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: state.collections.length,
                        onReorder: (oldIndex, newIndex) {
                          notifier.reorderCollections(oldIndex, newIndex);
                        },
                        proxyDecorator: (child, index, animation) {
                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final scale =
                                  1.0 + (animation.value * 0.03);
                              return Transform.scale(
                                scale: scale,
                                child: Material(
                                  elevation: 4,
                                  shadowColor: AppColors.primary
                                      .withValues(alpha: 0.2),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  child: child,
                                ),
                              );
                            },
                            child: child,
                          );
                        },
                        itemBuilder: (context, index) {
                          final collection = state.collections[index];
                          final items =
                              state.itemsByCollection[collection.id] ?? [];
                          final isExpanded =
                              _expandedCollectionId == collection.id;

                          return Padding(
                            key: ValueKey(collection.id),
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: _CollectionCard(
                              collection: collection,
                              items: items,
                              isExpanded: isExpanded,
                              isUploading: state.isUploading,
                              onTap: () {
                                setState(() {
                                  _expandedCollectionId =
                                      isExpanded ? null : collection.id;
                                });
                              },
                              onEdit: () => _editCollection(collection),
                              onDelete: () => _deleteCollection(collection),
                              onAddImage: () => _addImage(collection.id),
                              onDeleteImage: _deleteImage,
                              onReorderImages: (oldIdx, newIdx) {
                                notifier.reorderCollectionImages(
                                  collectionId: collection.id,
                                  oldIndex: oldIdx,
                                  newIndex: newIdx,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}


class _CollectionDialog extends StatefulWidget {
  const _CollectionDialog({this.initialTitle, this.initialDescription});

  final String? initialTitle;
  final String? initialDescription;

  @override
  State<_CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<_CollectionDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descriptionController =
        TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTitle != null;
    return AlertDialog(
      title: Text(isEditing ? 'Koleksiyonu Düzenle' : 'Yeni Koleksiyon'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Başlık *',
              hintText: 'örn. Salon tadilatı',
            ),
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            autofocus: !isEditing,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Açıklama',
              hintText: 'Kısa bir açıklama ekleyin',
            ),
            maxLength: 300,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleController.text.trim();
            if (title.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Başlık zorunludur'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              return;
            }
            Navigator.of(context).pop((
              title: title,
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
            ));
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}


class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.collection,
    required this.items,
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
  final bool isExpanded;
  final bool isUploading;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddImage;
  final void Function(String itemId) onDeleteImage;
  final void Function(int oldIndex, int newIndex) onReorderImages;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(AppRadius.lg),
                bottom: Radius.circular(isExpanded ? 0 : AppRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Center(
                        child: Text(
                          '${items.length}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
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
                            ),
                          ),
                          if (collection.description != null &&
                              collection.description!.trim().isNotEmpty)
                            Text(
                              collection.description!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                        const SizedBox(width: AppSpacing.xxs),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textMuted,
                          size: 22,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) ...[
            Container(
              height: 1,
              color: AppColors.divider.withValues(alpha: 0.3),
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: Text(
                    'Henüz görsel eklenmemiş',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.sm),
                itemCount: items.length,
                onReorder: onReorderImages,
                proxyDecorator: (child, index, animation) {
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      final scale = 1.0 + (animation.value * 0.04);
                      return Transform.scale(
                        scale: scale,
                        child: Material(
                          elevation: 4,
                          shadowColor:
                              AppColors.primary.withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                          child: child,
                        ),
                      );
                    },
                    child: child,
                  );
                },
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    key: ValueKey(item.id),
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: AppCachedImage(
                                imageUrl: item.imageUrl,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Görsel ${index + 1}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          _IconButton(
                            icon: Icons.close_rounded,
                            color: AppColors.error,
                            size: 16,
                            onTap: () => onDeleteImage(item.id),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(
                            Icons.drag_handle_rounded,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ),
                    ),
                  );
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: isUploading ? null : onAddImage,
                  icon: Icon(
                    isUploading ? Icons.hourglass_empty_rounded : Icons.add_photo_alternate_rounded,
                    size: 18,
                  ),
                  label: Text(isUploading ? 'Yükleniyor...' : 'Görsel Ekle'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ),
          ],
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
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: color, size: size),
        ),
      ),
    );
  }
}


class _CollectionEmptyState extends StatelessWidget {
  const _CollectionEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: const Icon(
                Icons.collections_bookmark_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Henüz portfolyo eklenmemiş',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Çalışmalarınızı koleksiyonlar halinde düzenleyin.\nHer koleksiyona birden fazla görsel ekleyebilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('İlk Koleksiyonu Oluştur'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
