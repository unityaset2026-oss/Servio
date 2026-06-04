typedef ValidatorFn = String? Function(String? value);

class Validators {
  const Validators._();

  // -- Temel ---------------------------------------------------------------

  /// Boş veya sadece boşluk karakteri olamaz.
  static String? required(String? value, [String label = 'Bu alan']) {
    if (value == null || value.trim().isEmpty) {
      return '$label zorunludur';
    }
    return null;
  }

  /// Birden çok validator'ı sırayla çalıştırır, ilk hatayı döndürür.
  static ValidatorFn compose(List<ValidatorFn> validators) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  // -- Metin ---------------------------------------------------------------

  static ValidatorFn minLength(int min, [String label = 'Bu alan']) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length < min) return '$label en az $min karakter olmalıdır';
      return null;
    };
  }

  static ValidatorFn maxLength(int max, [String label = 'Bu alan']) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      if (value.length > max) return '$label en fazla $max karakter olabilir';
      return null;
    };
  }

  static ValidatorFn betweenLength(
    int min,
    int max, [
    String label = 'Bu alan',
  ]) {
    return compose([minLength(min, label), maxLength(max, label)]);
  }

  // -- Telefon -------------------------------------------------------------

  /// Türkiye cep telefonu numarası: 5xx xxx xx xx.
  static String? phone(String? value) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\D'), '');
    final localNumber = cleaned.length == 11 && cleaned.startsWith('0')
        ? cleaned.substring(1)
        : cleaned;
    if (!RegExp(r'^5\d{9}$').hasMatch(localNumber)) {
      return 'Geçerli bir telefon numarası giriniz (5xxxxxxxxx)';
    }
    return null;
  }

  // -- E-posta -------------------------------------------------------------

  static String? email(String? value) {
    if (value == null || value.isEmpty) return null;
    if (!RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(value.trim())) {
      return 'Geçerli bir e-posta adresi giriniz';
    }
    return null;
  }

  // -- Password ------------------------------------------------------------

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Şifre zorunludur';
    if (value.length < 8) return 'Şifre en az 8 karakter olmalıdır';
    if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
      return 'Şifre en az bir harf içermelidir';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Şifre en az bir rakam içermelidir';
    }
    return null;
  }

  // -- TC Kimlik No --------------------------------------------------------

  /// TC Kimlik Numarası: 11 haneli, ilk hane 0 olamaz, son 2 hane checksum.
  static String? tckn(String? value) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^[1-9]\d{10}$').hasMatch(cleaned)) {
      return 'TC Kimlik Numarası 11 haneli olmalıdır';
    }

    final digits = cleaned.split('').map(int.parse).toList();

    // 1,3,5,7,9. hanelerin toplamının 7 katından 2,4,6,8. haneler çıkarılır,
    // mod 10 → 10. haneyi verir
    final oddSum = digits[0] + digits[2] + digits[4] + digits[6] + digits[8];
    final evenSum = digits[1] + digits[3] + digits[5] + digits[7];
    if ((oddSum * 7 - evenSum) % 10 != digits[9]) {
      return 'Geçerli bir TC Kimlik Numarası giriniz';
    }

    // İlk 10 hanenin toplamının mod 10 → 11. haneyi verir
    final first10Sum = digits.take(10).fold<int>(0, (a, b) => a + b);
    if (first10Sum % 10 != digits[10]) {
      return 'Geçerli bir TC Kimlik Numarası giriniz';
    }

    return null;
  }

  // -- IBAN ----------------------------------------------------------------

  /// Türkiye IBAN: TR ile başlar, 26 haneli.
  static String? iban(String? value) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (!RegExp(r'^TR\d{24}$').hasMatch(cleaned)) {
      return 'Geçerli bir IBAN giriniz (TR ile başlamalı, 26 haneli)';
    }
    if (!_hasValidIbanChecksum(cleaned)) {
      return 'Geçerli bir IBAN giriniz';
    }
    return null;
  }

  // -- Vergi No ------------------------------------------------------------

  /// 10 haneli vergi numarası.
  static String? taxNumber(String? value) {
    if (value == null || value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{10}$').hasMatch(cleaned)) {
      return 'Vergi numarası 10 haneli olmalıdır';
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
      return 'Geçerli bir vergi numarası giriniz';
    }

    return null;
  }

  // -- Sayısal -------------------------------------------------------------

  static String? positiveNumber(String? value, [String label = 'Bu alan']) {
    if (value == null || value.isEmpty) return null;
    final number = double.tryParse(value);
    if (number == null) return '$label geçerli bir sayı olmalıdır';
    if (number <= 0) return '$label sıfırdan büyük olmalıdır';
    return null;
  }

  static ValidatorFn minValue(num min, [String label = 'Bu alan']) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final number = double.tryParse(value);
      if (number == null) return '$label geçerli bir sayı olmalıdır';
      if (number < min) return '$label en az $min olmalıdır';
      return null;
    };
  }

  static ValidatorFn maxValue(num max, [String label = 'Bu alan']) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      final number = double.tryParse(value);
      if (number == null) return '$label geçerli bir sayı olmalıdır';
      if (number > max) return '$label en fazla $max olabilir';
      return null;
    };
  }

  static ValidatorFn rangeValue(num min, num max, [String label = 'Bu alan']) {
    return compose([minValue(min, label), maxValue(max, label)]);
  }

  /// Tam sayı olmalı (ondalık kabul edilmez).
  static String? integer(String? value, [String label = 'Bu alan']) {
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) return '$label tam sayı olmalıdır';
    return null;
  }

  /// 1-5 arası puan.
  static String? rating(String? value) {
    if (value == null || value.isEmpty) return null;
    final number = int.tryParse(value);
    if (number == null) return 'Puan geçerli bir sayı olmalıdır';
    if (number < 1 || number > 5) return 'Puan 1 ile 5 arasında olmalıdır';
    return null;
  }

  // -- Tarih ---------------------------------------------------------------

  /// Tarih bugünden sonra olmalı.
  static String? futureDate(DateTime? value, [String label = 'Bu alan']) {
    if (value == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(value.year, value.month, value.day);
    if (!date.isAfter(today)) {
      return '$label bugünden sonraki bir tarih olmalıdır';
    }
    return null;
  }

  // -- Fiyat aralığı -------------------------------------------------------

  /// min <= max olmalı. İki ayrı değer için çapraz validator.
  static String? budgetRange(String? minStr, String? maxStr) {
    if (minStr == null || maxStr == null || minStr.isEmpty || maxStr.isEmpty) {
      return null;
    }
    final min = double.tryParse(minStr);
    final max = double.tryParse(maxStr);
    if (min == null || max == null) return null;
    if (min > max) return 'Minimum bütçe maksimum bütçeden büyük olamaz';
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
