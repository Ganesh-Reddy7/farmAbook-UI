import 'dart:ui';

/// Languages of the app, each named in its own language.
enum AppLanguage {
  english('en', 'English'),
  telugu('te', 'తెలుగు'),
  hindi('hi', 'हिन्दी');

  const AppLanguage(this.code, this.nativeName);
  final String code;
  final String nativeName;

  Locale get locale => Locale(code);

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// The first of the phone's languages the app has, otherwise English.
  static AppLanguage ofPhone(List<Locale> phone) {
    for (final locale in phone) {
      final language = fromCode(locale.languageCode);
      if (language != null) return language;
    }
    return english;
  }
}
