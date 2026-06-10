import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../domain/talep_step.dart';
import '../controllers/job_providers.dart';
import '../controllers/talep_olusturma_controller.dart';
import '../widgets/talep_butce_tarih.dart';
import '../widgets/talep_detaylar.dart';
import '../widgets/talep_kategori_secimi.dart';
import '../widgets/talep_konum.dart';
import '../widgets/talep_medya_yukleme.dart';
import '../widgets/talep_ozet_onay.dart';
import '../widgets/talep_shell.dart';
import '../widgets/talep_step_header.dart';

class TalepOlusturmaScreen extends ConsumerStatefulWidget {
  const TalepOlusturmaScreen({super.key});

  @override
  ConsumerState<TalepOlusturmaScreen> createState() =>
      _TalepOlusturmaScreenState();
}

class _TalepOlusturmaScreenState extends ConsumerState<TalepOlusturmaScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(talepOlusturmaControllerProvider);
    final totalSteps = TalepStep.values.length;

    return TalepShell(
      fallbackRoute: RoutePaths.home,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TalepStepHeader(
              currentStep: state.currentStep.index + 1,
              totalSteps: totalSteps,
              title: _titleForStep(state.currentStep),
              subtitle: _subtitleForStep(state.currentStep),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildStepContent(state.currentStep),
            const SizedBox(height: AppSpacing.xl),
            _buildBottomButtons(state.currentStep, state.isSubmitting),
          ],
        ),
      ),
    );
  }

  String _titleForStep(TalepStep step) {
    return switch (step) {
      TalepStep.kategori => 'Kategori Seçimi',
      TalepStep.detaylar => 'İş Detayları',
      TalepStep.konum => 'Konum Bilgisi',
      TalepStep.medya => 'Fotoğraf Ekle',
      TalepStep.butceTarih => 'Bütçe ve Tarih',
      TalepStep.ozetOnay => 'Özet ve Onay',
    };
  }

  String _subtitleForStep(TalepStep step) {
    return switch (step) {
      TalepStep.kategori => 'Hangi alanda hizmete ihtiyacınız var?',
      TalepStep.detaylar => 'İşinizin başlığını ve detaylarını girin.',
      TalepStep.konum => 'Hizmetin verileceği konumu belirtin.',
      TalepStep.medya => 'İşle ilgili fotoğraflar ekleyebilirsiniz.',
      TalepStep.butceTarih => 'Bütçe aralığı ve tercih ettiğiniz tarihi girin.',
      TalepStep.ozetOnay => 'Göndermeden önce bilgilerinizi kontrol edin.',
    };
  }

  Widget _buildStepContent(TalepStep step) {
    return switch (step) {
      TalepStep.kategori => const TalepKategoriSecimi(),
      TalepStep.detaylar => const TalepDetaylar(),
      TalepStep.konum => const TalepKonum(),
      TalepStep.medya => const TalepMedyaYukleme(),
      TalepStep.butceTarih => const TalepButceTarih(),
      TalepStep.ozetOnay => const TalepOzetOnay(),
    };
  }

  Widget _buildBottomButtons(TalepStep step, bool isSubmitting) {
    final isFirstStep = step == TalepStep.kategori;
    final isLastStep = step == TalepStep.ozetOnay;

    if (isLastStep) {
      return _buildSubmitButton(isSubmitting);
    }

    return Column(
      children: [
        _buildNextButton(),
        if (!isFirstStep) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildBackButton(),
        ],
      ],
    );
  }

  Widget _buildNextButton() {
    final state = ref.read(talepOlusturmaControllerProvider);
    final canProceed = _canProceed(state.currentStep, state.draft);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canProceed ? _onNext : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: const Text(
          'Devam Et',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _onBack,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: const Text(
          'Geri',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool isSubmitting) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : _onSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          disabledBackgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.surface,
              ),
            )
            : const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Talebi Oluştur',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
      ),
    );
  }

  bool _canProceed(TalepStep step, draft) {
    return switch (step) {
      TalepStep.kategori => draft?.categoryId != null,
      TalepStep.detaylar => (draft?.title.isNotEmpty ?? false) && draft!.title.length >= 5,
      TalepStep.konum => true, // All fields optional
      TalepStep.medya => true, // All fields optional
      TalepStep.butceTarih => true, // All fields optional
      TalepStep.ozetOnay => false, // Uses submit button instead
    };
  }

  void _onNext() {
    final controller = ref.read(talepOlusturmaControllerProvider.notifier);
    final step = ref.read(talepOlusturmaControllerProvider).currentStep;

    // Validate form fields for detail step
    if (step == TalepStep.detaylar) {
      if (!_formKey.currentState!.validate()) {
        _scrollToFirstError();
        return;
      }
    }

    controller.nextStep();
  }

  void _onBack() {
    ref.read(talepOlusturmaControllerProvider.notifier).previousStep();
  }

  Future<void> _onSubmit() async {
    final authState = ref.read(authControllerProvider);
    final userId = authState.session?.user.id;
    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Oturum bulunamadı. Lütfen tekrar giriş yapın.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final controller = ref.read(talepOlusturmaControllerProvider.notifier);
    final jobId = await controller.submitJob(userId);

    if (!mounted) return;

    final failure = ref.read(talepOlusturmaControllerProvider).failure;
    if (jobId == null && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (jobId != null && mounted) {
      ref.invalidate(profileViewProvider(userId));
      ref.invalidate(jobControllerProvider);
      context.go(RoutePaths.home);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Talebiniz başarıyla oluşturuldu.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _scrollToFirstError() {
    final context = _formKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.1,
    );
  }
}
