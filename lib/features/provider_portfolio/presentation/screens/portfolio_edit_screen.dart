import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../domain/portfolio_collection.dart';
import '../controllers/portfolio_controller.dart';
import '../widgets/portfolio_collection_card.dart';
import '../widgets/portfolio_collection_dialog.dart';
import '../widgets/portfolio_empty_state.dart';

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
        title: Text(context.l10n.deleteCollection),
        content: Text(
          context.l10n.deleteCollectionConfirmation(collection.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(context.l10n.delete),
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
        title: Text(context.l10n.deleteImage),
        content: Text(context.l10n.deleteImageConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(context.l10n.delete),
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
          PortfolioCollectionDialog(initialTitle: title, initialDescription: description),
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
            Text(context.l10n.portfolioTitle),
            if (hasContent)
              Text(
                context.l10n.collectionCountSummary(
                  state.collections.length,
                  totalImages,
                ),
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
              label: Text(context.l10n.newCollectionButton),
            )
          : null,
      body: state.isLoading && !hasContent
          ? const Center(child: CircularProgressIndicator())
          : !hasContent
              ? PortfolioEmptyState(onAdd: _createCollection)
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
                            child: PortfolioCollectionCard(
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
