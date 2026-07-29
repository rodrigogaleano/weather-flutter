import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class WeatherRemoteDataSource {
  Future<Result<CurrentWeather, WeatherFailure>> fetchCurrent({
    required double latitude,
    required double longitude,
  });

  Future<Result<List<Location>, WeatherFailure>> search(
    String query, {
    String language,
  });
}
