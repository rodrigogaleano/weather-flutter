import 'package:weather_flutter/data/api/api_service.dart';
import 'package:weather_flutter/data/services/failure_mapping.dart';
import 'package:weather_flutter/data/services/geocoding_service.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/json.dart';
import 'package:weather_flutter/utils/result.dart';

const geocodingBaseUrl = 'https://geocoding-api.open-meteo.com/v1';
const _path = '/search';
const _resultCount = 10;

class OpenMeteoGeocodingService implements GeocodingService {
  OpenMeteoGeocodingService({required this.api});

  final ApiService api;

  @override
  Future<Result<List<Location>, WeatherFailure>> search(
    String query, {
    String language = 'en',
  }) async {
    final result = await api.get<List<Location>>(
      _path,
      parse: _toLocations,
      queryParameters: {
        'name': query,
        'count': _resultCount,
        'language': language,
        'format': 'json',
      },
    );

    return switch (result) {
      Ok(:final value) => Result.ok(value),
      Error(:final failure) => Result.error(weatherFailureOf(failure)),
    };
  }
}

List<Location> _toLocations(Object? payload) {
  final json = jsonObject(payload);
  // A search that matched nothing omits `results` entirely.
  if (!json.containsKey('results')) return const [];

  return jsonArray(json['results']).map((entry) {
    final result = jsonObject(entry);
    return Location(
      name: jsonString(result['name']),
      latitude: jsonNumber(result['latitude']).toDouble(),
      longitude: jsonNumber(result['longitude']).toDouble(),
      region: jsonStringOrNull(result['admin1']),
      country: jsonStringOrNull(result['country']),
    );
  }).toList();
}
