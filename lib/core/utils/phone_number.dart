String normalizeTurkishMobileNumber(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('90') && digits.length == 12) {
    return digits.substring(2);
  }
  if (digits.startsWith('0') && digits.length == 11) {
    return digits.substring(1);
  }
  return digits;
}

String formatTurkishMobileNumber(String value) {
  final digits = normalizeTurkishMobileNumber(value);
  if (digits.length != 10) return value;
  return '${digits.substring(0, 3)} ${digits.substring(3, 6)} '
      '${digits.substring(6, 8)} ${digits.substring(8)}';
}

bool isValidTurkishMobileNumber(String value) {
  return RegExp(r'^5\d{9}$').hasMatch(normalizeTurkishMobileNumber(value));
}
