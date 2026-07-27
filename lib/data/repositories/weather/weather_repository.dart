import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class WeatherRepository {
  Future<Result<CurrentWeather, WeatherFailure>> currentWeather(
    Location location,
  );

  Future<Result<List<Location>, WeatherFailure>> searchLocations(
    String query, {
    String language,
  });
}
