import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';

abstract class WeatherCacheLocalDataSource {
  /// Null when that spot was never read, and also when the entry is unreadable.
  CurrentWeather? readWeather(Coordinates coordinates);

  Future<void> writeWeather(Coordinates coordinates, CurrentWeather weather);
}
