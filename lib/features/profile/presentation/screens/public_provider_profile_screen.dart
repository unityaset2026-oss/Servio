import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../favorites/presentation/widgets/favorite_toggle_button.dart';
import '../../../reviews/presentation/widgets/rating_stars.dart';
import '../../../reviews/presentation/widgets/review_list_item.dart';
import '../../domain/provider_profile.dart';
import '../controllers/profile_providers.dart';

final publicProviderProfileProvider =
    FutureProvider.family<PublicProviderProfileState, String>(
  (ref, providerId) async {
    final profileRepo = ref.watch(profileRepositoryProvider);
    final supabase = ref.watch(supabaseClientProvider);

    // Fetch provider profile
    final profileResult = await profileRepo.getProviderProfileById(providerId);
    final profile = profileResult.when(success: (d) => d, failure: (_) => null);

    if (profile == null) {
      return const PublicProviderProfileState();
    }

    // Fetch user profile for name/location
    Map<String, dynamic>? userProfile;
    try {
      userProfile = await supabase
          .from('profiles')
          .select('full_name, avatar_url, city, district')
          .eq('id', profile.profileId)
          .maybeSingle();
    } catch (_) {}

    // Fetch category name
    String? categoryName;
    try {
      final catResult = await profileRepo.getCategoryName(profile.categoryId);
      categoryName = catResult.when(success: (d) => d, failure: (_) => null);
    } catch (_) {}

    // Fetch reviews
    List<Map<String, dynamic>> reviews = [];
    try {
      reviews = await supabase
          .from('reviews')
          .select('id, rating, comment, created_at')
          .eq('provider_id', providerId)
          .order('created_at', ascending: false)
          .range(0, 9);
    } catch (_) {}

    return PublicProviderProfileState(
      profile: profile,
      fullName: userProfile?['full_name'] as String?,
      city: userProfile?['city'] as String?,
      district: userProfile?['district'] as String?,
      avatarUrl: userProfile?['avatar_url'] as String?,
      categoryName: categoryName,
      reviews: reviews,
    );
  },
);

class PublicProviderProfileState {
  const PublicProviderProfileState({
    this.profile,
    this.fullName,
    this.city,
    this.district,
    this.avatarUrl,
    this.categoryName,
    this.reviews = const [],
  });

  final ProviderProfile? profile;
  final String? fullName;
  final String? city;
  final String? district;
  final String? avatarUrl;
  final String? categoryName;
  final List<Map<String, dynamic>> reviews;
}

class PublicProviderProfileScreen extends ConsumerWidget {
  const PublicProviderProfileScreen({super.key, required this.providerId});

  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(publicProviderProfileProvider(providerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hizmet Veren Profili'),
        actions: [
          FavoriteToggleButton(providerId: providerId),
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Profil yüklenemedi.')),
        data: (data) => _buildContent(context, data),
      ),
    );
  }

  Widget _buildContent(BuildContext context, PublicProviderProfileState data) {
    if (data.profile == null) {
      return const Center(child: Text('Hizmet veren bulunamadı.'));
    }

    final profile = data.profile!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: data.avatarUrl != null
                      ? NetworkImage(data.avatarUrl!)
                      : null,
                  child: data.avatarUrl == null
                      ? Text(
                          (data.fullName ?? 'P')[0].toUpperCase(),
                          style: const TextStyle(fontSize: 28),
                        )
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  data.fullName ?? 'İsimsiz',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  profile.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Stats row
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(context, 'Puan', profile.avgRating.toStringAsFixed(1)),
                _buildStat(context, 'Yorum', '${profile.totalReviews}'),
                _buildStat(context, 'İş', '${profile.totalJobs}'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Rating stars
          if (profile.avgRating > 0) ...[
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RatingStars(rating: profile.avgRating.round(), size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${profile.avgRating.toStringAsFixed(1)} (${profile.totalReviews} yorum)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Info
          if (data.categoryName != null)
            _buildInfoRow(context, 'Kategori', data.categoryName!),
          if (data.city != null) _buildInfoRow(context, 'Şehir', data.city!),
          if (data.district != null)
            _buildInfoRow(context, 'İlçe', data.district!),
          if (profile.description != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Hakkında', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(profile.description!),
          ],

          const SizedBox(height: AppSpacing.xl),

          // Reviews section
          Text('Yorumlar', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          if (data.reviews.isEmpty)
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
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.reviews.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final review = data.reviews[index];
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
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
