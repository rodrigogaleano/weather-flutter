import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';

/// Temperatures are always Celsius and wind is always km/h; the Fahrenheit
/// setting converts at render time, so a cached reading survives the switch.
class CurrentWeather extends Equatable {
  const CurrentWeather({
    required this.temperature,
    required this.condition,
    required this.minTemperature,
    required this.maxTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
    required this.observedAt,
  });

  final double temperature;
  final WeatherCondition condition;
  final double minTemperature;
  final double maxTemperature;
  final int humidity;
  final double windSpeed;
  final double uvIndex;

  /// Timestamped in the place's own time zone, not the device's.
  final DateTime observedAt;

  @override
  List<Object?> get props => [
    temperature,
    condition,
    minTemperature,
    maxTemperature,
    humidity,
    windSpeed,
    uvIndex,
    observedAt,
  ];
}
