class AuthFailure {
  const AuthFailure._(this.type, this.message);

  const AuthFailure.invalidCredentials()
    : this._(
        AuthFailureType.invalidCredentials,
        'E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.',
      );

  const AuthFailure.network()
    : this._(
        AuthFailureType.network,
        'Bağlantı sorunu oluştu. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );

  const AuthFailure.otpExpired()
    : this._(
        AuthFailureType.otpExpired,
        'Doğrulama kodunun süresi doldu. Yeni bir kod isteyip tekrar deneyin.',
      );

  const AuthFailure.otpInvalid()
    : this._(
        AuthFailureType.otpInvalid,
        'Doğrulama kodu hatalı. Kodu kontrol edip tekrar deneyin.',
      );

  const AuthFailure.emailAlreadyExists()
    : this._(
        AuthFailureType.emailAlreadyExists,
        'Bu e-posta adresiyle kayıtlı bir hesap bulunuyor. Giriş yapabilir veya şifrenizi sıfırlayabilirsiniz.',
      );

  const AuthFailure.phoneAlreadyExists()
    : this._(
        AuthFailureType.phoneAlreadyExists,
        'Bu telefon numarası zaten kullanımda. Giriş yapmayı deneyin veya farklı bir numara girin.',
      );

  const AuthFailure.rateLimited()
    : this._(
        AuthFailureType.rateLimited,
        'Çok fazla deneme yapıldı. Lütfen biraz bekleyip tekrar deneyin.',
      );

  const AuthFailure.phoneNotRegistered()
    : this._(
        AuthFailureType.phoneNotRegistered,
        'Bu telefon numarasıyla kayıtlı bir hesap bulunamadı.',
      );

  const AuthFailure.smsProviderUnavailable()
    : this._(
        AuthFailureType.smsProviderUnavailable,
        'SMS gönderilemedi. Lütfen daha sonra tekrar deneyin.',
      );

  const AuthFailure.notConfigured()
    : this._(
        AuthFailureType.notConfigured,
        'Uygulama yapılandırması henüz tamamlanmadı.',
      );

  const AuthFailure.unknown()
    : this._(
        AuthFailureType.unknown,
        'Beklenmeyen bir hata oluştu. Lütfen daha sonra tekrar deneyin.',
      );

  final AuthFailureType type;
  final String message;

  static AuthFailure fromAuthException(String message) {
    final normalized = message.toLowerCase();
    if (normalized.contains('rate') ||
        normalized.contains('too many') ||
        normalized.contains('429') ||
        normalized.contains('after')) {
      return const AuthFailure.rateLimited();
    }
    if (normalized.contains('invalid') || normalized.contains('credential')) {
      return const AuthFailure.invalidCredentials();
    }
    if (normalized.contains('expired')) return const AuthFailure.otpExpired();
    if (normalized.contains('sms') ||
        normalized.contains('netgsm') ||
        normalized.contains('provider')) {
      return const AuthFailure.smsProviderUnavailable();
    }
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
  rateLimited,
  phoneNotRegistered,
  smsProviderUnavailable,
  notConfigured,
  unknown,
}
