import 'package:flutter/foundation.dart';

void logNonBlockingError(String context, Object error) {
  debugPrint('$context: $error');
}
