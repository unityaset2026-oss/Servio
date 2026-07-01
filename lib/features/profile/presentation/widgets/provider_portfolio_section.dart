import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';

class ProviderPortfolioSection extends StatelessWidget {
  const ProviderPortfolioSection({
    super.key,
    required this.collections,
    required this.itemsByCollection,
    required this.providerProfileId,
  });

  final List<PortfolioCollection> collections;
  final Map<String, List<PortfolioItem>> itemsByCollection;
  final String? providerProfileId;

  @override
  Widget build(BuildContext context) {
    return collections.isEmpty
        ? _PortfolioEmptyPlaceholder(
            onTap: () {
              context.push(
                RoutePaths.portfolioEdit,
                extra: providerProfileId,
              );
            },
          )
        : _PortfolioGallery(
            collections: collections,
            itemsByCollection: itemsByCollection,
            onTapCollection: (collection, images) {
              if (images.isNotEmpty) {
                _openPortfolioViewer(context, images, 0);
              }
            },
            onManage: () {
              context.push(
                RoutePaths.portfolioEdit,
                extra: providerProfileId,
              );
            },
          );
  }
}

class _PortfolioGallery extends StatelessWidget {
  const _PortfolioGallery({
    required this.collections,
    required this.itemsByCollection,
    required this.onTapCollection,
    required this.onManage,
  });

  final List<PortfolioCollection> collections;
  final Map<String, List<PortfolioItem>> itemsByCollection;
  final void Function(PortfolioCollection, List<PortfolioItem>) onTapCollection;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: collections.map((collection) {
            final images = itemsByCollection[collection.id] ?? [];
            return _PortfolioGridCard(
              collection: collection,
              images: images,
              onTap: () => onTapCollection(collection, images),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onManage,
            icon: const Icon(Icons.edit_rounded, size: 16),
            label: const Text('Portfolyoyu Yönet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PortfolioGridCard extends StatelessWidget {
  const _PortfolioGridCard({
    required this.collection,
    required this.images,
    required this.onTap,
  });

  final PortfolioCollection collection;
  final List<PortfolioItem> images;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth =
        (screenWidth - AppSpacing.lg * 2 - AppSpacing.md * 2 - AppSpacing.sm) /
        2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardWidth,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Container(
                    color: AppColors.surfaceVariant,
                    child: images.isNotEmpty
                        ? AppCachedImage(
                            imageUrl: images.first.imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 28,
                              color: AppColors.textMuted.withValues(alpha: 0.4),
                            ),
                          ),
                  ),
                ),
                if (images.length > 1)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Text(
                      collection.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (collection.description != null &&
                collection.description!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Text(
                  collection.description!.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              )
            else
              const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}

class _PortfolioEmptyPlaceholder extends StatelessWidget {
  const _PortfolioEmptyPlaceholder({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(
            Icons.photo_camera_outlined,
            size: 24,
            color: AppColors.primary.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Henüz portfolyo eklenmemiş',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Yaptığınız işleri görsellerle sergileyerek\nmüşterilerinize güven verin.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary.withValues(alpha: 0.8),
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
            label: const Text('Portfolyo Oluştur'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _openPortfolioViewer(
  BuildContext context,
  List<PortfolioItem> items,
  int initialIndex,
) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black87,
      pageBuilder: (context, _, _) =>
          _PortfolioViewer(items: items, initialIndex: initialIndex),
    ),
  );
}

class _PortfolioViewer extends StatefulWidget {
  const _PortfolioViewer({required this.items, required this.initialIndex});

  final List<PortfolioItem> items;
  final int initialIndex;

  @override
  State<_PortfolioViewer> createState() => _PortfolioViewerState();
}

class _PortfolioViewerState extends State<_PortfolioViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${_currentIndex + 1} / ${widget.items.length}',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.items.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final current = widget.items[index];
          return InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: AppCachedImage(
                imageUrl: current.imageUrl,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
      bottomSheet: (item.title != null || item.description != null)
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.title != null && item.title!.trim().isNotEmpty)
                      Text(
                        item.title!.trim(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    if (item.description != null &&
                        item.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.description!.trim(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
