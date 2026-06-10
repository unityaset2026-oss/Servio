class ProfileFailure {
  const ProfileFailure._(this.type, this.message);

  const ProfileFailure.notConfigured()
    : this._(
        ProfileFailureType.notConfigured,
        'Supabase yapılandırması henüz tamamlanmadı.',
      );

  const ProfileFailure.network()
    : this._(
        ProfileFailureType.network,
        'Bağlantı sorunu oluştu. Lütfen tekrar deneyin.',
      );

  const ProfileFailure.unknown()
    : this._(
        ProfileFailureType.unknown,
        'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
      );

  const ProfileFailure.validation(String message)
    : this._(ProfileFailureType.validation, message);

  const ProfileFailure.database(String message)
    : this._(ProfileFailureType.database, message);

  final ProfileFailureType type;
  final String message;
}

enum ProfileFailureType {
  notConfigured,
  network,
  validation,
  database,
  unknown,
}
