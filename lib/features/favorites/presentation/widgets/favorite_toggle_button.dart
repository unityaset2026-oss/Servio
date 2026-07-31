import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/user_role.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../controllers/favorite_providers.dart';

class FavoriteToggleButton extends ConsumerStatefulWidget {
  const FavoriteToggleButton({
    super.key,
    required this.providerId,
    this.size = 24,
  });

  final String providerId;
  final double size;

  @override
  ConsumerState<FavoriteToggleButton> createState() =>
      _FavoriteToggleButtonState();
}

class _FavoriteToggleButtonState extends ConsumerState<FavoriteToggleButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    if (!mounted) return;
    final uid = ref.read(authControllerProvider).session?.user.id;
    if (uid != null) {
      ref
          .read(
            favoriteToggleControllerProvider((
              customerId: uid,
              providerId: widget.providerId,
            )).notifier,
          )
          .check();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.read(authControllerProvider);
    final user = authState.session?.user;
    if (user == null) return const SizedBox.shrink();
    if (user.role != UserRole.customer) return const SizedBox.shrink();

    final uid = user.id;

    final toggleState = ref.watch(
      favoriteToggleControllerProvider((
        customerId: uid,
        providerId: widget.providerId,
      )),
    );

    if (toggleState == null) return const SizedBox.shrink();

    return IconButton(
      icon: Icon(
        toggleState ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
        color: toggleState ? AppColors.error : AppColors.textMuted,
        size: widget.size,
      ),
      onPressed: () {
        ref
            .read(
              favoriteToggleControllerProvider((
                customerId: uid,
                providerId: widget.providerId,
              )).notifier,
            )
            .toggle();
      },
      tooltip: toggleState
          ? context.l10n.removeFromFavorites
          : context.l10n.addToFavorites,
    );
  }
}
