import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/ui/search/search_cubit.dart';
import 'package:weather_flutter/ui/search/search_state.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

class _MockLocationsRepository extends Mock implements LocationsRepository {}

/// Longer than the debounce, so the lookup a test expects has run by the time
/// the emissions are compared.
const _afterDebounce = Duration(milliseconds: 400);

void main() {
  late _MockWeatherRepository weather;
  late _MockLocationsRepository locations;

  setUpAll(() => registerFallbackValue(tokyo));

  setUp(() {
    weather = _MockWeatherRepository();
    locations = _MockLocationsRepository();
    when(() => locations.save(any())).thenAnswer((_) async {});
  });

  SearchCubit build() => SearchCubit(weather: weather, locations: locations);

  void stubResults(List<Location> results) {
    when(
      () => weather.searchLocations(any(), language: any(named: 'language')),
    ).thenAnswer((_) async => Result.ok(results));
  }

  void stubFailure(WeatherFailure failure) {
    when(
      () => weather.searchLocations(any(), language: any(named: 'language')),
    ).thenAnswer((_) async => Result.error(failure));
  }

  group('search', () {
    blocTest<SearchCubit, SearchState>(
      'leaves a single letter alone, which would match half the planet',
      build: build,
      act: (cubit) => cubit.search('T', language: 'en'),
      wait: _afterDebounce,
      expect: () => const [SearchInitial()],
      verify: (_) => verifyNever(
        () => weather.searchLocations(any(), language: any(named: 'language')),
      ),
    );

    blocTest<SearchCubit, SearchState>(
      'reports what the geocoder matched',
      build: build,
      setUp: () => stubResults([tokyo, delhi]),
      act: (cubit) => cubit.search('Tok', language: 'en'),
      wait: _afterDebounce,
      expect: () => const [
        SearchResults([tokyo, delhi]),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'treats an empty list as no matches rather than as a failure',
      build: build,
      setUp: () => stubResults(const []),
      act: (cubit) => cubit.search('Zephyria', language: 'en'),
      wait: _afterDebounce,
      expect: () => const [SearchNoMatches('Zephyria')],
    );

    blocTest<SearchCubit, SearchState>(
      'carries the query into the failure, so the retry can repeat it',
      build: build,
      setUp: () => stubFailure(WeatherFailure.network),
      act: (cubit) => cubit.search('Tok', language: 'en'),
      wait: _afterDebounce,
      expect: () => const [SearchFailure('Tok', WeatherFailure.network)],
    );

    blocTest<SearchCubit, SearchState>(
      'asks once for a burst of keystrokes, with the last of them',
      build: build,
      setUp: () => stubResults([tokyo]),
      act: (cubit) => cubit
        ..search('To', language: 'en')
        ..search('Tok', language: 'en')
        ..search('Toky', language: 'en'),
      wait: _afterDebounce,
      expect: () => const [
        SearchResults([tokyo]),
      ],
      verify: (_) => verify(
        () => weather.searchLocations('Toky', language: 'en'),
      ).called(1),
    );

    blocTest<SearchCubit, SearchState>(
      'emptying the field goes back to the initial state',
      build: build,
      setUp: () => stubResults([tokyo]),
      act: (cubit) async {
        cubit.search('Tok', language: 'en');
        await Future<void>.delayed(_afterDebounce);
        cubit.search('', language: 'en');
      },
      expect: () => const [
        SearchResults([tokyo]),
        SearchInitial(),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'searches in the language the screen is showing',
      build: build,
      setUp: () => stubResults([tokyo]),
      act: (cubit) => cubit.search('Tok', language: 'pt'),
      wait: _afterDebounce,
      verify: (_) => verify(
        () => weather.searchLocations('Tok', language: 'pt'),
      ).called(1),
    );

    blocTest<SearchCubit, SearchState>(
      'drops a lookup that lands after the screen is gone',
      build: build,
      setUp: () => stubResults([tokyo]),
      act: (cubit) => cubit.search('Tok', language: 'en'),
      // Closing before the timer fires: nothing is emitted and nothing throws.
      expect: () => const <SearchState>[],
    );
  });

  group('save', () {
    blocTest<SearchCubit, SearchState>(
      'stores the picked city and leaves the results alone',
      build: build,
      act: (cubit) => cubit.save(tokyo),
      expect: () => const <SearchState>[],
      verify: (_) => verify(() => locations.save(tokyo)).called(1),
    );
  });
}
