import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/data_sources/weather_cache_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository_impl.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../../support/result_helpers.dart';

class _MockRemoteDataSource extends Mock implements WeatherRemoteDataSource {}

class _MockWeatherCache extends Mock implements WeatherCacheLocalDataSource {}

const _tokyo = Location(
  name: 'Tokyo',
  latitude: 35.6895,
  longitude: 139.69171,
  country: 'Japan',
);

final _reading = CurrentWeather(
  temperature: 24,
  condition: WeatherCondition.clearSky,
  minTemperature: 19,
  maxTemperature: 27,
  humidity: 62,
  windSpeed: 12,
  uvIndex: 5,
  observedAt: DateTime(2026, 7, 26, 9, 32),
);

void main() {
  late _MockRemoteDataSource remote;
  late _MockWeatherCache cache;
  late WeatherRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(_tokyo.coordinates);
    registerFallbackValue(_reading);
  });

  setUp(() {
    remote = _MockRemoteDataSource();
    cache = _MockWeatherCache();
    when(() => cache.readWeather(any())).thenReturn(null);
    when(() => cache.writeWeather(any(), any())).thenAnswer((_) async {});
    repository = WeatherRepositoryImpl(remote: remote, cache: cache);
  });

  group('currentWeather', () {
    test('forwards the coordinates', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => Result.ok(_reading));

      final result = await repository.currentWeather(_tokyo.coordinates);

      expect(okValue(result).weather, _reading);
      expect(okValue(result).fromCache, isFalse);
      verify(
        () => remote.fetchCurrent(latitude: 35.6895, longitude: 139.69171),
      ).called(1);
    });

    test('stores every reading it fetches', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => Result.ok(_reading));

      await repository.currentWeather(_tokyo.coordinates);

      verify(
        () => cache.writeWeather(_tokyo.coordinates, _reading),
      ).called(1);
    });

    test('serves the stored reading when the fetch fails', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => const Result.error(WeatherFailure.network));
      when(() => cache.readWeather(_tokyo.coordinates)).thenReturn(_reading);

      final result = await repository.currentWeather(_tokyo.coordinates);

      expect(okValue(result).weather, _reading);
      expect(okValue(result).fromCache, isTrue);
    });

    test('reads the cache for the spot it was asked about', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => const Result.error(WeatherFailure.network));

      await repository.currentWeather(_tokyo.coordinates);

      verify(() => cache.readWeather(_tokyo.coordinates)).called(1);
    });

    test('a malformed payload also falls back to the cache', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => const Result.error(WeatherFailure.badResponse));
      when(() => cache.readWeather(any())).thenReturn(_reading);

      final result = await repository.currentWeather(_tokyo.coordinates);

      expect(okValue(result).fromCache, isTrue);
    });

    test('passes the failure through when nothing was ever stored', () async {
      when(
        () => remote.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => const Result.error(WeatherFailure.network));

      final result = await repository.currentWeather(_tokyo.coordinates);

      expect(errorFailure(result), WeatherFailure.network);
    });
  });

  group('searchLocations', () {
    test('forwards the query and language', () async {
      when(
        () => remote.search(any(), language: any(named: 'language')),
      ).thenAnswer((_) async => const Result.ok([_tokyo]));

      final result = await repository.searchLocations('Tok', language: 'pt');

      expect(okValue(result), [_tokyo]);
      verify(() => remote.search('Tok', language: 'pt')).called(1);
    });

    test('defaults the language to english', () async {
      when(
        () => remote.search(any(), language: any(named: 'language')),
      ).thenAnswer((_) async => const Result.ok([]));

      await repository.searchLocations('Tok');

      verify(() => remote.search('Tok', language: 'en')).called(1);
    });
  });
}
