import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_providers.dart';
import '../controllers/profile_providers.dart';
import '../controllers/profile_view_providers.dart';


import 'profile_tab_customer_body.dart';
import 'profile_tab_corporate_body.dart';
import 'profile_tab_provider_body.dart';
import 'profile_tab_skeleton.dart';
import 'profile_tab_helpers.dart';

class CustomerProfileTab extends ConsumerWidget {
  const CustomerProfileTab({super.key, this.isCorporate = false});
  final bool isCorporate;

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
        final showCorporate = isCorporate ||
            s.profile!.customerType == 'corporate';
        return showCorporate
            ? CorporateBody(
                profile: s.profile!,
                corporateProfile: s.corporateProfile,
                stats: s.customerStats,
                onLogout: () => profileLogout(context, ref),
              )
            : CustomerBody(
                profile: s.profile!,
                stats: s.customerStats,
                onLogout: () => profileLogout(context, ref),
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
      data: (s) => s.profile != null
          ? ProviderBody(
              profile: s.profile!,
              pp: s.providerProfile,
              categoryName: s.categoryName,
              paymentDetails: s.providerPaymentDetails,
              documents: s.providerDocuments,
              portfolioImageUrls: s.providerPortfolioImageUrls,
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
              onLogout: () => profileLogout(context, ref),
            )
          : const ProfileError(),
    );
  }
}


