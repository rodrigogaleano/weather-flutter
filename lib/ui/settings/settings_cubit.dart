import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';
import 'package:weather_flutter/ui/settings/settings_state.dart';

/// The setters emit before persisting and return void: the write has no
/// outcome the screen could react to, and awaiting it would only delay the
/// frame.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({required this.repository}) : super(const SettingsState());

  final SettingsRepository repository;

  void load() {
    emit(
      SettingsState(
        themeMode: repository.themeMode,
        temperatureUnit: repository.temperatureUnit,
        language: repository.language,
      ),
    );
  }

  void setThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
    unawaited(repository.saveThemeMode(mode));
  }

  void setTemperatureUnit(TemperatureUnit unit) {
    emit(state.copyWith(temperatureUnit: unit));
    unawaited(repository.saveTemperatureUnit(unit));
  }

  void setLanguage(AppLanguage language) {
    emit(state.copyWith(language: language));
    unawaited(repository.saveLanguage(language));
  }
}
