import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/data_sources/settings_local_data_source.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository_impl.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

class _MockLocalDataSource extends Mock implements SettingsLocalDataSource {}

void main() {
  late _MockLocalDataSource local;
  late SettingsRepositoryImpl repository;

  setUp(() {
    local = _MockLocalDataSource();
    repository = SettingsRepositoryImpl(local: local);
  });

  group('reads', () {
    test('forwards every getter to the data source', () {
      when(local.readThemeMode).thenReturn(ThemeMode.dark);
      when(local.readTemperatureUnit).thenReturn(TemperatureUnit.fahrenheit);
      when(local.readLanguage).thenReturn(AppLanguage.portuguese);

      expect(repository.themeMode, ThemeMode.dark);
      expect(repository.temperatureUnit, TemperatureUnit.fahrenheit);
      expect(repository.language, AppLanguage.portuguese);
    });

    test('surfaces an unset language as null', () {
      when(local.readLanguage).thenReturn(null);

      expect(repository.language, isNull);
    });
  });

  group('writes', () {
    test('forwards the theme mode', () async {
      when(
        () => local.writeThemeMode(ThemeMode.light),
      ).thenAnswer((_) async {});

      await repository.saveThemeMode(ThemeMode.light);

      verify(() => local.writeThemeMode(ThemeMode.light)).called(1);
    });

    test('forwards the temperature unit', () async {
      when(
        () => local.writeTemperatureUnit(TemperatureUnit.fahrenheit),
      ).thenAnswer((_) async {});

      await repository.saveTemperatureUnit(TemperatureUnit.fahrenheit);

      verify(
        () => local.writeTemperatureUnit(TemperatureUnit.fahrenheit),
      ).called(1);
    });

    test('forwards the language', () async {
      when(
        () => local.writeLanguage(AppLanguage.german),
      ).thenAnswer((_) async {});

      await repository.saveLanguage(AppLanguage.german);

      verify(() => local.writeLanguage(AppLanguage.german)).called(1);
    });
  });
}
