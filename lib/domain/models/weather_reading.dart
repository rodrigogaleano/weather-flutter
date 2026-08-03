import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';

class WeatherReading extends Equatable {
  const WeatherReading({required this.weather, this.fromCache = false});

  final CurrentWeather weather;

  /// True when the network failed and the last stored reading was served
  /// instead, which the screens report with the offline banner.
  final bool fromCache;

  @override
  List<Object?> get props => [weather, fromCache];
}
