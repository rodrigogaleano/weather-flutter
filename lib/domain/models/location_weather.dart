import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';

/// A saved place with its reading. The reading is not nullable: a place whose
/// fetch failed never reaches the list, because the whole load fails with it.
class LocationWeather extends Equatable {
  const LocationWeather({required this.location, required this.weather});

  final Location location;
  final CurrentWeather weather;

  @override
  List<Object?> get props => [location, weather];
}
