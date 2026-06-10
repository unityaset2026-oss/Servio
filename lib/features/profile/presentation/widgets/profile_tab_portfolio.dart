import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../domain/provider_document.dart';


import 'profile_tab_section.dart';
import 'profile_tab_helpers.dart';

class PortfolioThumb extends StatelessWidget {
  const PortfolioThumb({super.key, this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        height: 88,
        color: AppColors.surfaceVariant,
        child: isNotBlank(imageUrl)
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(
                    Icons.broken_image_rounded,
                    color: AppColors.textMuted,
                    size: 24,
                  ),
                ),
              )
            : const Center(
                child: Icon(
                  Icons.image_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
              ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
// SECTION CARD
// ═══════════════════════════════════════════════════════


Widget documentsBadge(List<ProviderDocument> documents) {
  if (documents.isEmpty) return const ProfileBadge.orange('Eksik');

  final approvedCount = documents
      .where((document) => document.status == ProviderDocumentStatus.approved)
      .length;
  if (approvedCount == documents.length) {
    return const ProfileBadge.green('Onaylı');
  }
  return ProfileBadge.orange('$approvedCount/${documents.length} Onaylı');
}

