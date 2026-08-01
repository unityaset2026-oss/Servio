String normalizePhoneNumber(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';

  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';

  if (trimmed.startsWith('+')) {
    return '+$digits';
  }

  if (digits.startsWith('00') && digits.length > 2) {
    return '+${digits.substring(2)}';
  }

  final turkishDigits = _normalizeLegacyTurkishNumber(digits);
  if (turkishDigits != null) {
    return '+90$turkishDigits';
  }

  return digits;
}

String formatPhoneNumberForDisplay(String value) {
  final normalized = normalizePhoneNumber(value);
  if (normalized.isEmpty) return '';

  if (normalized.startsWith('+90') && normalized.length == 13) {
    final digits = normalized.substring(3);
    return '+90 ${digits.substring(0, 3)} ${digits.substring(3, 6)} '
        '${digits.substring(6, 8)} ${digits.substring(8)}';
  }

  return normalized;
}

bool isValidPhoneNumber(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;

  if (trimmed.startsWith('+')) {
    return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(
      '+${trimmed.replaceAll(RegExp(r'\D'), '')}',
    );
  }

  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('00') && digits.length > 2) {
    return RegExp(r'^00[1-9]\d{7,14}$').hasMatch(digits);
  }

  return RegExp(r'^\d{8,15}$').hasMatch(digits);
}

String? turkishPhoneDigits(String value) {
  final normalized = normalizePhoneNumber(value);
  if (!normalized.startsWith('+90') || normalized.length != 13) {
    return null;
  }
  return normalized.substring(3);
}

String? _normalizeLegacyTurkishNumber(String digits) {
  if (RegExp(r'^5\d{9}$').hasMatch(digits)) {
    return digits;
  }
  if (RegExp(r'^05\d{9}$').hasMatch(digits)) {
    return digits.substring(1);
  }
  if (RegExp(r'^905\d{9}$').hasMatch(digits)) {
    return digits.substring(2);
  }
  return null;
}
