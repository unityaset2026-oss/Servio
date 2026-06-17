import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';

/// Placeholder screen for favorite providers (full implementation in Sprint 3).
class FavoriteProvidersScreen extends ConsumerWidget {
  const FavoriteProvidersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favori Ustalarım')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Favori ustalarınız yakında burada listelenecek.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
