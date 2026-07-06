import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'locale_controller.dart';

final localeControllerProvider =
    StateNotifierProvider<LocaleController, AppLanguage>(
      (ref) => LocaleController(),
    );
