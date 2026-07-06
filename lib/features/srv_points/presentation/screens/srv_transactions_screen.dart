import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/srv_transaction_filter.dart';
import '../../../profile/presentation/controllers/profile_setup_controller.dart';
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
  SrvTransactionFilter? _activeFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profileState = ref.watch(profileSetupControllerProvider);
    final isProvider = profileState.selectedRole.name == 'provider';

    final filters = <SrvTransactionFilter?>[
      SrvTransactionFilter.all,
      SrvTransactionFilter.earned,
      if (!isProvider) SrvTransactionFilter.sent,
      SrvTransactionFilter.spent,
      SrvTransactionFilter.pending,
      SrvTransactionFilter.underReview,
    ];

    final transactionsAsync = ref.watch(
      isProvider
          ? providerTransactionsProvider(_activeFilter)
          : customerTransactionsProvider(_activeFilter),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionHistory)),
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
                itemCount: filters.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final filter = filters[index];
                  final label = filter?.label(context.l10n) ??
                      SrvTransactionFilter.all.label(context.l10n);
                  final isActive = _activeFilter == filter;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isActive,
                    onSelected: (_) {
                      setState(() {
                        _activeFilter =
                            _activeFilter == filter ? null : filter;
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
                    Text(
                      l10n.transactionHistoryLoadFailed,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      onPressed: () {
                        ref.invalidate(
                          isProvider
                              ? providerTransactionsProvider(_activeFilter)
                              : customerTransactionsProvider(_activeFilter),
                        );
                      },
                      child: Text(l10n.tryAgainLabel),
                    ),
                  ],
                ),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return Center(
                    child: SrvEmptyState(
                      icon: Icons.receipt_long_outlined,
                      text: l10n.noTransactionsYet,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(
                      isProvider
                          ? providerTransactionsProvider(_activeFilter)
                          : customerTransactionsProvider(_activeFilter),
                    );
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverList.builder(
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          return SrvTransactionTile(
                            transaction: transactions[index],
                          );
                        },
                      ),
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: SrvNonCashDisclosure(),
                        ),
                      ),
                    ],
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
