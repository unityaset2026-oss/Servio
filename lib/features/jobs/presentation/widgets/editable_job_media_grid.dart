import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/editable_job_image.dart';

class EditableJobMediaGrid extends StatelessWidget {
  const EditableJobMediaGrid({
    super.key,
    required this.images,
    required this.onAddImages,
    required this.onRemoveImage,
    this.maxImages = 5,
  });

  final List<EditableJobImage> images;
  final ValueChanged<List<String>> onAddImages;
  final ValueChanged<String> onRemoveImage;
  final int maxImages;

  @override
  Widget build(BuildContext context) {
    final activeImages = images.where((img) => !img.isMarkedForDeletion).toList();
    final remaining = maxImages - activeImages.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: images.length + (remaining > 0 ? 1 : 0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index < images.length) {
              final image = images[index];
              return _EditableImageTile(
                image: image,
                onRemove: () => onRemoveImage(image.id),
              );
            }
            return _AddImageTile(onTap: () => _pickImages(context));
          },
        ),
        if (remaining > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.morePhotosHint(remaining),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickImages(BuildContext context) async {
    final l10n = context.l10n;
    final picker = ImagePicker();
    try {
      final List<XFile> pickedFiles = await picker.pickMultiImage(
        imageQuality: 75,
        maxWidth: 1080,
      );

      if (pickedFiles.isEmpty) return;

      final activeCount = images.where((img) => !img.isMarkedForDeletion).length;
      final List<String> newPaths = [];
      for (final file in pickedFiles) {
        if (activeCount + newPaths.length >= maxImages) break;
        newPaths.add(file.path);
      }

      if (newPaths.isNotEmpty) {
        onAddImages(newPaths);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoPickError(e.toString()))),
        );
      }
    }
  }
}

class _EditableImageTile extends StatelessWidget {
  const _EditableImageTile({
    required this.image,
    required this.onRemove,
  });

  final EditableJobImage image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: image.isMarkedForDeletion ? 0.4 : 1.0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: image.sourceType == EditableJobImageSource.local
                ? Image.file(
                    File(image.localPath!),
                    fit: BoxFit.cover,
                  )
                : AppCachedImage(
                    imageUrl: image.url!,
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        if (image.isMarkedForDeletion)
          const Center(
            child: Icon(
              Icons.delete_forever_rounded,
              color: AppColors.error,
              size: 32,
            ),
          ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                image.isMarkedForDeletion
                    ? Icons.undo_rounded
                    : Icons.close_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
        if (image.sourceType == EditableJobImageSource.local && !image.isMarkedForDeletion)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Text(
                l10n.newBadge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddImageTile extends StatelessWidget {
  const _AddImageTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
              style: BorderStyle.solid,
            ),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_a_photo_outlined,
                color: AppColors.textMuted,
              ),
              SizedBox(height: 4),
              Text(
                'Ekle',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
