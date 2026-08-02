import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/data/data_sources/shared_preferences_local_data_source.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

const _themeModeKey = 'settings.theme_mode';
const _temperatureUnitKey = 'settings.temperature_unit';
const _languageKey = 'settings.language';

Future<SharedPreferencesLocalDataSource> _sourceWith(
  Map<String, Object> values,
) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferencesLocalDataSource(
    preferences: await SharedPreferences.getInstance(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('reads', () {
    test('defaults on an empty store', () async {
      final source = await _sourceWith({});

      expect(source.readThemeMode(), ThemeMode.system);
      expect(source.readTemperatureUnit(), TemperatureUnit.celsius);
      expect(source.readLanguage(), isNull);
    });

    test('returns the stored values', () async {
      final source = await _sourceWith({
        _themeModeKey: 'dark',
        _temperatureUnitKey: 'fahrenheit',
        _languageKey: 'pt',
      });

      expect(source.readThemeMode(), ThemeMode.dark);
      expect(source.readTemperatureUnit(), TemperatureUnit.fahrenheit);
      expect(source.readLanguage(), AppLanguage.portuguese);
    });

    test('falls back when the stored value is unrecognised', () async {
      final source = await _sourceWith({
        _themeModeKey: 'sepia',
        _temperatureUnitKey: 'kelvin',
        _languageKey: 'ja',
      });

      expect(source.readThemeMode(), ThemeMode.system);
      expect(source.readTemperatureUnit(), TemperatureUnit.celsius);
      expect(source.readLanguage(), AppLanguage.english);
    });
  });

  group('writes', () {
    test('stores each value in the format the reads expect', () async {
      final source = await _sourceWith({});

      await source.writeThemeMode(ThemeMode.dark);
      await source.writeTemperatureUnit(TemperatureUnit.fahrenheit);
      await source.writeLanguage(AppLanguage.portuguese);

      expect(source.preferences.getString(_themeModeKey), 'dark');
      expect(source.preferences.getString(_temperatureUnitKey), 'fahrenheit');
      expect(source.preferences.getString(_languageKey), 'pt');
    });
  });
}
