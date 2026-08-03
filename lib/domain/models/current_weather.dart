import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/utils/json.dart';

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

  /// Throws [FormatException] on a malformed entry, like the network parsing
  /// does, so the caller decides what a corrupted cache means.
  factory CurrentWeather.fromJson(Object? json) {
    final object = jsonObject(json);
    return CurrentWeather(
      temperature: jsonNumber(object['temperature']).toDouble(),
      condition: _conditionOf(jsonString(object['condition'])),
      minTemperature: jsonNumber(object['minTemperature']).toDouble(),
      maxTemperature: jsonNumber(object['maxTemperature']).toDouble(),
      humidity: jsonNumber(object['humidity']).toInt(),
      windSpeed: jsonNumber(object['windSpeed']).toDouble(),
      uvIndex: jsonNumber(object['uvIndex']).toDouble(),
      observedAt: DateTime.parse(jsonString(object['observedAt'])),
    );
  }

  final double temperature;
  final WeatherCondition condition;
  final double minTemperature;
  final double maxTemperature;
  final int humidity;
  final double windSpeed;
  final double uvIndex;

  /// Timestamped in the place's own time zone, not the device's.
  final DateTime observedAt;

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'condition': condition.name,
    'minTemperature': minTemperature,
    'maxTemperature': maxTemperature,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'uvIndex': uvIndex,
    'observedAt': observedAt.toIso8601String(),
  };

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

WeatherCondition _conditionOf(String name) =>
    WeatherCondition.values.firstWhere(
      (condition) => condition.name == name,
      orElse: () => WeatherCondition.unknown,
    );
