import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/ui/detail/detail_cubit.dart';
import 'package:weather_flutter/ui/detail/detail_state.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

class _MockLocationsRepository extends Mock implements LocationsRepository {}

void main() {
  late _MockWeatherRepository weather;
  late _MockLocationsRepository locations;

  setUpAll(() => registerFallbackValue(here));

  setUp(() {
    weather = _MockWeatherRepository();
    locations = _MockLocationsRepository();
    when(() => locations.saved).thenReturn([tokyo]);
  });

  DetailCubit build() => DetailCubit(weather: weather, locations: locations);

  void stubWeather(CurrentWeather reading, {bool fromCache = false}) {
    when(() => weather.currentWeather(any())).thenAnswer(
      (_) async => Result<WeatherReading, WeatherFailure>.ok(
        WeatherReading(weather: reading, fromCache: fromCache),
      ),
    );
  }

  blocTest<DetailCubit, DetailState>(
    'names the reading after the saved place at those coordinates',
    setUp: () => stubWeather(weatherAt(24)),
    build: build,
    act: (cubit) => cubit.load(tokyo.coordinates),
    skip: 1,
    expect: () => [
      DetailState(
        status: DetailStatus.success,
        location: tokyo,
        weather: weatherAt(24),
      ),
    ],
  );

  blocTest<DetailCubit, DetailState>(
    'leaves the place null for the device position, which has no name',
    setUp: () => stubWeather(weatherAt(18)),
    build: build,
    act: (cubit) => cubit.load(here),
    skip: 1,
    expect: () => [
      DetailState(status: DetailStatus.success, weather: weatherAt(18)),
    ],
  );

  blocTest<DetailCubit, DetailState>(
    'reports an unreachable reading as a failure',
    setUp: () {
      when(() => weather.currentWeather(any())).thenAnswer(
        (_) async => const Result<WeatherReading, WeatherFailure>.error(
          WeatherFailure.network,
        ),
      );
    },
    build: build,
    act: (cubit) => cubit.load(tokyo.coordinates),
    skip: 1,
    expect: () => const [
      DetailState(
        status: DetailStatus.failure,
        location: tokyo,
        failure: WeatherFailure.network,
      ),
    ],
  );

  blocTest<DetailCubit, DetailState>(
    'flags a reading the repository served from the cache',
    setUp: () => stubWeather(weatherAt(24), fromCache: true),
    build: build,
    act: (cubit) => cubit.load(tokyo.coordinates),
    skip: 1,
    expect: () => [
      DetailState(
        status: DetailStatus.success,
        location: tokyo,
        weather: weatherAt(24),
        isOffline: true,
      ),
    ],
  );

  blocTest<DetailCubit, DetailState>(
    'drops the flag once a fresh reading lands',
    setUp: () => stubWeather(weatherAt(24), fromCache: true),
    build: build,
    act: (cubit) async {
      await cubit.load(tokyo.coordinates);
      stubWeather(weatherAt(26));
      await cubit.load(tokyo.coordinates);
    },
    skip: 3,
    expect: () => [
      DetailState(
        status: DetailStatus.success,
        location: tokyo,
        weather: weatherAt(26),
      ),
    ],
  );

  blocTest<DetailCubit, DetailState>(
    'keeps the previous reading on screen while a refresh runs',
    setUp: () => stubWeather(weatherAt(24)),
    build: build,
    act: (cubit) async {
      await cubit.load(tokyo.coordinates);
      stubWeather(weatherAt(26));
      await cubit.load(tokyo.coordinates);
    },
    skip: 2,
    expect: () => [
      DetailState(
        status: DetailStatus.loading,
        location: tokyo,
        weather: weatherAt(24),
      ),
      DetailState(
        status: DetailStatus.success,
        location: tokyo,
        weather: weatherAt(26),
      ),
    ],
  );
}
