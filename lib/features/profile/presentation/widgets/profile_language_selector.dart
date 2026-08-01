import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/profile.dart';
import '../controllers/profile_providers.dart';
import 'profile_tab_section.dart';

class ProfileLanguageSelector extends ConsumerWidget {
  const ProfileLanguageSelector({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(localeControllerProvider);

    return MenuRow(
      title: context.l10n.language,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            language.nativeName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColors.textMuted,
          ),
        ],
      ),
      onTap: () => _showLanguageSheet(context, ref, language),
    );
  }

  Future<void> _showLanguageSheet(
    BuildContext context,
    WidgetRef ref,
    AppLanguage currentLanguage,
  ) async {
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.selectLanguage,
                    style: Theme.of(sheetContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              _LanguageOptionTile(
                language: AppLanguage.tr,
                title: l10n.turkish,
                selected: currentLanguage == AppLanguage.tr,
              ),
              _LanguageOptionTile(
                language: AppLanguage.en,
                title: l10n.english,
                selected: currentLanguage == AppLanguage.en,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );

    if (selected == null || selected == currentLanguage) return;
    if (!context.mounted) return;
    await _updateLanguage(context, ref, selected, currentLanguage);
  }

  Future<void> _updateLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguage selected,
    AppLanguage previous,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final localeController = ref.read(localeControllerProvider.notifier);
    await localeController.setLanguage(selected);

    final result = await ref
        .read(profileRepositoryProvider)
        .updatePreferredLanguage(
          userId: profile.id,
          languageCode: selected.code,
        );

    final didUpdate = result.when(success: (_) => true, failure: (_) => false);
    if (!context.mounted) return;

    if (didUpdate) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.languageUpdated)));
      return;
    }

    await localeController.setLanguage(previous);
    messenger.showSnackBar(SnackBar(content: Text(l10n.languageUpdateFailed)));
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.language,
    required this.title,
    required this.selected,
  });

  final AppLanguage language;
  final String title;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
      onTap: () => Navigator.of(context).pop(language),
    );
  }
}
