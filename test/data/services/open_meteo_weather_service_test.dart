import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/services/open_meteo_weather_service.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

import '../../support/fake_api_service.dart';
import '../../support/result_helpers.dart';

const _payload = '''
{
  "current": {
    "time": "2026-07-26T09:30",
    "temperature_2m": 24.3,
    "relative_humidity_2m": 62,
    "wind_speed_10m": 12.4,
    "weather_code": 2
  },
  "daily": {
    "time": ["2026-07-26"],
    "temperature_2m_max": [27.1],
    "temperature_2m_min": [19.2],
    "uv_index_max": [5.15]
  }
}
''';

void main() {
  group('OpenMeteoWeatherService.fetchCurrent', () {
    test('reads every field off the payload', () async {
      final service = OpenMeteoWeatherService(
        api: FakeApiService.respondingWith(_payload),
      );

      final result = await service.fetchCurrent(
        latitude: -23.55,
        longitude: -46.63,
      );

      final weather = okValue(result);
      expect(weather.temperature, 24.3);
      expect(weather.condition, WeatherCondition.partlyCloudy);
      expect(weather.minTemperature, 19.2);
      expect(weather.maxTemperature, 27.1);
      expect(weather.humidity, 62);
      expect(weather.windSpeed, 12.4);
      expect(weather.uvIndex, 5.15);
      expect(weather.observedAt, DateTime(2026, 7, 26, 9, 30));
    });

    test('asks for the fields the screens render', () async {
      final api = FakeApiService.respondingWith(_payload);
      final service = OpenMeteoWeatherService(api: api);

      await service.fetchCurrent(latitude: -23.55, longitude: -46.63);

      expect(api.path, '/forecast');
      expect(api.queryParameters!['latitude'], -23.55);
      expect(api.queryParameters!['longitude'], -46.63);
      expect(
        api.queryParameters!['current'],
        'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
      );
      expect(
        api.queryParameters!['daily'],
        'temperature_2m_max,temperature_2m_min,uv_index_max',
      );
      expect(api.queryParameters!['timezone'], 'auto');
    });

    test('reports a payload missing fields as a bad response', () async {
      final service = OpenMeteoWeatherService(
        api: FakeApiService.respondingWith('{"current": {}, "daily": {}}'),
      );

      final result = await service.fetchCurrent(latitude: 0, longitude: 0);

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('reports an empty daily series as a bad response', () async {
      const body =
          '{"current":{"time":"2026-07-26T09:30","temperature_2m":1,'
          '"relative_humidity_2m":1,"wind_speed_10m":1,"weather_code":0},'
          '"daily":{"temperature_2m_max":[],"temperature_2m_min":[],'
          '"uv_index_max":[]}}';
      final service = OpenMeteoWeatherService(
        api: FakeApiService.respondingWith(body),
      );

      final result = await service.fetchCurrent(latitude: 0, longitude: 0);

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('maps every transport failure onto the weather vocabulary', () async {
      const expected = {
        ApiFailure.network: WeatherFailure.network,
        ApiFailure.badResponse: WeatherFailure.badResponse,
        ApiFailure.unknown: WeatherFailure.unknown,
      };

      for (final entry in expected.entries) {
        final service = OpenMeteoWeatherService(
          api: FakeApiService.failingWith(entry.key),
        );

        final result = await service.fetchCurrent(latitude: 0, longitude: 0);

        expect(errorFailure(result), entry.value, reason: '${entry.key}');
      }
    });
  });
}
