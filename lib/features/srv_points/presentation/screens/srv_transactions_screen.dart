import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/srv_providers.dart';
import '../widgets/srv_widgets.dart';

class SrvTransactionsScreen extends ConsumerStatefulWidget {
  const SrvTransactionsScreen({super.key});

  @override
  ConsumerState<SrvTransactionsScreen> createState() =>
      _SrvTransactionsScreenState();
}

class _SrvTransactionsScreenState
    extends ConsumerState<SrvTransactionsScreen> {
  String? _activeFilter;

  static const _filters = <(String label, String? value)>[
    ('Tümü', null),
    ('Kazanılan', 'earning'),
    ('Gönderilen', 'sent'),
    ('Harcama', 'spending'),
    ('Bekleyen', 'pending'),
  ];

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(
      customerTransactionsProvider(_activeFilter),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('SRV Puan Geçmişi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final (label, filterValue) = _filters[index];
                  final isActive = _activeFilter == filterValue;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isActive,
                    onSelected: (_) {
                      setState(() {
                        _activeFilter =
                            _activeFilter == filterValue ? null : filterValue;
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isActive ? Colors.white : AppColors.text,
                      fontSize: 13,
                      fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    side: BorderSide.none,
                    backgroundColor: AppColors.surfaceVariant,
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: transactionsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 48, color: AppColors.error),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'İşlem geçmişi yüklenemedi.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      onPressed: () {
                        ref.invalidate(
                          customerTransactionsProvider(_activeFilter),
                        );
                      },
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const Center(
                    child: SrvEmptyState(
                      icon: Icons.receipt_long_outlined,
                      text: 'Henüz bir SRV işleminiz bulunmuyor.',
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(
                      customerTransactionsProvider(_activeFilter),
                    );
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      return SrvTransactionTile(
                        transaction: transactions[index],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
