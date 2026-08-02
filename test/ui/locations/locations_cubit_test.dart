import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/ui/locations/locations_cubit.dart';
import 'package:weather_flutter/ui/locations/locations_state.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockLocationsRepository extends Mock implements LocationsRepository {}

class _MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late _MockLocationsRepository locations;
  late _MockWeatherRepository weather;

  setUpAll(() {
    registerFallbackValue(tokyo);
    registerFallbackValue(tokyo.coordinates);
  });

  setUp(() {
    locations = _MockLocationsRepository();
    weather = _MockWeatherRepository();
    when(() => locations.saved).thenReturn(const []);
    when(() => locations.remove(any())).thenAnswer((_) async {});
    // The neutral outcome: no row on top and no permission screen, so each
    // test below stays about the saved list.
    when(locations.currentPosition).thenAnswer(
      (_) async => const Result<Coordinates, LocationFailure>.error(
        LocationFailure.unavailable,
      ),
    );
  });

  void stubWeather(Location location, CurrentWeather reading) {
    when(() => weather.currentWeather(location.coordinates)).thenAnswer(
      (_) async => Result<CurrentWeather, WeatherFailure>.ok(reading),
    );
  }

  LocationsCubit build() =>
      LocationsCubit(locations: locations, weather: weather);

  group('load', () {
    blocTest<LocationsCubit, LocationsState>(
      'reports success with an empty list when nothing is saved',
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        LocationsState(status: LocationsStatus.loading),
        LocationsState(status: LocationsStatus.success),
      ],
      verify: (_) => verifyNever(() => weather.currentWeather(any())),
    );

    blocTest<LocationsCubit, LocationsState>(
      'pairs every saved place with its reading, in the stored order',
      setUp: () {
        when(() => locations.saved).thenReturn([tokyo, delhi]);
        stubWeather(tokyo, weatherAt(24));
        stubWeather(delhi, weatherAt(34));
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const LocationsState(status: LocationsStatus.loading),
        LocationsState(
          status: LocationsStatus.success,
          locations: [
            LocationWeather(location: tokyo, weather: weatherAt(24)),
            LocationWeather(location: delhi, weather: weatherAt(34)),
          ],
        ),
      ],
    );

    blocTest<LocationsCubit, LocationsState>(
      'one unreachable reading fails the whole load',
      setUp: () {
        when(() => locations.saved).thenReturn([tokyo, delhi]);
        stubWeather(tokyo, weatherAt(24));
        when(() => weather.currentWeather(delhi.coordinates)).thenAnswer(
          (_) async => const Result<CurrentWeather, WeatherFailure>.error(
            WeatherFailure.network,
          ),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        LocationsState(status: LocationsStatus.loading),
        LocationsState(
          status: LocationsStatus.failure,
          failure: WeatherFailure.network,
        ),
      ],
    );

    blocTest<LocationsCubit, LocationsState>(
      'keeps the rows on screen while a refresh runs',
      setUp: () {
        when(() => locations.saved).thenReturn([tokyo]);
        stubWeather(tokyo, weatherAt(24));
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      skip: 2,
      expect: () => [
        LocationsState(
          status: LocationsStatus.loading,
          locations: [LocationWeather(location: tokyo, weather: weatherAt(24))],
        ),
        LocationsState(
          status: LocationsStatus.success,
          locations: [LocationWeather(location: tokyo, weather: weatherAt(24))],
        ),
      ],
    );

    blocTest<LocationsCubit, LocationsState>(
      'clears a previous failure once the retry succeeds',
      setUp: () {
        when(() => locations.saved).thenReturn([tokyo]);
        var attempt = 0;
        when(() => weather.currentWeather(tokyo.coordinates)).thenAnswer((
          _,
        ) async {
          attempt++;
          return attempt == 1
              ? const Result<CurrentWeather, WeatherFailure>.error(
                  WeatherFailure.network,
                )
              : Result<CurrentWeather, WeatherFailure>.ok(weatherAt(24));
        });
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      skip: 3,
      expect: () => [
        LocationsState(
          status: LocationsStatus.success,
          locations: [LocationWeather(location: tokyo, weather: weatherAt(24))],
        ),
      ],
    );
  });

  group('remove', () {
    blocTest<LocationsCubit, LocationsState>(
      'drops the row and leaves the survivors untouched',
      setUp: () {
        when(() => locations.saved).thenReturn([tokyo, delhi]);
        stubWeather(tokyo, weatherAt(24));
        stubWeather(delhi, weatherAt(34));
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.remove(tokyo);
      },
      skip: 2,
      expect: () => [
        LocationsState(
          status: LocationsStatus.success,
          locations: [
            LocationWeather(location: delhi, weather: weatherAt(34)),
          ],
        ),
      ],
      verify: (_) {
        verify(() => locations.remove(tokyo)).called(1);
        // The survivors' readings did not change because a neighbour left.
        verify(() => weather.currentWeather(any())).called(2);
      },
    );
  });
}
