import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/job_create_controller.dart';

class JobMediaUpload extends ConsumerStatefulWidget {
  const JobMediaUpload({super.key});

  @override
  ConsumerState<JobMediaUpload> createState() => _JobMediaUploadState();
}

class _JobMediaUploadState extends ConsumerState<JobMediaUpload> {
  static const _allowedMimeTypes = ['image/jpeg', 'image/png', 'image/webp'];

  final List<String> _selectedPaths = [];

  @override
  void initState() {
    super.initState();
    // Restore from draft
    final draft = ref.read(jobCreateControllerProvider.select((s) => s.draft));
    if (draft != null && draft.imagePaths.isNotEmpty) {
      _selectedPaths.addAll(draft.imagePaths);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPicking = ref.watch(
      jobCreateControllerProvider.select((s) => s.isPicking),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildUploadHero(isPicking, l10n),
        if (_selectedPaths.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _buildSelectedGrid(),
        ],
      ],
    );
  }

  Widget _buildUploadHero(bool isPicking, dynamic l10n) {
    final hasImages = _selectedPaths.isNotEmpty;
    final remaining = 5 - _selectedPaths.length;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: remaining > 0 ? _pickImages : null,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 22,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.addPhotoButton,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          hasImages
                              ? l10n.photosSelectedCount(_selectedPaths.length)
                              : l10n.photosHint,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PhotoCountBadge(count: _selectedPaths.length),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _UploadDropZone(
                isFull: remaining == 0,
                hasImages: hasImages,
                isPicking: isPicking,
                onTap: remaining > 0 ? _pickImages : null,
                l10n: l10n,
              ),
              if (hasImages) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        remaining > 0
                            ? l10n.morePhotosHint(remaining)
                            : l10n.maxPhotosReached,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _clearAll,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(l10n.clearAction),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _selectedPaths.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        return _buildImageTile(_selectedPaths[index], index + 1);
      },
    );
  }

  Widget _buildImageTile(String path, int index) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.textMuted,
                ),
              );
            },
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            ),
          ),
        ),
        Positioned(
          left: 6,
          bottom: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              '$index',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: () => _removeImage(path),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.62),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImages() async {
    final l10n = context.l10n;
    final picker = ImagePicker();
    ref.read(jobCreateControllerProvider.notifier).setPicking(true);
    try {
      final List<XFile> images = await picker.pickMultiImage(
        imageQuality: 75,
        maxWidth: 1080,
      );

      if (images.isEmpty) return;

      final List<String> newPaths = [];
      for (final image in images) {
        if (_selectedPaths.length + newPaths.length >= 5) break;

        final file = File(image.path);
        final sizeInBytes = await file.length();
        final sizeInMb = sizeInBytes / (1024 * 1024);

        if (sizeInMb > 10) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.fileTooBig10MB),
              ),
            );
          }
          continue;
        }

        final mimeType = lookupMimeType(image.path);
        if (mimeType == null || !_allowedMimeTypes.contains(mimeType)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.unsupportedFileType(mimeType ?? 'bilinmiyor'),
                ),
              ),
            );
          }
          continue;
        }

        newPaths.add(image.path);
      }

      if (newPaths.isNotEmpty) {
        setState(() => _selectedPaths.addAll(newPaths));
        _updateDraft();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoPickError(e.toString()))),
        );
      }
    } finally {
      if (mounted) {
        ref.read(jobCreateControllerProvider.notifier).setPicking(false);
      }
    }
  }

  void _removeImage(String path) {
    setState(() => _selectedPaths.remove(path));
    _updateDraft();
  }

  void _clearAll() {
    setState(() => _selectedPaths.clear());
    _updateDraft();
  }

  void _updateDraft() {
    final notifier = ref.read(jobCreateControllerProvider.notifier);
    notifier.updateDraft(
      (d) => d.copyWith(imagePaths: List<String>.from(_selectedPaths)),
    );
  }
}

class _UploadDropZone extends StatelessWidget {
  const _UploadDropZone({
    required this.isFull,
    required this.hasImages,
    required this.isPicking,
    required this.onTap,
    required this.l10n,
  });

  final bool isFull;
  final bool hasImages;
  final bool isPicking;
  final VoidCallback? onTap;
  final dynamic l10n;

  @override
  Widget build(BuildContext context) {
    final foreground = isFull ? AppColors.textMuted : AppColors.secondary;

    return InkWell(
      onTap: isPicking ? null : onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: isFull
              ? AppColors.border
              : AppColors.secondary.withValues(alpha: 0.45),
        ),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 116),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: isFull
                ? AppColors.surfaceVariant.withValues(alpha: 0.35)
                : AppColors.secondary.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isPicking) ...[
                const SizedBox(
                  width: 52,
                  height: 52,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.selectingPhotos,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
              ] else ...[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isFull ? Icons.check_rounded : Icons.add_rounded,
                    size: 30,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isFull
                      ? l10n.photosSelectedCount(5)
                      : hasImages
                      ? l10n.addMorePhotos
                      : l10n.pickPhoto,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.photoFormatInfo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoCountBadge extends StatelessWidget {
  const _PhotoCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        '$count/5',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 8.0;
    const dashGap = 6.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final radius = Radius.circular(AppRadius.md);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, radius));

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
