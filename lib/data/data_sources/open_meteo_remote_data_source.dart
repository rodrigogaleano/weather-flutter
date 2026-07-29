import 'package:weather_flutter/data/api/api_client.dart';
import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/json.dart';
import 'package:weather_flutter/utils/result.dart';

const _forecastPath = '/forecast';
const _searchPath = '/search';
const _resultCount = 10;

class OpenMeteoRemoteDataSource implements WeatherRemoteDataSource {
  OpenMeteoRemoteDataSource({required this.api});

  final ApiClient api;

  @override
  Future<Result<CurrentWeather, WeatherFailure>> fetchCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final result = await api.get<CurrentWeather>(
      OpenMeteoHost.forecast,
      _forecastPath,
      parse: _toCurrentWeather,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current':
            'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
        'daily': 'temperature_2m_max,temperature_2m_min,uv_index_max',
        'timezone': 'auto',
        'forecast_days': 1,
      },
    );

    return switch (result) {
      Ok(:final value) => Result.ok(value),
      Error(:final failure) => Result.error(_weatherFailureOf(failure)),
    };
  }

  @override
  Future<Result<List<Location>, WeatherFailure>> search(
    String query, {
    String language = 'en',
  }) async {
    final result = await api.get<List<Location>>(
      OpenMeteoHost.geocoding,
      _searchPath,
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
      Error(:final failure) => Result.error(_weatherFailureOf(failure)),
    };
  }
}

WeatherFailure _weatherFailureOf(ApiFailure failure) => switch (failure) {
  ApiFailure.network => WeatherFailure.network,
  ApiFailure.badResponse => WeatherFailure.badResponse,
  ApiFailure.unknown => WeatherFailure.unknown,
};

CurrentWeather _toCurrentWeather(Object? payload) {
  final json = jsonObject(payload);
  final current = jsonObject(json['current']);
  final daily = jsonObject(json['daily']);

  return CurrentWeather(
    temperature: jsonNumber(current['temperature_2m']).toDouble(),
    condition: WeatherCondition.fromWmoCode(
      jsonNumber(current['weather_code']).toInt(),
    ),
    minTemperature: jsonFirstNumber(daily['temperature_2m_min']).toDouble(),
    maxTemperature: jsonFirstNumber(daily['temperature_2m_max']).toDouble(),
    humidity: jsonNumber(current['relative_humidity_2m']).toInt(),
    windSpeed: jsonNumber(current['wind_speed_10m']).toDouble(),
    uvIndex: jsonFirstNumber(daily['uv_index_max']).toDouble(),
    observedAt: DateTime.parse(jsonString(current['time'])),
  );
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
