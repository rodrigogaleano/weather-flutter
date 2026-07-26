import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class WeatherService {
  Future<Result<CurrentWeather, WeatherFailure>> fetchCurrent({
    required double latitude,
    required double longitude,
  });
}
