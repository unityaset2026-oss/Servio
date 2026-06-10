import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../offers/data/offer_repository.dart';
import '../../../offers/domain/offer.dart';
import '../../../../core/services/supabase_provider.dart';
import '../../domain/job.dart';
import '../../domain/job_status.dart';
import '../controllers/job_providers.dart';

class TalepDetayScreen extends ConsumerStatefulWidget {
  const TalepDetayScreen({super.key, required this.job});

  final Job job;

  @override
  ConsumerState<TalepDetayScreen> createState() => _TalepDetayScreenState();
}

class _TalepDetayScreenState extends ConsumerState<TalepDetayScreen> {
  late Job _job;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isCancelling = false;
  bool _isDeleting = false;
  List<Offer>? _offers;
  bool _isLoadingOffers = false;

  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    _titleCtrl.text = _job.title;
    _descriptionCtrl.text = _job.description ?? '';
    Future.microtask(_loadJobAndOffers);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJobAndOffers() async {
    final repo = ref.read(jobRepositoryProvider);
    final fresh = await repo.getJob(_job.id);
    if (fresh != null && mounted) {
      setState(() {
        _job = fresh;
        _titleCtrl.text = fresh.title;
        _descriptionCtrl.text = fresh.description ?? '';
      });
    }
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    setState(() => _isLoadingOffers = true);
    try {
      final client = ref.read(supabaseClientProvider);
      final offerRepo = OfferRepository(client);
      final offers = await offerRepo.getOffersForJob(_job.id);
      if (mounted) setState(() => _offers = offers);
    } catch (_) {
      // Offers are optional, fail silently
    }
    if (mounted) setState(() => _isLoadingOffers = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canEdit = _job.status == JobStatus.pending;
    final canDelete = _job.status == JobStatus.pending;
    final canCancel = _job.status == JobStatus.pending ||
        _job.status == JobStatus.offered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Talep Detayı'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        actions: [
          if (canEdit && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Düzenle',
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              tooltip: 'Kaydet',
              onPressed: _isSaving ? null : _saveChanges,
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadJobAndOffers,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusRow(theme),
                const SizedBox(height: AppSpacing.lg),
                _buildSection(
                  icon: Icons.description_outlined,
                  title: 'İş Bilgileri',
                  children: [
                    if (_isEditing) ...[
                      AuthTextField(
                        label: 'Başlık',
                        controller: _titleCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 2,
                        validator: Validators.compose([
                          Validators.required,
                          Validators.minLength(5, 'Başlık'),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AuthTextField(
                        label: 'Açıklama',
                        controller: _descriptionCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 5,
                      ),
                    ] else ...[
                      Text(
                        _job.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      if (_job.description != null &&
                          _job.description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _job.description!,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _buildSection(
                  icon: Icons.info_outline_rounded,
                  title: 'Detaylar',
                  children: [
                    _buildInfoRow(
                      'Durum',
                      _StatusChip(status: _job.status),
                    ),
                    if (_job.isUrgent)
                      _buildInfoRow(
                        'Acil Durum',
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: const Text(
                            'Acil',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    _buildInfoRow(
                      'Kategori',
                      Text(
                        _job.categoryId,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    _buildInfoRow(
                      'Oluşturulma Tarihi',
                      Text(
                        _job.createdAt != null
                            ? DateFormat('d MMMM yyyy, HH:mm', 'tr')
                                .format(_job.createdAt!)
                            : '—',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_job.city != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _buildSection(
                    icon: Icons.location_on_outlined,
                    title: 'Konum',
                    children: [
                      if (_job.city != null)
                        _buildInfoRow(
                          'Şehir / İlçe',
                          Text(
                            '${_job.city}${_job.district != null ? ' / ${_job.district}' : ''}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      if (_job.address != null)
                        _buildInfoRow(
                          'Adres',
                          Text(
                            _job.address!,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (_job.budgetMin != null || _job.preferredDate != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _buildSection(
                    icon: Icons.payments_outlined,
                    title: 'Bütçe ve Tarih',
                    children: [
                      _buildInfoRow(
                        'Bütçe',
                        Text(
                          _formatBudget(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.tertiary,
                          ),
                        ),
                      ),
                      _buildInfoRow(
                        'Tercih Edilen Tarih',
                        Text(
                          _job.preferredDate != null
                              ? DateFormat('d MMMM yyyy, EEEE', 'tr')
                                  .format(_job.preferredDate!)
                              : 'Belirtilmedi',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                // Offers section
                const SizedBox(height: AppSpacing.md),
                _buildSection(
                  icon: Icons.receipt_long_rounded,
                  title: 'Teklifler',
                  children: [
                    if (_isLoadingOffers)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_offers == null || _offers!.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          'Henüz teklif gelmedi.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    else
                      ..._offers!.map(_buildOfferTile),
                  ],
                ),
                // Delete button (pending jobs only)
                if (canDelete) ...[
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed:
                          _isDeleting ? null : _confirmDelete,
                      icon: _isDeleting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.white),
                      label: const Text(
                        'Talebi Sil',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                  ),
                ],
                // Cancel button (pending/offered jobs)
                if (canCancel) ...[
                  SizedBox(height: canDelete ? AppSpacing.sm : AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed:
                          _isCancelling ? null : _confirmCancel,
                      icon: _isCancelling
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.cancel_outlined, size: 20),
                      label: const Text(
                        'Talebi İptal Et',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: _statusColor(_job.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _statusColor(_job.status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _statusLabel(_job.status),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _statusColor(_job.status),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        if (_isEditing)
          TextButton(
            onPressed: () {
              setState(() {
                _isEditing = false;
                _titleCtrl.text = _job.title;
                _descriptionCtrl.text = _job.description ?? '';
              });
            },
            child: const Text('İptal'),
          ),
      ],
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, Widget trailing) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(child: trailing),
        ],
      ),
    );
  }

  Widget _buildOfferTile(Offer offer) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₺${offer.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.tertiary,
                ),
              ),
              if (offer.estimatedDuration != null)
                Text(
                  offer.estimatedDuration!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          if (offer.description != null &&
              offer.description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              offer.description!,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            offer.createdAt != null
                ? DateFormat('d MMM yyyy, HH:mm', 'tr').format(offer.createdAt!)
                : '',
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  String _formatBudget() {
    final min = _job.budgetMin;
    final max = _job.budgetMax;
    if (min != null && max != null) {
      return '${min.toStringAsFixed(0)} ₺ - ${max.toStringAsFixed(0)} ₺';
    }
    return 'Belirtilmedi';
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(jobRepositoryProvider);
      final updated = await repo.updateJob(_job.id, {
        'title': _titleCtrl.text.trim(),
        'description':
            _descriptionCtrl.text.trim().isEmpty
                ? null
                : _descriptionCtrl.text.trim(),
      });
      if (mounted) {
        setState(() {
          _job = updated;
          _isEditing = false;
          _isSaving = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Değişiklikler kaydedilemedi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Talebi İptal Et'),
        content: const Text(
          'Bu talebi iptal etmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _cancelJob();
    }
  }

  Future<void> _cancelJob() async {
    setState(() => _isCancelling = true);
    try {
      final updated = await ref
          .read(jobRepositoryProvider)
          .updateJobStatus(_job.id, JobStatus.cancelled);
      if (mounted) {
        setState(() {
          _job = updated;
          _isCancelling = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Talep iptal edildi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isCancelling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İptal işlemi başarısız oldu.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Talebi Sil'),
        content: const Text(
          'Bu talebi kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _deleteJob();
    }
  }

  Future<void> _deleteJob() async {
    setState(() => _isDeleting = true);
    try {
      await ref.read(jobRepositoryProvider).deleteJob(_job.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Talep silindi.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silme işlemi başarısız oldu.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Color _statusColor(JobStatus status) {
    return switch (status) {
      JobStatus.pending => AppColors.warning,
      JobStatus.offered => AppColors.secondary,
      JobStatus.accepted || JobStatus.inProgress => AppColors.primary,
      JobStatus.completed => AppColors.tertiary,
      JobStatus.cancelled => AppColors.error,
    };
  }

  String _statusLabel(JobStatus status) {
    return switch (status) {
      JobStatus.pending => 'Teklif Bekleniyor',
      JobStatus.offered => 'Teklifler Alındı',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam Ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal Edildi',
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _bgColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        _label(status),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _bgColor(status),
        ),
      ),
    );
  }

  Color _bgColor(JobStatus s) {
    return switch (s) {
      JobStatus.pending => AppColors.warning,
      JobStatus.offered => AppColors.secondary,
      JobStatus.accepted || JobStatus.inProgress => AppColors.primary,
      JobStatus.completed => AppColors.tertiary,
      JobStatus.cancelled => AppColors.error,
    };
  }

  String _label(JobStatus s) {
    return switch (s) {
      JobStatus.pending => 'Bekliyor',
      JobStatus.offered => 'Teklif var',
      JobStatus.accepted => 'Onaylandı',
      JobStatus.inProgress => 'Devam ediyor',
      JobStatus.completed => 'Tamamlandı',
      JobStatus.cancelled => 'İptal',
    };
  }
}
