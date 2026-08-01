import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/provider_available_jobs_controller.dart';
import '../widgets/provider_job_card.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';

class ProviderAvailableJobsScreen extends ConsumerStatefulWidget {
  const ProviderAvailableJobsScreen({super.key});

  @override
  ConsumerState<ProviderAvailableJobsScreen> createState() =>
      _ProviderAvailableJobsScreenState();
}

class _ProviderAvailableJobsScreenState
    extends ConsumerState<ProviderAvailableJobsScreen> {
  String? _lastLoadKey;

  void _loadJobs(ProfileViewState profileView, {bool force = false}) {
    final providerProfile = profileView.providerProfile;
    final categoryId = providerProfile?.categoryId;
    if (providerProfile == null || categoryId == null) return;

    final profile = profileView.profile;
    final loadKey = [
      providerProfile.id,
      categoryId,
      profile?.city ?? '',
      profile?.latitude?.toStringAsFixed(4) ?? '',
      profile?.longitude?.toStringAsFixed(4) ?? '',
    ].join('|');

    if (!force && _lastLoadKey == loadKey) return;
    _lastLoadKey = loadKey;

    ref
        .read(providerAvailableJobsControllerProvider.notifier)
        .loadNearbyAvailableJobs(
          providerId: providerProfile.id,
          categoryId: categoryId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUserId = ref.watch(authControllerProvider).session?.user.id;
    if (currentUserId == null) {
      return Scaffold(
        body: Center(child: Text(l10n.sessionNotFoundShort)),
      );
    }

    final profileAsync = ref.watch(profileViewProvider(currentUserId));
    final state = ref.watch(providerAvailableJobsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.jobRequestsTitle),
        actions: [
          IconButton(
            onPressed: () {
              final profileView = profileAsync.valueOrNull;
              if (profileView != null) _loadJobs(profileView, force: true);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            Center(child: Text(l10n.providerInfoLoadFailedShort)),
        data: (profileView) {
          final providerProfile = profileView.providerProfile;
          if (providerProfile == null) {
            return Center(
              child: Text(l10n.providerProfileNotFound),
            );
          }

          if (providerProfile.verificationStatus !=
              ProviderVerificationStatus.approved) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  l10n.needApprovalForOffer,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadJobs(profileView);
          });

          if (state.isLoading && (state.data == null || state.data!.isEmpty)) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.error!.message),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () => _loadJobs(profileView, force: true),
                    child: Text(l10n.tryAgainLabel),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadJobs(profileView, force: true),
            child: state.data == null || state.data!.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Center(
                          child: Text(l10n.noAvailableJobs),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.data!.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final job = state.data![index];
                      return ProviderJobCard(
                        job: job,
                        onTap: () =>
                            context.push(RoutePaths.jobDetail, extra: job),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
