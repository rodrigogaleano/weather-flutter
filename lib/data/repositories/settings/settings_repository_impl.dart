import 'package:flutter/material.dart' show ThemeMode;
import 'package:weather_flutter/data/data_sources/settings_local_data_source.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required this.local});

  final SettingsLocalDataSource local;

  @override
  ThemeMode get themeMode => local.readThemeMode();

  @override
  TemperatureUnit get temperatureUnit => local.readTemperatureUnit();

  @override
  AppLanguage? get language => local.readLanguage();

  @override
  Future<void> saveThemeMode(ThemeMode mode) => local.writeThemeMode(mode);

  @override
  Future<void> saveTemperatureUnit(TemperatureUnit unit) =>
      local.writeTemperatureUnit(unit);

  @override
  Future<void> saveLanguage(AppLanguage language) =>
      local.writeLanguage(language);
}
