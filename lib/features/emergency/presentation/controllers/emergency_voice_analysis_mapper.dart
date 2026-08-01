class VoiceDescriptionCleaner {
  static String clean(String description, String transcript) {
    final hasReporterLanguage = _hasReporterLanguage(description);
    final cleaned = description
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(
          RegExp(r'^(kullanıcı|müşteri|kişi)\s*,?\s+', caseSensitive: false),
          '',
        )
        .replaceFirst(
          RegExp(
            r'\s+(belirtiyor|ifade ediyor|söylüyor|aktarıyor)\.?$',
            caseSensitive: false,
          ),
          '.',
        )
        .trim();

    if (!hasReporterLanguage && !_hasReporterLanguage(cleaned)) {
      return cleaned;
    }

    return _cleanTranscriptFallback(transcript);
  }

  static bool _hasReporterLanguage(String value) {
    return RegExp(
      r'\b(kullanıcı|müşteri|kişi|belirtiyor|ifade ediyor|söylüyor|aktarıyor)\b',
      caseSensitive: false,
    ).hasMatch(value);
  }

  static String _cleanTranscriptFallback(String transcript) {
    return transcript
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(
          RegExp(r'\b(aracım|arabam)\b', caseSensitive: false),
          (_) => 'Araç',
        )
        .replaceAllMapped(
          RegExp(r'\bistiyorum\b', caseSensitive: false),
          (_) => 'gerekiyor',
        )
        .trim();
  }
}
