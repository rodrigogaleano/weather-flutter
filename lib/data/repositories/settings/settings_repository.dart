import 'package:flutter/material.dart' show ThemeMode;
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

/// The only repository that does not return `Result`: reads come from a
/// synchronous local cache that cannot fail, and a failed write has no
/// recovery path the UI could offer.
abstract class SettingsRepository {
  ThemeMode get themeMode;

  TemperatureUnit get temperatureUnit;

  AppLanguage? get language;

  Future<void> saveThemeMode(ThemeMode mode);

  Future<void> saveTemperatureUnit(TemperatureUnit unit);

  Future<void> saveLanguage(AppLanguage language);
}
