import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../domain/provider_document.dart';

import 'profile_tab_section.dart';

class PortfolioThumb extends StatelessWidget {
  const PortfolioThumb({super.key, this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: AppCachedImage(
        imageUrl: imageUrl,
        borderRadius: BorderRadius.circular(AppRadius.md),
        fit: BoxFit.cover,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// SECTION CARD
// ═══════════════════════════════════════════════════════

Widget documentsBadge(BuildContext context, List<ProviderDocument> documents) {
  if (documents.isEmpty) return ProfileBadge.orange(context.l10n.missing);

  final approvedCount = documents
      .where((document) => document.status == ProviderDocumentStatus.approved)
      .length;
  if (approvedCount == documents.length) {
    return ProfileBadge.green(context.l10n.approved);
  }
  return ProfileBadge.orange(
    context.l10n.approvedCount(approvedCount, documents.length),
  );
}
