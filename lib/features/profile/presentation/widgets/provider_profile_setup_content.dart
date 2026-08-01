import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/profile_setup_step.dart';
import '../controllers/profile_setup_controller.dart';
import 'profile_setup_shell.dart';
import 'provider_setup_documents_step.dart';
import 'provider_setup_payment_info_step.dart';
import 'provider_setup_personal_info_step.dart';
import 'provider_setup_service_areas_step.dart';

class ProviderProfileSetupScreen extends ConsumerWidget {
  const ProviderProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(profileSetupControllerProvider).currentStep;

    return ProfileSetupShell(
      fallbackRoute: RoutePaths.profileSetup,
      showBackButton: step == ProfileSetupStep.personalInfo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (step != ProfileSetupStep.personalInfo)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  ref.read(profileSetupControllerProvider.notifier).previousStep();
                },
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ),
          _buildStepContent(step),
        ],
      ),
    );
  }

  Widget _buildStepContent(ProfileSetupStep step) {
    switch (step) {
      case ProfileSetupStep.personalInfo:
        return const ProviderSetupPersonalInfoStep();
      case ProfileSetupStep.serviceAreas:
        return const ProviderSetupServiceAreasStep();
      case ProfileSetupStep.documents:
        return const ProviderSetupDocumentsStep();
      case ProfileSetupStep.paymentInfo:
        return const ProviderSetupPaymentInfoStep();
    }
  }
}
