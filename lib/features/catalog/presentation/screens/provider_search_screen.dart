import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';

/// Placeholder screen for provider search (full implementation in Sprint 3).
class ProviderSearchScreen extends ConsumerWidget {
  const ProviderSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hizmet Veren Ara')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Arama ve filtreleme özellikleri yakında eklenecek.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
