import '../../l10n/generated/app_localizations.dart';
import '../utils/phone_number.dart';

typedef ValidatorFn = String? Function(String? value);

class Validators {
  const Validators._();

  static String? required(
    String? value, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    if (value == null || value.trim().isEmpty) {
      if (l10n != null) return l10n.validationRequired(label);
      return label == 'This field' ? 'Bu alan zorunludur' : '$label zorunludur';
    }
    return null;
  }

  static ValidatorFn compose(List<ValidatorFn> validators) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  static ValidatorFn minLength(
    int min, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length < min) {
        return l10n != null
            ? l10n.validationMinLength(label, min)
            : '$label must be at least $min characters';
      }
      return null;
    };
  }

  static ValidatorFn maxLength(
    int max, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length > max) {
        return l10n != null
            ? l10n.validationMaxLength(label, max)
            : '$label can be at most $max characters';
      }
      return null;
    };
  }

  static ValidatorFn betweenLength(
    int min,
    int max, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return compose([minLength(min, label, l10n), maxLength(max, label, l10n)]);
  }

  static String? phone(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    if (!isValidPhoneNumber(value)) {
      return l10n != null
          ? l10n.validationPhone
          : 'Please enter a valid phone number';
    }
    return null;
  }

  static String? email(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    if (!RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(value.trim())) {
      return l10n != null
          ? l10n.validationEmail
          : 'Please enter a valid email address';
    }
    return null;
  }

  static String? password(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) {
      return l10n != null
          ? l10n.validationPasswordRequired
          : 'Password is required';
    }
    if (value.length < 8) {
      return l10n != null
          ? l10n.validationPasswordMinLength
          : 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
      return l10n != null
          ? l10n.validationPasswordLetter
          : 'Password must contain at least one letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return l10n != null
          ? l10n.validationPasswordDigit
          : 'Password must contain at least one digit';
    }
    return null;
  }

  /// Turkish ID Number: 11 digits, first digit cannot be 0.
  static String? tckn(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^[1-9]\d{10}$').hasMatch(cleaned)) {
      return l10n != null
          ? l10n.validationTcknLength
          : 'Turkish ID Number must be 11 digits';
    }

    final digits = cleaned.split('').map(int.parse).toList();

    final oddSum = digits[0] + digits[2] + digits[4] + digits[6] + digits[8];
    final evenSum = digits[1] + digits[3] + digits[5] + digits[7];
    if ((oddSum * 7 - evenSum) % 10 != digits[9]) {
      return l10n != null
          ? l10n.validationTcknInvalid
          : 'Please enter a valid Turkish ID Number';
    }

    final first10Sum = digits.take(10).fold<int>(0, (a, b) => a + b);
    if (first10Sum % 10 != digits[10]) {
      return l10n != null
          ? l10n.validationTcknInvalid
          : 'Please enter a valid Turkish ID Number';
    }

    return null;
  }

  /// Turkey IBAN: starts with TR, 26 characters.
  static String? iban(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (!RegExp(r'^TR\d{24}$').hasMatch(cleaned)) {
      return l10n != null
          ? l10n.validationIbanFormat
          : 'Please enter a valid IBAN (must start with TR, 26 characters)';
    }
    if (!_hasValidIbanChecksum(cleaned)) {
      return l10n != null
          ? l10n.validationIbanInvalid
          : 'Please enter a valid IBAN';
    }
    return null;
  }

  /// 10-digit tax number.
  static String? taxNumber(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{10}$').hasMatch(cleaned)) {
      return l10n != null
          ? l10n.validationTaxNumberLength
          : 'Tax number must be 10 digits';
    }

    final digits = cleaned.split('').map(int.parse).toList();
    var sum = 0;
    for (var i = 0; i < 9; i++) {
      final digit = (digits[i] + (9 - i)) % 10;
      var weighted = (digit * (1 << (9 - i))) % 9;
      if (weighted == 0 && digit != 0) {
        weighted = 9;
      }
      sum += weighted;
    }
    final checkDigit = (10 - (sum % 10)) % 10;
    if (checkDigit != digits[9]) {
      return l10n != null
          ? l10n.validationTaxNumberInvalid
          : 'Please enter a valid tax number';
    }

    return null;
  }

  static String? identityOrTaxNumber(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value
        .replaceAll(RegExp(r'[\s-]+'), '')
        .trim()
        .toUpperCase();

    if (RegExp(r'^\d{11}$').hasMatch(cleaned)) {
      if (cleaned.startsWith('9')) return null;
      return tckn(cleaned, l10n);
    }

    if (RegExp(r'^\d{10}$').hasMatch(cleaned)) {
      return taxNumber(cleaned, l10n);
    }

    if (RegExp(r'^[A-Z0-9]{5,20}$').hasMatch(cleaned) &&
        RegExp(r'[A-Z]').hasMatch(cleaned)) {
      return null;
    }

    return l10n != null
        ? l10n.identityOrTaxNumberLengthError
        : 'Enter a valid TCKN, YKN, passport number, or tax number';
  }

  static String? positiveNumber(
    String? value, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    if (value == null || value.isEmpty) return null;
    final number = double.tryParse(value);
    if (number == null) {
      return l10n != null
          ? l10n.validationNumber(label)
          : '$label must be a valid number';
    }
    if (number <= 0) {
      return l10n != null
          ? l10n.validationPositive(label)
          : '$label must be greater than zero';
    }
    return null;
  }

  static ValidatorFn minValue(
    num min, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final number = double.tryParse(value);
      if (number == null) {
        return l10n != null
            ? l10n.validationNumber(label)
            : '$label must be a valid number';
      }
      if (number < min) {
        return l10n != null
            ? l10n.validationMin(label, min)
            : '$label must be at least $min';
      }
      return null;
    };
  }

  static ValidatorFn maxValue(
    num max, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final number = double.tryParse(value);
      if (number == null) {
        return l10n != null
            ? l10n.validationNumber(label)
            : '$label must be a valid number';
      }
      if (number > max) {
        return l10n != null
            ? l10n.validationMax(label, max)
            : '$label can be at most $max';
      }
      return null;
    };
  }

  static ValidatorFn rangeValue(
    num min,
    num max, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    return compose([minValue(min, label, l10n), maxValue(max, label, l10n)]);
  }

  static String? integer(
    String? value, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) {
      return l10n != null
          ? l10n.validationInteger(label)
          : '$label must be an integer';
    }
    return null;
  }

  static String? rating(String? value, [AppLocalizations? l10n]) {
    if (value == null || value.isEmpty) return null;
    final number = int.tryParse(value);
    if (number == null) {
      return l10n != null
          ? l10n.validationRatingNumber
          : 'Rating must be a valid number';
    }
    if (number < 1 || number > 5) {
      return l10n != null
          ? l10n.validationRatingRange
          : 'Rating must be between 1 and 5';
    }
    return null;
  }

  static String? futureDate(
    DateTime? value, [
    String label = 'This field',
    AppLocalizations? l10n,
  ]) {
    if (value == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(value.year, value.month, value.day);
    if (!date.isAfter(today)) {
      return l10n != null
          ? l10n.validationFutureDate(label)
          : '$label must be a future date';
    }
    return null;
  }

  static String? budgetRange(
    String? minStr,
    String? maxStr, [
    AppLocalizations? l10n,
  ]) {
    if (minStr == null || maxStr == null || minStr.isEmpty || maxStr.isEmpty) {
      return null;
    }
    final min = double.tryParse(minStr);
    final max = double.tryParse(maxStr);
    if (min == null || max == null) return null;
    if (min > max) {
      return l10n != null
          ? l10n.validationBudgetRange
          : 'Minimum budget cannot be greater than maximum budget';
    }
    return null;
  }

  static bool _hasValidIbanChecksum(String iban) {
    final rearranged = '${iban.substring(4)}${iban.substring(0, 4)}';
    var remainder = 0;

    for (final codeUnit in rearranged.codeUnits) {
      if (codeUnit >= 48 && codeUnit <= 57) {
        remainder = (remainder * 10 + codeUnit - 48) % 97;
      } else if (codeUnit >= 65 && codeUnit <= 90) {
        final value = codeUnit - 55;
        remainder = (remainder * 100 + value) % 97;
      } else {
        return false;
      }
    }

    return remainder == 1;
  }
}
