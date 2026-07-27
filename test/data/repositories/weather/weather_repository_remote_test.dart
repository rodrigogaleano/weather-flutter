import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository_remote.dart';
import 'package:weather_flutter/data/services/geocoding_service.dart';
import 'package:weather_flutter/data/services/weather_service.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';
import '../../../support/result_helpers.dart';

class _MockWeatherService extends Mock implements WeatherService {}

class _MockGeocodingService extends Mock implements GeocodingService {}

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
  late _MockWeatherService weatherService;
  late _MockGeocodingService geocodingService;
  late WeatherRepositoryRemote repository;

  setUp(() {
    weatherService = _MockWeatherService();
    geocodingService = _MockGeocodingService();
    repository = WeatherRepositoryRemote(
      weatherService: weatherService,
      geocodingService: geocodingService,
    );
  });

  group('currentWeather', () {
    test('forwards the location coordinates', () async {
      when(
        () => weatherService.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => Result.ok(_reading));

      final result = await repository.currentWeather(_tokyo);

      expect(okValue(result), _reading);
      verify(
        () => weatherService.fetchCurrent(
          latitude: 35.6895,
          longitude: 139.69171,
        ),
      ).called(1);
    });

    test('passes the failure through untouched', () async {
      when(
        () => weatherService.fetchCurrent(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => const Result.error(WeatherFailure.network));

      final result = await repository.currentWeather(_tokyo);

      expect(errorFailure(result), WeatherFailure.network);
    });
  });

  group('searchLocations', () {
    test('forwards the query and language', () async {
      when(
        () => geocodingService.search(any(), language: any(named: 'language')),
      ).thenAnswer((_) async => const Result.ok([_tokyo]));

      final result = await repository.searchLocations('Tok', language: 'pt');

      expect(okValue(result), [_tokyo]);
      verify(() => geocodingService.search('Tok', language: 'pt')).called(1);
    });

    test('defaults the language to english', () async {
      when(
        () => geocodingService.search(any(), language: any(named: 'language')),
      ).thenAnswer((_) async => const Result.ok([]));

      await repository.searchLocations('Tok');

      verify(() => geocodingService.search('Tok', language: 'en')).called(1);
    });
  });
}
