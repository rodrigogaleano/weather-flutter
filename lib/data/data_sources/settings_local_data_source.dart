import 'package:flutter/material.dart' show ThemeMode;
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

abstract class SettingsLocalDataSource {
  ThemeMode readThemeMode();

  TemperatureUnit readTemperatureUnit();

  /// Null means the user never chose, so the device locale still wins.
  AppLanguage? readLanguage();

  Future<void> writeThemeMode(ThemeMode mode);

  Future<void> writeTemperatureUnit(TemperatureUnit unit);

  Future<void> writeLanguage(AppLanguage language);
}
