import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../controllers/portfolio_controller.dart';

class PortfolioEditScreen extends ConsumerStatefulWidget {
  const PortfolioEditScreen({required this.providerId, super.key});

  final String providerId;

  @override
  ConsumerState<PortfolioEditScreen> createState() => _PortfolioEditScreenState();
}

class _PortfolioEditScreenState extends ConsumerState<PortfolioEditScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(portfolioControllerProvider.notifier).loadPortfolio(widget.providerId);
    });
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1920,
    );

    if (image == null) return;

    await ref.read(portfolioControllerProvider.notifier).uploadPortfolioImage(
      providerId: widget.providerId,
      file: File(image.path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(portfolioControllerProvider);
    final notifier = ref.read(portfolioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Portfolyo Yönetimi')),
      body: state.isLoading && state.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
              ),
              itemCount: state.items.length + 1,
              itemBuilder: (context, index) {
                if (index < state.items.length) {
                  final item = state.items[index];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      AppCachedImage(
                        imageUrl: item.imageUrl,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => notifier.deleteItem(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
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
                return _AddPortfolioTile(
                  onTap: _pickAndUpload,
                  isUploading: state.isUploading,
                );
              },
            ),
    );
  }
}

class _AddPortfolioTile extends StatelessWidget {
  const _AddPortfolioTile({required this.onTap, this.isUploading = false});

  final VoidCallback onTap;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: isUploading ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isUploading
                  ? const CircularProgressIndicator()
                  : const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.textMuted,
                    ),
              const SizedBox(height: 4),
              Text(
                isUploading ? 'Yükleniyor...' : 'Ekle',
                style: const TextStyle(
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
