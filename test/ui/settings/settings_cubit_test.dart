import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';
import 'package:weather_flutter/ui/settings/settings_state.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockSettingsRepository repository;

  setUp(() {
    repository = _MockSettingsRepository();
    when(() => repository.themeMode).thenReturn(ThemeMode.system);
    when(() => repository.temperatureUnit).thenReturn(TemperatureUnit.celsius);
    when(() => repository.language).thenReturn(null);
  });

  group('load', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits the persisted trio',
      setUp: () {
        when(() => repository.themeMode).thenReturn(ThemeMode.dark);
        when(
          () => repository.temperatureUnit,
        ).thenReturn(TemperatureUnit.fahrenheit);
        when(() => repository.language).thenReturn(AppLanguage.german);
      },
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.load(),
      expect: () => const [
        SettingsState(
          themeMode: ThemeMode.dark,
          temperatureUnit: TemperatureUnit.fahrenheit,
          language: AppLanguage.german,
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'still emits once when the stored values match the defaults',
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.load(),
      expect: () => const [SettingsState()],
    );

    blocTest<SettingsCubit, SettingsState>(
      'leaves the language null when none was ever picked',
      setUp: () {
        when(() => repository.themeMode).thenReturn(ThemeMode.light);
      },
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.load(),
      expect: () => const [SettingsState(themeMode: ThemeMode.light)],
    );
  });

  group('setThemeMode', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits the new mode and persists it',
      setUp: () {
        when(
          () => repository.saveThemeMode(ThemeMode.dark),
        ).thenAnswer((_) async {});
      },
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.setThemeMode(ThemeMode.dark),
      expect: () => const [SettingsState(themeMode: ThemeMode.dark)],
      verify: (_) {
        verify(() => repository.saveThemeMode(ThemeMode.dark)).called(1);
      },
    );
  });

  group('setTemperatureUnit', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits the new unit and leaves the other fields alone',
      setUp: () {
        when(
          () => repository.saveTemperatureUnit(TemperatureUnit.fahrenheit),
        ).thenAnswer((_) async {});
      },
      build: () => SettingsCubit(repository: repository),
      seed: () => const SettingsState(themeMode: ThemeMode.dark),
      act: (cubit) => cubit.setTemperatureUnit(TemperatureUnit.fahrenheit),
      expect: () => const [
        SettingsState(
          themeMode: ThemeMode.dark,
          temperatureUnit: TemperatureUnit.fahrenheit,
        ),
      ],
      verify: (_) {
        verify(
          () => repository.saveTemperatureUnit(TemperatureUnit.fahrenheit),
        ).called(1);
      },
    );
  });

  group('setLanguage', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits the new language and persists it',
      setUp: () {
        when(
          () => repository.saveLanguage(AppLanguage.portuguese),
        ).thenAnswer((_) async {});
      },
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.setLanguage(AppLanguage.portuguese),
      expect: () => const [SettingsState(language: AppLanguage.portuguese)],
      verify: (_) {
        verify(() => repository.saveLanguage(AppLanguage.portuguese)).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'pins the effective language even when it does not change the state',
      setUp: () {
        when(
          () => repository.saveLanguage(AppLanguage.english),
        ).thenAnswer((_) async {});
      },
      build: () => SettingsCubit(repository: repository),
      act: (cubit) => cubit.setLanguage(AppLanguage.english),
      expect: () => const [SettingsState(language: AppLanguage.english)],
      verify: (_) {
        verify(() => repository.saveLanguage(AppLanguage.english)).called(1);
      },
    );
  });
}
