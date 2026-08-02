import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

/// Carries no status enum, unlike the other features: preferences hydrate from
/// a synchronous cache before the first frame, so there is no loading state to
/// render and no failure state to reach.
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.language,
  });

  final ThemeMode themeMode;
  final TemperatureUnit temperatureUnit;

  /// Null follows the device locale. The screen offers no way back to null
  /// once a language is picked, so [copyWith] needs no sentinel to clear it.
  final AppLanguage? language;

  SettingsState copyWith({
    ThemeMode? themeMode,
    TemperatureUnit? temperatureUnit,
    AppLanguage? language,
  }) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    language: language ?? this.language,
  );

  @override
  List<Object?> get props => [themeMode, temperatureUnit, language];
}
