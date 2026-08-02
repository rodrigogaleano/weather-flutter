import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/data/data_sources/locations_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/settings_local_data_source.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';
import 'package:weather_flutter/utils/json.dart';

const _themeModeKey = 'settings.theme_mode';
const _temperatureUnitKey = 'settings.temperature_unit';
const _languageKey = 'settings.language';
const _savedLocationsKey = 'locations.saved';

class SharedPreferencesLocalDataSource
    implements SettingsLocalDataSource, LocationsLocalDataSource {
  SharedPreferencesLocalDataSource({required this.preferences});

  final SharedPreferences preferences;

  @override
  ThemeMode readThemeMode() =>
      _themeModeOf(preferences.getString(_themeModeKey));

  @override
  TemperatureUnit readTemperatureUnit() =>
      _temperatureUnitOf(preferences.getString(_temperatureUnitKey));

  @override
  AppLanguage? readLanguage() {
    final code = preferences.getString(_languageKey);
    return code == null ? null : AppLanguage.fromLanguageCode(code);
  }

  @override
  Future<void> writeThemeMode(ThemeMode mode) async {
    await preferences.setString(_themeModeKey, mode.name);
  }

  @override
  Future<void> writeTemperatureUnit(TemperatureUnit unit) async {
    await preferences.setString(_temperatureUnitKey, unit.name);
  }

  /// Stored as the bare language code, which is also what the geocoding
  /// search sends to Open-Meteo.
  @override
  Future<void> writeLanguage(AppLanguage language) async {
    await preferences.setString(_languageKey, language.locale.languageCode);
  }

  /// One unreadable entry discards the whole list. The alternative is a screen
  /// stuck on an error the user has no way to clear.
  @override
  List<Location> readSaved() {
    final encoded = preferences.getString(_savedLocationsKey);
    if (encoded == null) return const [];

    try {
      return jsonArray(jsonDecode(encoded)).map(Location.fromJson).toList();
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> writeSaved(List<Location> locations) async {
    await preferences.setString(
      _savedLocationsKey,
      jsonEncode([for (final location in locations) location.toJson()]),
    );
  }
}

ThemeMode _themeModeOf(String? name) => ThemeMode.values.firstWhere(
  (mode) => mode.name == name,
  orElse: () => ThemeMode.system,
);

TemperatureUnit _temperatureUnitOf(String? name) =>
    TemperatureUnit.values.firstWhere(
      (unit) => unit.name == name,
      orElse: () => TemperatureUnit.celsius,
    );
