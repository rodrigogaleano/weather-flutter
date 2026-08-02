import 'dart:ui' show Locale;

enum AppLanguage {
  english(Locale('en'), 'English'),
  portuguese(Locale('pt'), 'Português'),
  spanish(Locale('es'), 'Español'),
  german(Locale('de'), 'Deutsch');

  const AppLanguage(this.locale, this.endonym);

  final Locale locale;

  /// The language's own name, identical in every locale by definition, so it
  /// lives here instead of the ARB files where a translator would localize it
  /// and break the list.
  final String endonym;

  /// Matches on the language code alone: the device may report `pt_BR`.
  static AppLanguage fromLanguageCode(String code) => values.firstWhere(
    (language) => language.locale.languageCode == code,
    orElse: () => english,
  );
}
