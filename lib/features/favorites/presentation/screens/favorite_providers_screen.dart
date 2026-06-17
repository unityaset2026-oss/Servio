import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../controllers/favorite_providers.dart';
import '../widgets/favorite_provider_card.dart';

class FavoriteProvidersScreen extends ConsumerStatefulWidget {
  const FavoriteProvidersScreen({super.key});

  @override
  ConsumerState<FavoriteProvidersScreen> createState() =>
      _FavoriteProvidersScreenState();
}

class _FavoriteProvidersScreenState
    extends ConsumerState<FavoriteProvidersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final uid = ref.read(authControllerProvider).session?.user.id;
    if (uid != null) {
      ref.read(favoriteListControllerProvider.notifier).loadFavorites(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.read(authControllerProvider);
    final user = authState.session?.user;

    if (user == null || user.role != UserRole.customer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favori Ustalarım')),
        body: const Center(
          child: Text('Bu özellik sadece müşteriler içindir.'),
        ),
      );
    }

    final state = ref.watch(favoriteListControllerProvider);
    final uid = user.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Favori Ustalarım')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.failure != null
              ? Center(child: Text(state.failure!.message))
              : state.favorites.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite_outline_rounded,
                                size: 64, color: AppColors.textMuted),
                            SizedBox(height: AppSpacing.md),
                            Text('Henüz favori ustanız yok.'),
                            SizedBox(height: AppSpacing.xs),
                            Text(
                              'Hizmet veren profillerinden favorilere ekleyebilirsiniz.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: state.favorites.length,
                      itemBuilder: (context, index) {
                        final fav = state.favorites[index];
                        return FavoriteProviderCard(
                          providerId: fav.providerId,
                          onTap: () {
                            context.push(
                              RoutePaths.providerPublicProfile,
                              extra: fav.providerId,
                            );
                          },
                          onRemove: () {
                            if (uid != null) {
                              ref
                                  .read(
                                    favoriteListControllerProvider.notifier,
                                  )
                                  .remove(uid, fav.providerId);
                            }
                          },
                        );
                      },
                    ),
    );
  }
}
