import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class WeatherRepository {
  /// Falls back to the last stored reading for that spot, so a failure only
  /// surfaces when there is nothing to show at all.
  Future<Result<WeatherReading, WeatherFailure>> currentWeather(
    Coordinates coordinates,
  );

  Future<Result<List<Location>, WeatherFailure>> searchLocations(
    String query, {
    String language,
  });
}
