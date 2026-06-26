import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class ServiceCompletionConfirmScreen extends ConsumerStatefulWidget {
  const ServiceCompletionConfirmScreen({
    super.key,
    required this.jobId,
    required this.appointmentId,
  });

  final String jobId;
  final String appointmentId;

  @override
  ConsumerState<ServiceCompletionConfirmScreen> createState() =>
      _ServiceCompletionConfirmScreenState();
}

class _ServiceCompletionConfirmScreenState
    extends ConsumerState<ServiceCompletionConfirmScreen> {
  int? _selectedIndex;
  bool _isSubmitting = false;

  static const _options = [
    (
      title: 'Memnun kaldım',
      description: 'Hizmetten memnun kaldım.',
      icon: Icons.sentiment_satisfied_alt_rounded,
      color: AppColors.tertiary,
      srvImpact: 'Hizmet veren +5 SRV kazanır',
    ),
    (
      title: 'Orta / Kararsızım',
      description: 'Hizmet orta seviyedeydi.',
      icon: Icons.sentiment_neutral_rounded,
      color: AppColors.warning,
      srvImpact: 'Hizmet veren 0 SRV kazanır',
    ),
    (
      title: 'Memnun kalmadım',
      description: 'Hizmetten memnun kalmadım.',
      icon: Icons.sentiment_dissatisfied_rounded,
      color: AppColors.error,
      srvImpact: 'Hizmet veren -5 SRV kaybeder',
    ),
  ];

  Future<void> _confirm() async {
    if (_selectedIndex == null) return;

    final satisfactions = ['satisfied', 'neutral', 'dissatisfied'];

    setState(() {
      _isSubmitting = true;
    });

    try {
      final repo = ref.read(srvPointsRepositoryProvider);
      final result = await repo.confirmServiceCompletion(
        jobId: widget.jobId,
        appointmentId: widget.appointmentId,
        satisfaction: satisfactions[_selectedIndex!],
      );

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      await _showSuccessDialog(result);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Onaylama sırasında bir hata oluştu: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _showSuccessDialog(Map<String, dynamic> result) async {
    final earned = result['points_earned'] ?? 10;
    final total = result['wallet_total'] ?? 0;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 56,
                color: AppColors.tertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Hizmet Onaylandı',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tebrikler! $earned SRV Puan kazandınız.',
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tertiarySwatch.last,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Toplam SRV Bakiyeniz: $total',
                  style: const TextStyle(
                    color: AppColors.tertiary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ctx.pop();
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tamam'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hizmet Onayı')),
      body: _isSubmitting
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'Onaylanıyor...',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'İş Özeti',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'İş No: ${widget.jobId}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        const Text(
                          'Hizmet tamamlandı. Lütfen memnuniyet durumunuzu belirtin.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SrvInfoNotice(
                    icon: Icons.info_outline_rounded,
                    message:
                        'Hizmeti doğruladığınızda 10 SRV Puan kazanırsınız.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...List.generate(_options.length, (index) {
                    final option = _options[index];
                    final isSelected = _selectedIndex == index;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < _options.length - 1 ? AppSpacing.sm : 0,
                      ),
                      child: SatisfactionChoiceCard(
                        title: option.title,
                        description: option.description,
                        icon: option.icon,
                        color: option.color,
                        srvImpact: option.srvImpact,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed:
                          _selectedIndex != null && !_isSubmitting
                              ? _confirm
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.surfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      child: const Text(
                        'Onayla',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton.icon(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            title: const Text('Sorun Bildir'),
                            content: const Text(
                              'Yaşadığınız sorunu destek ekibimize bildirmek için '
                              'iletişime geçebilirsiniz. Bildirdiğiniz sorun '
                              'incelenecek ve size dönüş yapılacaktır.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => ctx.pop(),
                                child: const Text('Kapat'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  ctx.pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Destek ekibine bildirim gönderildi.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Bildir'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    icon: const Icon(
                      Icons.report_problem_outlined,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    label: const Text(
                      'Sorun Bildir',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
