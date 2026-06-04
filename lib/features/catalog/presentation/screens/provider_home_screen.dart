import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_providers.dart';

class ProviderHomeScreen extends ConsumerWidget {
  const ProviderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSigningOut = ref.watch(authControllerProvider).isSigningOut;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Servio Hizmet Veren'),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            onPressed: isSigningOut
                ? null
                : () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: const Center(child: Text('Hizmet veren panel iskeleti hazır')),
    );
  }
}
