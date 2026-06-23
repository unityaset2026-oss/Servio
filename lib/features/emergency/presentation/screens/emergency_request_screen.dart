import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../controllers/emergency_request_controller.dart';
import 'emergency_location_picker_screen.dart';

class EmergencyRequestScreen extends ConsumerStatefulWidget {
  const EmergencyRequestScreen({super.key});

  @override
  ConsumerState<EmergencyRequestScreen> createState() =>
      _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState
    extends ConsumerState<EmergencyRequestScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  double _radiusKm = 5.0;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(emergencyRequestControllerProvider);

    // On success, navigate to success screen then back to home.
    ref.listen<EmergencyRequestState>(
      emergencyRequestControllerProvider,
      (previous, next) {
        if (next.createdJob != null && previous?.createdJob == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Acil çağrın oluşturuldu, en yakın ustalar '
                  'bilgilendiriliyor.'),
              backgroundColor: AppColors.tertiary,
            ),
          );
          ref.read(emergencyRequestControllerProvider.notifier).reset();
          if (mounted) context.go(RoutePaths.home);
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acil Servis Çağrısı'),
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- Header ----
            _EmergencyHeader(theme: theme),
            const SizedBox(height: AppSpacing.lg),

            // ---- Category ----
            _CategoryPicker(
              selectedId: state.selectedCategoryId,
              selectedName: state.selectedCategoryName,
              onSelected: (id, name) {
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setCategory(id, name);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- Title ----
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Sorun nedir?',
                hintText: 'örn: Su borusu patladı',
                border: OutlineInputBorder(),
              ),
              maxLength: 80,
              onChanged: (v) {
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setTitle(v);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- Description ----
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Açıklama (isteğe bağlı)',
                hintText: 'Kısa bir açıklama ekleyin',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: 280,
              onChanged: (v) {
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setDescription(v);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- Location ----
            _LocationRow(
              hasLocation: state.latitude != null && state.longitude != null,
              onTap: () async {
                final result =
                    await context.push<EmergencyLocationResult>(
                  RoutePaths.emergencyLocationPicker,
                );
                if (result != null && mounted) {
                  ref
                      .read(emergencyRequestControllerProvider.notifier)
                      .setLocation(
                        latitude: result.latitude,
                        longitude: result.longitude,
                        city: result.city,
                        district: result.district,
                        address: result.address,
                      );
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- Radius ----
            _RadiusSlider(
              value: _radiusKm,
              onChanged: (v) {
                setState(() => _radiusKm = v);
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setRadius(v);
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            // ---- Error ----
            if (state.errorMessage != null) ...[
              _ErrorBanner(message: state.errorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],

            // ---- Submit ----
            FilledButton.icon(
              onPressed: state.canSubmit
                  ? () => ref
                      .read(emergencyRequestControllerProvider.notifier)
                      .submit()
                  : null,
              icon: state.submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    )
                  : const Icon(Icons.bolt_rounded),
              label: Text(state.submitting
                  ? 'Gönderiliyor...'
                  : 'Acil Çağrıyı Başlat'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _EmergencyHeader extends StatelessWidget {
  const _EmergencyHeader({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded,
              color: AppColors.secondary, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Acil servis çağrısı en yakın ustalara anında iletilir. '
              'Lütfen doğru konum seçtiğinizden emin olun.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker({
    required this.selectedId,
    required this.selectedName,
    required this.onSelected,
  });

  final String? selectedId;
  final String? selectedName;
  final void Function(String id, String name) onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.category_rounded, color: AppColors.secondary),
      title: Text(
        selectedName ?? 'Kategori Seçin',
        style: theme.textTheme.bodyLarge?.copyWith(
          color:
              selectedName != null ? AppColors.text : AppColors.textMuted,
        ),
      ),
      subtitle: const Text('Hangi alanda acil yardıma ihtiyacınız var?'),
      trailing: const Icon(Icons.chevron_right_rounded),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      onTap: () async {
        final categories = categoriesAsync.valueOrNull;
        if (categories == null || categories.isEmpty) {
          return;
        }
        final result = await showDialog<({String id, String name})>(
          context: context,
          builder: (_) => _CategoryDialog(
            categories: categories,
          ),
        );
        if (result != null) {
          onSelected(result.id, result.name);
        }
      },
    );
  }
}

class _CategoryDialog extends StatelessWidget {
  const _CategoryDialog({required this.categories});

  final List<Category> categories;

  IconData _iconForCategory(String name, String slug) {
    final lower = '$name$slug'.toLowerCase();
    if (lower.contains('tesisat') || lower.contains('plumbing')) {
      return Icons.plumbing_rounded;
    }
    if (lower.contains('elektrik') || lower.contains('electrical')) {
      return Icons.bolt_rounded;
    }
    if (lower.contains('boya') || lower.contains('paint')) {
      return Icons.format_paint_rounded;
    }
    if (lower.contains('temizlik') || lower.contains('clean')) {
      return Icons.cleaning_services_rounded;
    }
    if (lower.contains('mobilya') || lower.contains('furniture')) {
      return Icons.chair_rounded;
    }
    if (lower.contains('kilit') || lower.contains('çilingir') || lower.contains('locksmith')) {
      return Icons.vpn_key_rounded;
    }
    return Icons.handyman_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kategori Seç'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return ListTile(
              leading: Icon(
                _iconForCategory(cat.name, cat.slug),
                color: AppColors.secondary,
              ),
              title: Text(cat.name),
              onTap: () {
                Navigator.of(context).pop(
                  (id: cat.id, name: cat.name),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.hasLocation, required this.onTap});

  final bool hasLocation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        hasLocation ? Icons.location_on_rounded : Icons.location_off_rounded,
        color: hasLocation ? AppColors.tertiary : AppColors.textMuted,
      ),
      title: Text(
        hasLocation ? 'Konum Seçildi' : 'Konum Seç (Zorunlu)',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: hasLocation ? AppColors.tertiary : AppColors.text,
        ),
      ),
      subtitle: Text(
        hasLocation
            ? 'Konumunuz başarıyla alındı'
            : 'GPS ile mevcut konumunuzu alın',
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: hasLocation ? AppColors.tertiary : AppColors.border,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _RadiusSlider extends StatelessWidget {
  const _RadiusSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Usta Arama Mesafesi: ${value.toStringAsFixed(1)} km',
          style: theme.textTheme.bodyMedium,
        ),
        Slider(
          value: value,
          min: 1,
          max: 20,
          divisions: 19,
          activeColor: AppColors.secondary,
          label: '${value.toStringAsFixed(0)} km',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
