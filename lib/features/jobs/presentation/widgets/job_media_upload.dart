import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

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
  final List<String> _selectedPaths = [];

  @override
  void initState() {
    super.initState();
    // Restore from draft
    final draft = ref.read(
      jobCreateControllerProvider.select((s) => s.draft),
    );
    if (draft != null && draft.imagePaths.isNotEmpty) {
      _selectedPaths.addAll(draft.imagePaths);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _buildSectionCard(
      icon: Icons.add_photo_alternate_outlined,
      title: 'Fotoğraf Ekle',
      children: [
        const Text(
          'İşin durumunu gösteren fotoğraflar ekleyin. En fazla 5 adet.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ..._selectedPaths.map((path) => _buildImageTile(path)),
            if (_selectedPaths.length < 5) _buildAddButton(),
          ],
        ),
        if (_selectedPaths.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text(
                'Tümünü Kaldır',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImageTile(String path) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.file(
            File(path),
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 100,
                height: 100,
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
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => _removeImage(path),
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: _pickImages,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.border,
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 32, color: AppColors.primary.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Fotoğraf Ekle',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    try {
      final List<XFile> images = await picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1920,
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
              const SnackBar(content: Text('Dosya boyutu 10MB\'dan büyük olamaz.')),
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
          SnackBar(content: Text('Fotoğraf seçilirken hata oluştu: $e')),
        );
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
    final notifier = ref.read(
      jobCreateControllerProvider.notifier,
    );
    notifier.updateDraft(
      (d) => d.copyWith(imagePaths: List<String>.from(_selectedPaths)),
    );
  }
}

Widget _buildSectionCard({
  required IconData icon,
  required String title,
  required List<Widget> children,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surface,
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
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: AppColors.secondary),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Fotoğraf veya Video Ekle',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}
