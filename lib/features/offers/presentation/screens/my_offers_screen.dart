import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../controllers/offer_providers.dart';
import '../widgets/offer_card.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';

class MyOffersScreen extends ConsumerStatefulWidget {
  const MyOffersScreen({super.key});

  @override
  ConsumerState<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends ConsumerState<MyOffersScreen> {
  String? _lastProviderId;

  void _loadOffers(ProfileViewState profileView, {bool force = false}) {
    final providerId = profileView.providerProfile?.id;
    if (providerId == null) return;

    if (!force && _lastProviderId == providerId) return;
    _lastProviderId = providerId;

    ref.read(offerControllerProvider.notifier).loadProviderOffers(providerId);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authControllerProvider).session?.user.id;
    if (currentUserId == null) {
      return const Scaffold(body: Center(child: Text('Oturum bulunamadı.')));
    }

    final profileAsync = ref.watch(profileViewProvider(currentUserId));
    final state = ref.watch(offerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tekliflerim'),
        actions: [
          IconButton(
            onPressed: () {
              final profileView = profileAsync.valueOrNull;
              if (profileView != null) _loadOffers(profileView, force: true);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Hizmet veren bilgileri yüklenemedi.')),
        data: (profileView) {
          if (profileView.providerProfile == null) {
            return const Center(
              child: Text('Hizmet veren profili bulunamadı.'),
            );
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadOffers(profileView);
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
                    onPressed: () => _loadOffers(profileView, force: true),
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadOffers(profileView, force: true),
            child: state.data == null || state.data!.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: const Center(
                          child: Text('Henüz bir teklif vermediniz.'),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.data!.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final offer = state.data![index];
                      return OfferCard(offer: offer);
                    },
                  ),
          );
        },
      ),
    );
  }
}
