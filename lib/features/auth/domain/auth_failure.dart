class AuthFailure {
  const AuthFailure._(this.type, this.message);

  const AuthFailure.invalidCredentials()
    : this._(AuthFailureType.invalidCredentials, 'E-posta veya şifre hatalı.');

  const AuthFailure.network()
    : this._(
        AuthFailureType.network,
        'Bağlantı sorunu oluştu. Lütfen tekrar deneyin.',
      );

  const AuthFailure.otpExpired()
    : this._(AuthFailureType.otpExpired, 'Doğrulama kodunun süresi doldu.');

  const AuthFailure.otpInvalid()
    : this._(AuthFailureType.otpInvalid, 'Doğrulama kodu hatalı.');

  const AuthFailure.emailAlreadyExists()
    : this._(
        AuthFailureType.emailAlreadyExists,
        'Bu e-posta adresiyle kayıtlı bir hesap var.',
      );

  const AuthFailure.phoneAlreadyExists()
    : this._(
        AuthFailureType.phoneAlreadyExists,
        'Bu telefon numarasıyla kayıtlı bir hesap var.',
      );

  const AuthFailure.notConfigured()
    : this._(
        AuthFailureType.notConfigured,
        'Supabase yapılandırması henüz tamamlanmadı.',
      );

  const AuthFailure.unknown()
    : this._(
        AuthFailureType.unknown,
        'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
      );

  final AuthFailureType type;
  final String message;

  static AuthFailure fromAuthException(String message) {
    final normalized = message.toLowerCase();
    if (normalized.contains('invalid') || normalized.contains('credential')) {
      return const AuthFailure.invalidCredentials();
    }
    if (normalized.contains('expired')) return const AuthFailure.otpExpired();
    if ((normalized.contains('email') && normalized.contains('exist')) ||
        normalized.contains('already registered') ||
        normalized.contains('already exists') ||
        normalized.contains('user already')) {
      return const AuthFailure.emailAlreadyExists();
    }
    if (normalized.contains('phone') && normalized.contains('exist')) {
      return const AuthFailure.phoneAlreadyExists();
    }
    return const AuthFailure.unknown();
  }
}

enum AuthFailureType {
  invalidCredentials,
  network,
  otpExpired,
  otpInvalid,
  emailAlreadyExists,
  phoneAlreadyExists,
  notConfigured,
  unknown,
}
