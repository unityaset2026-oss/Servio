import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../../shared/widgets/phone_call_tile.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../chat/presentation/controllers/chat_providers.dart';
import '../../../favorites/presentation/widgets/favorite_toggle_button.dart';
import '../../../provider_portfolio/domain/portfolio_collection.dart';
import '../../../provider_portfolio/domain/portfolio_item.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';
import '../../../reviews/presentation/widgets/review_list_item.dart';
import '../../domain/provider_profile.dart';
import '../../domain/provider_verification_status.dart';
import '../controllers/profile_providers.dart';

final publicProviderProfileProvider =
    FutureProvider.family<PublicProviderProfileState, String>((
      ref,
      providerId,
    ) async {
      final profileRepo = ref.watch(profileRepositoryProvider);
      final supabase = ref.watch(supabaseClientProvider);

      final profileResult = await profileRepo.getProviderProfileById(
        providerId,
      );
      final profile = profileResult.when(
        success: (d) => d,
        failure: (_) => null,
      );

      if (profile == null) {
        return const PublicProviderProfileState();
      }

      Map<String, dynamic>? userProfile;
      try {
        userProfile = await supabase
            .from('profiles')
            .select('id, full_name, phone, avatar_url, city, district')
            .eq('id', profile.profileId)
            .maybeSingle();
      } catch (_) {}

      String? categoryName;
      try {
        final catResult = await profileRepo.getCategoryName(profile.categoryId);
        categoryName = catResult.when(success: (d) => d, failure: (_) => null);
      } catch (_) {}

      List<PortfolioCollection> collections = [];
      List<PortfolioItem> portfolioItems = [];
      try {
        final colResult = await profileRepo.getProviderPortfolioCollections(
          providerId,
        );
        collections = colResult.when(success: (d) => d, failure: (_) => []);
        final itemResult = await profileRepo.getProviderPortfolioItems(
          providerId,
        );
        portfolioItems = itemResult.when(success: (d) => d, failure: (_) => []);
      } catch (_) {}

      List<Map<String, dynamic>> reviews = [];
      try {
        reviews = await supabase
            .from('reviews')
            .select('id, rating, comment, created_at')
            .eq('provider_id', providerId)
            .eq('target_type', 'provider')
            .filter('hidden_at', 'is', null)
            .order('created_at', ascending: false)
            .range(0, 9);
      } catch (_) {}

      return PublicProviderProfileState(
        profile: profile,
        fullName: userProfile?['full_name'] as String?,
        phone: userProfile?['phone'] as String?,
        city: userProfile?['city'] as String?,
        district: userProfile?['district'] as String?,
        avatarUrl: userProfile?['avatar_url'] as String?,
        categoryName: categoryName,
        collections: collections,
        portfolioItems: portfolioItems,
        reviews: reviews,
      );
    });

class PublicProviderProfileState {
  const PublicProviderProfileState({
    this.profile,
    this.fullName,
    this.phone,
    this.city,
    this.district,
    this.avatarUrl,
    this.categoryName,
    this.collections = const [],
    this.portfolioItems = const [],
    this.reviews = const [],
  });

  final ProviderProfile? profile;
  final String? fullName;
  final String? phone;
  final String? city;
  final String? district;
  final String? avatarUrl;
  final String? categoryName;
  final List<PortfolioCollection> collections;
  final List<PortfolioItem> portfolioItems;
  final List<Map<String, dynamic>> reviews;

  Map<String, List<PortfolioItem>> get itemsByCollection {
    final map = <String, List<PortfolioItem>>{};
    for (final item in portfolioItems) {
      if (item.collectionId != null) {
        map.putIfAbsent(item.collectionId!, () => []).add(item);
      }
    }
    return map;
  }
}

class PublicProviderProfileScreen extends ConsumerWidget {
  const PublicProviderProfileScreen({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(publicProviderProfileProvider(providerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hizmet Veren Profili'),
        actions: [FavoriteToggleButton(providerId: providerId)],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Profil yüklenemedi.')),
        data: (data) {
          if (data.profile == null) {
            return const Center(child: Text('Hizmet veren bulunamadı.'));
          }
          return _ProfileContent(data: data, providerId: providerId);
        },
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.data, required this.providerId});

  final PublicProviderProfileState data;
  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = data.profile!;
    final initials = _getInitials(data.fullName ?? 'P');
    final itemsByCol = data.itemsByCollection;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroSection(
            initials: initials,
            name: data.fullName ?? 'İsimsiz',
            title: profile.title,
            avatarUrl: data.avatarUrl,
            verificationStatus: profile.verificationStatus,
            isAvailable: profile.isAvailable,
          ),
          const SizedBox(height: AppSpacing.lg),
          _StatsRow(profile: profile),
          if (profile.avgRating > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RatingStars(rating: profile.avgRating.round(), size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${profile.avgRating.toStringAsFixed(1)} (${profile.totalReviews} yorum)',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _InfoSection(
            categoryName: data.categoryName,
            phone: data.phone,
            experienceYears: profile.experienceYears,
            city: data.city,
            district: data.district,
            workingDistricts: profile.workingDistricts,
            emergencyService: profile.emergencyService,
            emergencyRadiusKm: profile.emergencyRadiusKm,
          ),
          if (data.collections.isNotEmpty &&
              data.portfolioItems.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            _PortfolioSection(
              collections: data.collections,
              itemsByCollection: itemsByCol,
            ),
          ],
          if (profile.description != null &&
              profile.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            _DescriptionSection(description: profile.description!),
          ],
          const SizedBox(height: AppSpacing.lg),
          _ReviewsSection(reviews: data.reviews),
          const SizedBox(height: AppSpacing.xl),
          _ContactActions(
            providerId: providerId,
            profileId: profile.profileId,
            phone: data.phone,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  static String _getInitials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty) return '?';
    final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
    final last = parts.length > 1 && parts.last.isNotEmpty
        ? parts.last[0].toUpperCase()
        : '';
    return '$first$last';
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.initials,
    required this.name,
    required this.title,
    this.avatarUrl,
    required this.verificationStatus,
    required this.isAvailable,
  });

  final String initials;
  final String name;
  final String title;
  final String? avatarUrl;
  final ProviderVerificationStatus verificationStatus;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final compact = MediaQuery.of(context).size.width < 360;
    final avatarSize = compact ? 80.0 : 96.0;
    final nameSize = compact ? 20.0 : 24.0;
    final initSize = compact ? 26.0 : 32.0;

    return Stack(
      children: [
        Column(
          children: [
            Container(height: 180 + top),
            Container(
              height: 48,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF152640), AppColors.surface],
                ),
              ),
            ),
          ],
        ),
        Positioned.fill(
          top: top,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: avatarSize + 6,
                height: avatarSize + 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.3),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 32,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatarUrl != null
                      ? AppCachedImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                          usePlaceholder: true,
                          placeholder: (context, _) => _AvatarFallback(
                            initials: initials,
                            initSize: initSize,
                          ),
                          errorWidget: (context, _, _) => _AvatarFallback(
                            initials: initials,
                            initSize: initSize,
                          ),
                        )
                      : _AvatarFallback(initials: initials, initSize: initSize),
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: nameSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.4,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (verificationStatus == ProviderVerificationStatus.approved)
                    _Pill.green('Doğrulanmış Usta'),
                  if (isAvailable)
                    _Pill.green('Taleplere Açık')
                  else
                    _Pill.muted('Kapalı'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initials, required this.initSize});
  final String initials;
  final double initSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF234567)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: initSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill.green(this.text)
    : bgColor = const Color(0xFF1A3D2A),
      textColor = const Color(0xFF7DE3A4);
  const _Pill.muted(this.text)
    : bgColor = const Color(0x1AFFFFFF),
      textColor = const Color(0xCCFFFFFF);

  final String text;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profile});

  final ProviderProfile profile;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.star_rounded,
              value: profile.avgRating.toStringAsFixed(1),
              label: 'Puan',
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _StatCard(
              icon: Icons.reviews_rounded,
              value: '${profile.totalReviews}',
              label: 'Yorum',
              color: AppColors.tertiary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _StatCard(
              icon: Icons.work_rounded,
              value: '${profile.totalJobs}',
              label: 'İş',
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tiny = MediaQuery.of(context).size.width < 360;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: tiny ? AppSpacing.sm : AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: tiny ? 36 : 42,
            height: tiny ? 36 : 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: color, size: tiny ? 16 : 18),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: tiny ? 17 : 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              letterSpacing: -0.3,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: tiny ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    this.categoryName,
    this.phone,
    required this.experienceYears,
    this.city,
    this.district,
    required this.workingDistricts,
    required this.emergencyService,
    required this.emergencyRadiusKm,
  });

  final String? categoryName;
  final String? phone;
  final int experienceYears;
  final String? city;
  final String? district;
  final List<String> workingDistricts;
  final bool emergencyService;
  final double emergencyRadiusKm;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            if (categoryName != null) ...[
              _InfoRow(
                icon: Icons.category_rounded,
                label: 'Kategori',
                value: categoryName!,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (phone != null && phone!.trim().isNotEmpty) ...[
              PhoneCallTile(phone: phone, label: 'Usta telefonu'),
              const SizedBox(height: AppSpacing.md),
            ],
            _InfoRow(
              icon: Icons.work_history_rounded,
              label: 'Deneyim',
              value: experienceYears > 0
                  ? '$experienceYears yıl'
                  : 'Yeni başlıyor',
            ),
            if (city != null && district != null) ...[
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Bölge',
                value: '$district, $city',
              ),
            ],
            if (workingDistricts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.map_rounded,
                label: 'Hizmet Bölgeleri',
                value: workingDistricts.join(', '),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _InfoRow(
              icon: Icons.emergency_rounded,
              label: 'Acil Servis',
              value: emergencyService
                  ? 'Açık (${emergencyRadiusKm.toStringAsFixed(0)} km)'
                  : 'Kapalı',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortfolioSection extends StatelessWidget {
  const _PortfolioSection({
    required this.collections,
    required this.itemsByCollection,
  });

  final List<PortfolioCollection> collections;
  final Map<String, List<PortfolioItem>> itemsByCollection;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Çalışma Galerisi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            itemCount: collections.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final collection = collections[index];
              final images = itemsByCollection[collection.id] ?? [];
              return _PortfolioThumb(collection: collection, images: images);
            },
          ),
        ),
      ],
    );
  }
}

class _PortfolioThumb extends StatelessWidget {
  const _PortfolioThumb({required this.collection, required this.images});

  final PortfolioCollection collection;
  final List<PortfolioItem> images;

  @override
  Widget build(BuildContext context) {
    final firstImage = images.isNotEmpty ? images.first : null;

    return GestureDetector(
      onTap: () {
        if (images.isNotEmpty) {
          _openImageViewer(context, images);
        }
      },
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: firstImage != null
                      ? AppCachedImage(
                          imageUrl: firstImage.imageUrl,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 28,
                            color: AppColors.textMuted.withValues(alpha: 0.4),
                          ),
                        ),
                ),
                if (images.length > 1)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              collection.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openImageViewer(BuildContext context, List<PortfolioItem> images) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black87,
      pageBuilder: (context, _, _) => Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: PageView.builder(
          itemCount: images.length,
          itemBuilder: (context, index) {
            return InteractiveViewer(
              maxScale: 4,
              child: Center(
                child: AppCachedImage(
                  imageUrl: images[index].imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _DescriptionSection extends StatelessWidget {
  const _DescriptionSection({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'Hakkında',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.reviews});

  final List<Map<String, dynamic>> reviews;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.reviews_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Yorumlar (${reviews.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(
                child: Text(
                  'Henüz yorum yapılmamış.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.4),
                ),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: reviews.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final review = reviews[index];
                  return ReviewListItem(
                    reviewerName: 'Kullanıcı',
                    rating: review['rating'] as int,
                    comment: review['comment'] as String?,
                    createdAt: review['created_at'] != null
                        ? DateTime.tryParse(review['created_at'] as String)
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactActions extends ConsumerWidget {
  const _ContactActions({
    required this.providerId,
    required this.profileId,
    required this.phone,
  });

  final String providerId;
  final String profileId;
  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.of(context).size.width >= 380;
    final hPad = wide ? AppSpacing.lg : AppSpacing.md;
    final session = ref.watch(authControllerProvider).session;
    final customerId = session?.user.id;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        children: [
          PhoneCallTile(phone: phone, label: 'Ustayı ara'),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: customerId == null
                  ? null
                  : () async {
                      final repo = ref.read(chatRepositoryProvider);
                      try {
                        final conversation = await repo
                            .getOrCreateDirectConversation(
                              customerId: customerId,
                              providerId: providerId,
                            );
                        if (context.mounted) {
                          context.push(
                            RoutePaths.chatDetail,
                            extra: conversation.id,
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sohbet başlatılamadı.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
              icon: const Icon(Icons.chat_rounded, size: 20),
              label: const Text('Mesaj Gönder'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
