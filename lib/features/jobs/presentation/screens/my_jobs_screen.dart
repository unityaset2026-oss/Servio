import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/state/async_controller_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../catalog/presentation/widgets/home_job_card.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';
import '../controllers/job_providers.dart';

class MyJobsScreen extends ConsumerStatefulWidget {
  const MyJobsScreen({super.key});

  @override
  ConsumerState<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends ConsumerState<MyJobsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_loadJobs);
  }

  void _loadJobs() {
    final auth = ref.read(authControllerProvider);
    final userId = auth.session?.user.id;
    if (userId != null) {
      ref.read(jobControllerProvider.notifier).loadCustomerJobs(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Reload when state is cleared (e.g. after emergency job creation)
    ref.listen(jobControllerProvider, (prev, next) {
      if (next.data == null && !next.isLoading && prev?.data != null) {
        Future.microtask(_loadJobs);
      }
    });
    final state = ref.watch(jobControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background, 
      appBar: AppBar(
        title: const Text('Taleplerim'),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Yeni Talep',
            onPressed: () => context.go(RoutePaths.jobCreate),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, state, theme)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncControllerState<List<Job>> state,
    ThemeData theme,
  ) {
    if (state.isLoading && (state.data == null || state.data!.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null &&
        (state.data == null || state.data!.isEmpty)) {
      return _buildError(state.error!.message);
    }

    final jobs = state.data ?? const <Job>[];

    if (jobs.isEmpty) {
      return _buildEmpty();
    }

    return RefreshIndicator(
      onRefresh: () async => _loadJobs(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xxl,
        ),
        itemCount: jobs.length,
        itemBuilder: (context, index) {
          final job = jobs[index];
          return HomeJobCard(
            title: job.title,
            customerName: _statusLabel(job.status),
            location: job.district ?? job.city ?? 'Konum belirtilmedi',
            price: _formatBudget(job),
            status: _statusText(job.status),
            remainingText: _dateText(job),
            isUrgent: job.isUrgent,
            imageUrls: job.imageUrls,
            onTap: () => _onJobTap(job),
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.work_outline_rounded,
                size: 40,
                color: AppColors.secondary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Henüz talebiniz yok',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'İlk talebinizi oluşturun, ustalarımız size teklif versin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.go(RoutePaths.jobCreate),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: const Text(
                  'Talep Oluştur',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: _loadJobs,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(JobStatus status) {
    return switch (status) {
      JobStatus.pending => 'Teklif bekliyor',
      JobStatus.offered => 'Teklifler alındı',
      JobStatus.accepted => 'Usta atandı',
      JobStatus.inProgress => 'Devam ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal edildi',
    };
  }

  String _statusText(JobStatus status) {
    return switch (status) {
      JobStatus.pending => 'Bekliyor',
      JobStatus.offered => 'Teklif var',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal',
    };
  }

  String _formatBudget(Job job) {
    if (job.budgetMin != null && job.budgetMax != null) {
      return '₺${job.budgetMin!.toStringAsFixed(0)}-₺${job.budgetMax!.toStringAsFixed(0)}';
    }
    return 'Bütçe yok';
  }

  String _dateText(Job job) {
    if (job.preferredDate != null) {
      return DateFormat('d MMM', 'tr').format(job.preferredDate!);
    }
    if (job.createdAt != null) {
      return DateFormat('d MMM', 'tr').format(job.createdAt!);
    }
    return '';
  }

  Future<void> _onJobTap(Job job) async {
    await context.push(RoutePaths.jobDetail, extra: job);
    _loadJobs();
  }
}
