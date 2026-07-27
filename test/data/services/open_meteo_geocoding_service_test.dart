import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/services/open_meteo_geocoding_service.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

import '../../support/fake_api_service.dart';
import '../../support/result_helpers.dart';

const _payload = '''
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

void main() {
  group('OpenMeteoGeocodingService.search', () {
    test('maps every result onto a location', () async {
      final service = OpenMeteoGeocodingService(
        api: FakeApiService.respondingWith(_payload),
      );

      final result = await service.search('Sa');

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
      final service = OpenMeteoGeocodingService(
        api: FakeApiService.respondingWith('{}'),
      );

      final result = await service.search('Zephyria');

      expect(okValue(result), isEmpty);
    });

    test('leaves region and country null when absent', () async {
      const body =
          '{"results":[{"name":"Nowhere","latitude":1.5,"longitude":2.5}]}';
      final service = OpenMeteoGeocodingService(
        api: FakeApiService.respondingWith(body),
      );

      final result = await service.search('Nowhere');

      final location = okValue(result).single;
      expect(location.region, isNull);
      expect(location.country, isNull);
    });

    test('passes the query and language through', () async {
      final api = FakeApiService.respondingWith('{}');
      final service = OpenMeteoGeocodingService(api: api);

      await service.search('Sa', language: 'pt');

      expect(api.path, '/search');
      expect(api.queryParameters!['name'], 'Sa');
      expect(api.queryParameters!['language'], 'pt');
    });

    test('reports a result missing its name as a bad response', () async {
      const body = '{"results":[{"latitude":1.5,"longitude":2.5}]}';
      final service = OpenMeteoGeocodingService(
        api: FakeApiService.respondingWith(body),
      );

      final result = await service.search('Sa');

      expect(errorFailure(result), WeatherFailure.badResponse);
    });

    test('maps every transport failure onto the weather vocabulary', () async {
      const expected = {
        ApiFailure.network: WeatherFailure.network,
        ApiFailure.badResponse: WeatherFailure.badResponse,
        ApiFailure.unknown: WeatherFailure.unknown,
      };

      for (final entry in expected.entries) {
        final service = OpenMeteoGeocodingService(
          api: FakeApiService.failingWith(entry.key),
        );

        final result = await service.search('Sa');

        expect(errorFailure(result), entry.value, reason: '${entry.key}');
      }
    });
  });
}
