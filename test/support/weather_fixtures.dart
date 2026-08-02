import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';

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
