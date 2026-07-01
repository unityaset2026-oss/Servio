import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/services/current_location_service.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../jobs/presentation/controllers/job_providers.dart';
import '../../../catalog/presentation/controllers/customer_home_provider.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../controllers/emergency_request_controller.dart';
import '../widgets/emergency_header.dart';
import '../widgets/emergency_category_picker.dart';
import '../widgets/emergency_location_picker.dart';
import '../widgets/emergency_radius_selector.dart';
import '../widgets/emergency_error_banner.dart';
import '../widgets/emergency_voice_recorder.dart';
import '../widgets/emergency_transcript_box.dart';
import '../widgets/emergency_warning_list.dart';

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
    final state = ref.watch(emergencyRequestControllerProvider);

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
            const EmergencyHeader(),
            const SizedBox(height: AppSpacing.lg),

            const EmergencyVoiceRecorder(),
            const SizedBox(height: AppSpacing.md),

            EmergencyCategoryPicker(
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

            const EmergencyLocationPicker(),
            const SizedBox(height: AppSpacing.md),

            EmergencyRadiusSlider(
              value: _radiusKm,
              onChanged: (v) {
                setState(() => _radiusKm = v);
                ref
                    .read(emergencyRequestControllerProvider.notifier)
                    .setRadius(v);
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            if (state.voiceTranscript != null &&
                state.voiceTranscript!.isNotEmpty) ...[
              EmergencyTranscriptBox(transcript: state.voiceTranscript!),
              const SizedBox(height: AppSpacing.md),
            ],

            if (state.voiceWarnings.isNotEmpty) ...[
              EmergencyWarningList(warnings: state.voiceWarnings),
              const SizedBox(height: AppSpacing.md),
            ],

            if (state.voiceErrorMessage != null) ...[
              EmergencyErrorBanner(message: state.voiceErrorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],

            if (state.errorMessage != null) ...[
              EmergencyErrorBanner(message: state.errorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],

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
