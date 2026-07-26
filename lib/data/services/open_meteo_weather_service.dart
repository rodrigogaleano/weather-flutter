import 'package:weather_flutter/data/api/api_service.dart';
import 'package:weather_flutter/data/services/failure_mapping.dart';
import 'package:weather_flutter/data/services/weather_service.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/json.dart';
import 'package:weather_flutter/utils/result.dart';

const forecastBaseUrl = 'https://api.open-meteo.com/v1';
const _path = '/forecast';

class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService({required this.api});

  final ApiService api;

  @override
  Future<Result<CurrentWeather, WeatherFailure>> fetchCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final result = await api.get<CurrentWeather>(
      _path,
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
      Error(:final failure) => Result.error(weatherFailureOf(failure)),
    };
  }
}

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
