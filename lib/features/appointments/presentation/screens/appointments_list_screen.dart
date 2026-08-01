import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../domain/appointment.dart';
import '../controllers/appointment_providers.dart';
import '../widgets/appointment_card.dart';

class AppointmentsListScreen extends ConsumerStatefulWidget {
  const AppointmentsListScreen({super.key});

  @override
  ConsumerState<AppointmentsListScreen> createState() =>
      _AppointmentsListScreenState();
}

class _AppointmentsListScreenState
    extends ConsumerState<AppointmentsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() {
    final profileState = ref.read(profileSetupControllerProvider);
    final authState = ref.read(authControllerProvider);

    // provider_id in appointments is provider_profiles.id, not auth user id
    final String? lookupId;
    if (profileState.selectedRole == UserRole.provider) {
      lookupId = profileState.providerProfileId;
    } else {
      lookupId = authState.session?.user.id;
    }

    if (lookupId == null) return Future<void>.value();

    return ref
        .read(appointmentControllerProvider.notifier)
        .loadAppointmentsForRole(
          role: profileState.selectedRole,
          userId: lookupId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(appointmentControllerProvider);
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole == UserRole.provider;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.appointmentsTitle),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: _buildBody(state, isProvider),
    );
  }

  Widget _buildBody(
    AsyncControllerState<List<Appointment>> state,
    bool isProvider,
  ) {
    final l10n = context.l10n;

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text(
                state.error!.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: _load,
                child: Text(l10n.tryAgainLabel),
              ),
            ],
          ),
        ),
      );
    }

    final appointments = state.data ?? const [];

    if (appointments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_busy_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.noAppointmentsYet,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];

          return _AppointmentListCard(
            appointment: appointment,
            isProvider: isProvider,
            onTap: () async {
              await context.push(
                RoutePaths.appointmentDetail,
                extra: appointment,
              );
              // Refresh list when returning from detail
              _load();
            },
          );
        },
      ),
    );
  }
}

class _AppointmentListCard extends ConsumerWidget {
  const _AppointmentListCard({
    required this.appointment,
    required this.isProvider,
    required this.onTap,
  });

  final Appointment appointment;
  final bool isProvider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final counterpartInfo = isProvider
        ? _resolveCustomerName(ref, l10n)
        : _resolveProviderName(ref, l10n);

    return AppointmentCard(
      appointment: appointment,
      counterpartInfo: counterpartInfo,
      onTap: onTap,
    );
  }

  String _resolveCustomerName(WidgetRef ref, AppLocalizations l10n) {
    final profileView = ref.watch(profileViewProvider(appointment.customerId));
    return profileView.valueOrNull?.profile?.fullName ?? l10n.customerFallback;
  }

  String _resolveProviderName(WidgetRef ref, AppLocalizations l10n) {
    final providerProfile =
        ref.watch(providerProfileByIdProvider(appointment.providerId));
    return providerProfile.valueOrNull?.title ?? l10n.providerFallback;
  }
}
