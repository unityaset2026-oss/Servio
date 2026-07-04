import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/localization/locale_providers.dart';
import 'core/router/app_router.dart';
import 'core/services/fcm_initializer.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';

class ServioApp extends ConsumerWidget {
  const ServioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final language = ref.watch(localeControllerProvider);

    final app = MaterialApp.router(
      title: 'Servio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );

    if (kIsWeb) return app;
    return FcmInitializer(child: app);
  }
}
