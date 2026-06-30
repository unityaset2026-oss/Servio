import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/services/current_location_service.dart';
import '../../../../shared/widgets/location_picker_tile.dart';
import '../../../../shared/widgets/static_map_preview.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../catalog/presentation/controllers/customer_home_provider.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../controllers/emergency_request_controller.dart';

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
  final _budgetController = TextEditingController();
  double _radiusKm = 5.0;
  String? _autoLocationTranscript;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(emergencyRequestControllerProvider);

    // On success, invalidate related providers so Taleplerim reflects the new job.
    ref.listen<EmergencyRequestState>(emergencyRequestControllerProvider, (
      previous,
      next,
    ) {
      if (next.createdJob != null && previous?.createdJob == null) {
        ref.invalidate(jobControllerProvider);
        ref.invalidate(customerHomeDataProvider);
        final currentUserId =
            ref.read(authControllerProvider).session?.user.id;
        if (currentUserId != null) {
          ref.invalidate(profileViewProvider(currentUserId));
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Acil çağrın oluşturuldu, en yakın ustalar '
              'bilgilendiriliyor.',
            ),
            backgroundColor: AppColors.tertiary,
          ),
        );
        ref.read(emergencyRequestControllerProvider.notifier).reset();
        if (mounted) context.go(RoutePaths.home);
      }
    });

    // Populate text controllers when voice analysis fills form.
    ref.listen<EmergencyRequestState>(emergencyRequestControllerProvider, (
      previous,
      next,
    ) {
      if (next.voiceTranscript != null &&
          previous?.voiceTranscript != next.voiceTranscript) {
        if (_titleController.text != next.title) {
          _titleController.text = next.title;
        }
        if (_descController.text != next.description) {
          _descController.text = next.description;
        }
        if (next.budgetMax != null) {
          final budgetText =
              next.budgetMax!.truncateToDouble() == next.budgetMax
              ? next.budgetMax!.toInt().toString()
              : next.budgetMax.toString();
          if (_budgetController.text != budgetText) {
            _budgetController.text = budgetText;
          }
        } else if (previous?.budgetMax != null && next.budgetMax == null) {
          _budgetController.clear();
        }

        if (next.latitude == null &&
            next.longitude == null &&
            _autoLocationTranscript != next.voiceTranscript) {
          _autoLocationTranscript = next.voiceTranscript;
          unawaited(_fillCurrentLocationFromGps(next.voiceTranscript!));
        }
      }
    });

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

            // ---- Voice Recorder ----
            const _VoiceRecorder(),
            const SizedBox(height: AppSpacing.md),

            // ---- Category ----
            _CategoryPicker(
              selectedId: state.selectedCategoryId,
              selectedName: state.selectedCategoryName,
              needsConfirmation: state.categoryNeedsConfirmation,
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

            // ---- Budget ----
            TextFormField(
              controller: _budgetController,
              decoration: const InputDecoration(
                labelText: 'Bütçe (TL)',
                hintText: 'örn: 2500',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monetization_on_outlined),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) {
                final amount = double.tryParse(v);
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setBudget(max: amount);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // ---- Location ----
            const _EmergencyLocationPicker(),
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

            // ---- Transcript ----
            if (state.voiceTranscript != null &&
                state.voiceTranscript!.isNotEmpty) ...[
              _TranscriptBox(transcript: state.voiceTranscript!),
              const SizedBox(height: AppSpacing.md),
            ],

            // ---- Warnings ----
            if (state.voiceWarnings.isNotEmpty) ...[
              _WarningList(warnings: state.voiceWarnings),
              const SizedBox(height: AppSpacing.md),
            ],

            // ---- Voice Error ----
            if (state.voiceErrorMessage != null) ...[
              _ErrorBanner(message: state.voiceErrorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],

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
              label: Text(
                state.submitting ? 'Gönderiliyor...' : 'Acil Çağrıyı Başlat',
              ),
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

  Future<void> _fillCurrentLocationFromGps(String transcript) async {
    final notifier = ref.read(emergencyRequestControllerProvider.notifier);
    final current = ref.read(emergencyRequestControllerProvider);
    if (current.latitude != null || current.longitude != null) return;

    notifier.setCurrentLocationLookupInProgress();

    try {
      final location = await ref
          .read(currentLocationServiceProvider)
          .getCurrentLocation();
      if (!mounted) return;

      final latest = ref.read(emergencyRequestControllerProvider);
      if (latest.voiceTranscript != transcript ||
          latest.latitude != null ||
          latest.longitude != null) {
        return;
      }

      notifier.setLocation(
        latitude: location.latitude,
        longitude: location.longitude,
        city: location.city,
        district: location.district,
        address: location.address,
      );
    } on CurrentLocationException catch (e) {
      if (!mounted) return;
      notifier.setCurrentLocationError(e.message);
    } catch (_) {
      if (!mounted) return;
      notifier.setCurrentLocationError(
        'Konum alınamadı. Haritadan manuel seçim yapabilirsiniz.',
      );
    }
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
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 32),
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
    this.needsConfirmation = false,
  });

  final String? selectedId;
  final String? selectedName;
  final void Function(String id, String name) onSelected;
  final bool needsConfirmation;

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
          color: selectedName != null ? AppColors.text : AppColors.textMuted,
        ),
      ),
      subtitle: Text(
        needsConfirmation
            ? 'Kategori net algılanamadı, lütfen kontrol edin.'
            : 'Hangi alanda acil yardıma ihtiyacınız var?',
        style: theme.textTheme.bodySmall?.copyWith(
          color: needsConfirmation ? AppColors.warning : AppColors.textMuted,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: needsConfirmation ? AppColors.warning : AppColors.border,
        ),
      ),
      onTap: () async {
        final categories = categoriesAsync.valueOrNull;
        if (categories == null || categories.isEmpty) {
          return;
        }
        final result = await showDialog<({String id, String name})>(
          context: context,
          builder: (_) => _CategoryDialog(categories: categories),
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
    if (lower.contains('kilit') ||
        lower.contains('çilingir') ||
        lower.contains('locksmith')) {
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
                Navigator.of(context).pop((id: cat.id, name: cat.name));
              },
            );
          },
        ),
      ),
    );
  }
}

class _EmergencyLocationPicker extends ConsumerWidget {
  const _EmergencyLocationPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(emergencyRequestControllerProvider);

    final selected = (state.latitude != null && state.longitude != null)
        ? LocationResult(
            latitude: state.latitude!,
            longitude: state.longitude!,
            city: state.city,
            district: state.district,
            address: state.address,
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationPickerTile(
          selected: selected,
          required: true,
          pickerRoute: RoutePaths.emergencyLocationPicker,
          onSelected: (result) {
            ref
                .read(emergencyRequestControllerProvider.notifier)
                .setLocation(
                  latitude: result.latitude,
                  longitude: result.longitude,
                  city: result.city,
                  district: result.district,
                  address: result.address,
                );
          },
        ),
        if (state.locatingCurrentLocation) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'GPS konumu alınıyor...',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
        if (state.locationErrorMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            state.locationErrorMessage!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: StaticMapPreview(
              latitude: selected.latitude,
              longitude: selected.longitude,
              height: 140,
              city: selected.city,
              district: selected.district,
              address: selected.address,
            ),
          ),
        ],
      ],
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
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceRecorder extends ConsumerStatefulWidget {
  const _VoiceRecorder();

  @override
  ConsumerState<_VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends ConsumerState<_VoiceRecorder> {
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsedSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emergencyRequestControllerProvider);
    final controller = ref.read(emergencyRequestControllerProvider.notifier);

    if (state.recording && _timer == null) {
      _startTimer();
    } else if (!state.recording && _timer != null) {
      _stopTimer();
    }

    if (state.analyzingVoice) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.infoBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.infoBorder),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Talep analiz ediliyor...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    if (state.recording) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  _formatDuration(_elapsedSeconds),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Kayıt yapılıyor...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => controller.cancelVoiceRecording(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('İptal'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => controller.stopAndAnalyzeVoice(),
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: const Text('Durdur'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: state.submitting ? null : () => controller.beginRecording(),
      icon: const Icon(Icons.mic_rounded),
      label: const Text('Sesli Talep Oluştur'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondary,
        side: const BorderSide(color: AppColors.secondary),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}

class _TranscriptBox extends StatelessWidget {
  const _TranscriptBox({required this.transcript});

  final String transcript;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.translate_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: AppSpacing.xxs),
              Text(
                'Sesli ifade:',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            transcript,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _WarningList extends StatelessWidget {
  const _WarningList({required this.warnings});

  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      warning,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.warning),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
