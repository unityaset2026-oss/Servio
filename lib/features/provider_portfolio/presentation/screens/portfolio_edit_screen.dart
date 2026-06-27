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

    if (!mounted) return;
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

    if (!mounted) return;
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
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
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: const Text('Görseli Sil'),
        content: const Text('Bu görsel kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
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
    final totalImages = state.itemsByCollection.values
        .fold<int>(0, (sum, items) => sum + items.length);

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Portfolyo'),
            if (hasContent)
              Text(
                '${state.collections.length} koleksiyon · $totalImages görsel',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted.withValues(alpha: 0.8),
                ),
              ),
          ],
        ),
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: hasContent
          ? FloatingActionButton.extended(
              onPressed: _createCollection,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Yeni Koleksiyon'),
            )
          : null,
      body: state.isLoading && !hasContent
          ? const Center(child: CircularProgressIndicator())
          : !hasContent
              ? _CollectionEmptyState(onAdd: _createCollection)
              : Column(
                  children: [
                    if (state.isUploading)
                      const LinearProgressIndicator(
                        minHeight: 2,
                        backgroundColor: Colors.transparent,
                      ),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.sm,
                          AppSpacing.md,
                          100,
                        ),
                        itemCount: state.collections.length,
                        onReorder: (oldIndex, newIndex) {
                          notifier.reorderCollections(oldIndex, newIndex);
                        },
                        buildDefaultDragHandles: false,
                        proxyDecorator: (child, index, animation) {
                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final scale =
                                  1.0 + (animation.value * 0.025);
                              final elevation =
                                  (animation.value * 8);
                              return Transform.scale(
                                scale: scale,
                                child: Material(
                                  elevation: elevation,
                                  shadowColor: AppColors.primary
                                      .withValues(alpha: 0.15),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xl),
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
                              index: index,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        0,
      ),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  AppColors.primary.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              isEditing ? Icons.edit_rounded : Icons.create_new_folder_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEditing ? 'Koleksiyonu Düzenle' : 'Yeni Koleksiyon',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEditing
                      ? 'Başlık ve açıklamayı güncelleyin'
                      : 'Çalışmanıza bir başlık verin',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        0,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Başlık',
              hintText: 'örn. Salon tadilatı',
              filled: true,
              fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
            ),
            textCapitalization: TextCapitalization.sentences,
            autofocus: !isEditing,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Açıklama',
              hintText: 'İsteğe bağlı kısa açıklama',
              filled: true,
              fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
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
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: Text(isEditing ? 'Güncelle' : 'Koleksiyon Oluştur'),
          ),
        ),
      ],
    );
  }
}


class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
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
                            'görsel',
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
                                        'Görsel ${idx + 1}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Sıra: ${idx + 1}/${items.length}',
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
                              isUploading ? 'Yükleniyor...' : 'Görsel Ekle',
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
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.05),
                    AppColors.primary.withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Icon(
                Icons.auto_awesome_mosaic_rounded,
                size: 38,
                color: AppColors.primary.withValues(alpha: 0.45),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text(
              'Portfolyonuzu oluşturun',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Çalışmalarınızı koleksiyonlar halinde düzenleyin.\nHer koleksiyona birden fazla görsel ekleyebilir,\nsürükleyerek sıralayabilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary.withValues(alpha: 0.85),
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('İlk Koleksiyonu Oluştur'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md + 4,
                ),
                minimumSize: const Size.fromHeight(50),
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
