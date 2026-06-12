import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../domain/offer_status.dart';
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
  OfferStatus? _selectedStatus;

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tekliflerim'),
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          IconButton(
            onPressed: () {
              final profileView = profileAsync.valueOrNull;
              if (profileView != null) _loadOffers(profileView, force: true);
            },
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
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

          final filteredOffers = _selectedStatus == null
              ? state.data
              : state.data
                    ?.where((offer) => offer.status == _selectedStatus)
                    .toList();

          return Column(
            children: [
              _buildFilterBar(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _loadOffers(profileView, force: true),
                  color: AppColors.primary,
                  child: filteredOffers == null || filteredOffers.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          itemCount: filteredOffers.length,
                          itemBuilder: (context, index) {
                            final offer = filteredOffers[index];
                            return OfferCard(
                              offer: offer,
                              onTap: () => context.push(
                                RoutePaths.offerDetail,
                                extra: offer,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _FilterTab(
              label: 'Tümü',
              isSelected: _selectedStatus == null,
              onTap: () => setState(() => _selectedStatus = null),
            ),
            _FilterTab(
              label: 'Beklemede',
              isSelected: _selectedStatus == OfferStatus.pending,
              onTap: () =>
                  setState(() => _selectedStatus = OfferStatus.pending),
            ),
            _FilterTab(
              label: 'Kabul Edildi',
              isSelected: _selectedStatus == OfferStatus.accepted,
              onTap: () =>
                  setState(() => _selectedStatus = OfferStatus.accepted),
            ),
            _FilterTab(
              label: 'Reddedildi',
              isSelected: _selectedStatus == OfferStatus.rejected,
              onTap: () =>
                  setState(() => _selectedStatus = OfferStatus.rejected),
            ),
            _FilterTab(
              label: 'İptal',
              isSelected: _selectedStatus == OfferStatus.cancelled,
              onTap: () =>
                  setState(() => _selectedStatus = OfferStatus.cancelled),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasActiveFilter = _selectedStatus != null;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasActiveFilter
                    ? Icons.filter_list_off_rounded
                    : Icons.receipt_long_outlined,
                size: 64,
                color: AppColors.primary.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              hasActiveFilter
                  ? 'Filtreye uygun teklif yok'
                  : 'Henüz teklifiniz yok',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Text(
                hasActiveFilter
                    ? 'Seçtiğiniz filtreye uygun bir teklifiniz bulunmuyor. Farklı bir filtre deneyebilirsiniz.'
                    : 'Hemen uygun iş ilanlarına göz atarak ilk teklifinizi verebilirsiniz.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            if (!hasActiveFilter) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 200,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => context.go(RoutePaths.providerHome),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text(
                    'İş İlanlarını Gör',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
