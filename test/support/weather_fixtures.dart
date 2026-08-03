import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';

/// Where the device is standing, which no saved place matches.
const here = Coordinates(latitude: -23.55, longitude: -46.63);

const tokyo = Location(
  name: 'Tokyo',
  latitude: 35.68,
  longitude: 139.69,
  country: 'Japan',
);

const delhi = Location(
  name: 'Delhi',
  latitude: 28.61,
  longitude: 77.21,
  country: 'India',
);

/// The shape the repository answers with, so a test only spells out the cache
/// flag when the case is about it.
WeatherReading readingAt(double temperature, {bool fromCache = false}) =>
    WeatherReading(weather: weatherAt(temperature), fromCache: fromCache);

CurrentWeather weatherAt(double temperature) => CurrentWeather(
  temperature: temperature,
  condition: WeatherCondition.clearSky,
  minTemperature: temperature - 5,
  maxTemperature: temperature + 3,
  humidity: 62,
  windSpeed: 12,
  uvIndex: 5,
  observedAt: DateTime.utc(2026, 8, 2, 9, 32),
);
