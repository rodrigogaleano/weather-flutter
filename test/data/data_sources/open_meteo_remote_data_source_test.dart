import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/data/api/api_client.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/data_sources/open_meteo_remote_data_source.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

import '../../support/fake_api_client.dart';
import '../../support/result_helpers.dart';

const _forecastPayload = '''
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

const _searchPayload = '''
{
  "results": [
    {
      "id": 3448439,
      "name": "São Paulo",
      "latitude": -23.5475,
      "longitude": -46.63611,
      "country": "Brazil",
      "admin1": "São Paulo"
    },
    {
      "id": 5391811,
      "name": "San Diego",
      "latitude": 32.71533,
      "longitude": -117.15726,
      "country": "United States",
      "admin1": "California"
    }
  ]
}
''';

const Map<ApiFailure, WeatherFailure> _transportFailures = {
  ApiFailure.network: WeatherFailure.network,
  ApiFailure.badResponse: WeatherFailure.badResponse,
  ApiFailure.unknown: WeatherFailure.unknown,
};

void main() {
  group('OpenMeteoRemoteDataSource.fetchCurrent', () {
    test('reads every field off the payload', () async {
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith(_forecastPayload),
      );

      final result = await dataSource.fetchCurrent(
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

    test('asks the forecast host for the fields the screens render', () async {
      final api = FakeApiClient.respondingWith(_forecastPayload);
      final dataSource = OpenMeteoRemoteDataSource(api: api);

      await dataSource.fetchCurrent(latitude: -23.55, longitude: -46.63);

      expect(api.host, OpenMeteoHost.forecast);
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
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith('{"current": {}, "daily": {}}'),
      );

      final result = await dataSource.fetchCurrent(latitude: 0, longitude: 0);

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('reports an empty daily series as a bad response', () async {
      const body =
          '{"current":{"time":"2026-07-26T09:30","temperature_2m":1,'
          '"relative_humidity_2m":1,"wind_speed_10m":1,"weather_code":0},'
          '"daily":{"temperature_2m_max":[],"temperature_2m_min":[],'
          '"uv_index_max":[]}}';
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith(body),
      );

      final result = await dataSource.fetchCurrent(latitude: 0, longitude: 0);

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('maps every transport failure onto the weather vocabulary', () async {
      for (final entry in _transportFailures.entries) {
        final dataSource = OpenMeteoRemoteDataSource(
          api: FakeApiClient.failingWith(entry.key),
        );

        final result = await dataSource.fetchCurrent(latitude: 0, longitude: 0);

        expect(errorFailure(result), entry.value, reason: '${entry.key}');
      }
    });
  });

  group('OpenMeteoRemoteDataSource.search', () {
    test('maps every result onto a location', () async {
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith(_searchPayload),
      );

      final result = await dataSource.search('Sa');

      final locations = okValue(result);
      expect(locations, hasLength(2));
      expect(locations.first.name, 'São Paulo');
      expect(locations.first.latitude, -23.5475);
      expect(locations.first.longitude, -46.63611);
      expect(locations.first.region, 'São Paulo');
      expect(locations.first.country, 'Brazil');
      expect(locations.last.region, 'California');
      expect(locations.last.country, 'United States');
    });

    test('treats a payload without results as an empty list', () async {
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith('{}'),
      );

      final result = await dataSource.search('Zephyria');

      expect(okValue(result), isEmpty);
    });

    test('leaves region and country null when absent', () async {
      const body =
          '{"results":[{"name":"Nowhere","latitude":1.5,"longitude":2.5}]}';
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith(body),
      );

      final result = await dataSource.search('Nowhere');

      final location = okValue(result).single;
      expect(location.region, isNull);
      expect(location.country, isNull);
    });

    test('asks the geocoding host for the query and language', () async {
      final api = FakeApiClient.respondingWith('{}');
      final dataSource = OpenMeteoRemoteDataSource(api: api);

      await dataSource.search('Sa', language: 'pt');

      expect(api.host, OpenMeteoHost.geocoding);
      expect(api.path, '/search');
      expect(api.queryParameters!['name'], 'Sa');
      expect(api.queryParameters!['language'], 'pt');
    });

    test('reports a result missing its name as a bad response', () async {
      const body = '{"results":[{"latitude":1.5,"longitude":2.5}]}';
      final dataSource = OpenMeteoRemoteDataSource(
        api: FakeApiClient.respondingWith(body),
      );

      final result = await dataSource.search('Sa');

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('maps every transport failure onto the weather vocabulary', () async {
      for (final entry in _transportFailures.entries) {
        final dataSource = OpenMeteoRemoteDataSource(
          api: FakeApiClient.failingWith(entry.key),
        );

        final result = await dataSource.search('Sa');

        expect(errorFailure(result), entry.value, reason: '${entry.key}');
      }
    });
  });
}
