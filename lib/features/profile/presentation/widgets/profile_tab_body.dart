import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_providers.dart';
import '../controllers/profile_providers.dart';
import '../controllers/profile_view_providers.dart';

import 'profile_tab_customer_body.dart';
import 'profile_tab_provider_body.dart';
import 'profile_tab_skeleton.dart';
import 'profile_tab_helpers.dart';

class CustomerProfileTab extends ConsumerWidget {
  const CustomerProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;
    if (uid == null) return const ProfileSkeleton();

    final async = ref.watch(profileViewProvider(uid));
    return async.when(
      loading: () => const ProfileSkeleton(),
      error: (_, _) => const ProfileError(),
      data: (s) {
        if (s.profile == null) return const ProfileError();
        return CustomerBody(
          profile: s.profile!,
          stats: s.customerStats,
          onLogout: () => profileLogout(context, ref),
          onDeleteAccount: () => profileDeleteAccount(context, ref),
        );
      },
    );
  }
}

class ProviderProfileTab extends ConsumerWidget {
  const ProviderProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final uid = auth.session?.user.id;
    if (uid == null) return const ProfileSkeleton();

    final async = ref.watch(profileViewProvider(uid));
    return async.when(
      loading: () => const ProfileSkeleton(),
      error: (_, _) => const ProfileError(),
      data: (s) {
        if (s.profile == null) return const ProfileError();
        return ProviderBody(
          profile: s.profile!,
          pp: s.providerProfile,
          categoryName: s.categoryName,
          paymentDetails: s.providerPaymentDetails,
          documents: s.providerDocuments,
          portfolioCollections: s.providerPortfolioCollections,
          portfolioItems: s.providerPortfolioItems,
          onAvailabilityChanged: s.providerProfile == null
              ? null
              : (value) async {
                  final result = await ref
                      .read(profileRepositoryProvider)
                      .updateProviderAvailability(
                        providerProfileId: s.providerProfile!.id,
                        isAvailable: value,
                      );
                  final didUpdate = result.when(
                    success: (_) => true,
                    failure: (_) => false,
                  );
                  if (didUpdate) {
                    ref.invalidate(profileViewProvider(uid));
                  }
                  return didUpdate;
                },
          onEmergencyServiceChanged: s.providerProfile == null
              ? null
              : (value) async {
                  final result = await ref
                      .read(profileRepositoryProvider)
                      .updateProviderEmergencyService(
                        providerProfileId: s.providerProfile!.id,
                        emergencyService: value,
                      );
                  final didUpdate = result.when(
                    success: (_) => true,
                    failure: (_) => false,
                  );
                  if (didUpdate) {
                    ref.invalidate(profileViewProvider(uid));
                  }
                  return didUpdate;
                },
          onLogout: () => profileLogout(context, ref),
          onDeleteAccount: () => profileDeleteAccount(context, ref),
        );
      },
    );
  }
}
