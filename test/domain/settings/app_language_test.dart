import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';

void main() {
  group('fromLanguageCode', () {
    test('resolves every supported language', () {
      expect(AppLanguage.fromLanguageCode('en'), AppLanguage.english);
      expect(AppLanguage.fromLanguageCode('pt'), AppLanguage.portuguese);
      expect(AppLanguage.fromLanguageCode('es'), AppLanguage.spanish);
      expect(AppLanguage.fromLanguageCode('de'), AppLanguage.german);
    });

    test('falls back to english for an unsupported code', () {
      expect(AppLanguage.fromLanguageCode('ja'), AppLanguage.english);
      expect(AppLanguage.fromLanguageCode(''), AppLanguage.english);
    });
  });

  group('endonym', () {
    test('names each language in itself', () {
      expect(AppLanguage.english.endonym, 'English');
      expect(AppLanguage.portuguese.endonym, 'Português');
      expect(AppLanguage.spanish.endonym, 'Español');
      expect(AppLanguage.german.endonym, 'Deutsch');
    });
  });
}
