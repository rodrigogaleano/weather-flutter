import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

enum DetailStatus { initial, loading, success, failure }

class DetailState extends Equatable {
  const DetailState({
    this.status = DetailStatus.initial,
    this.location,
    this.weather,
    this.failure,
  });

  final DetailStatus status;

  /// Null while the reading belongs to the device position, which is not a
  /// saved place and has no name of its own.
  final Location? location;

  final CurrentWeather? weather;
  final WeatherFailure? failure;

  DetailState copyWith({
    DetailStatus? status,
    Location? location,
    CurrentWeather? weather,
    WeatherFailure? failure,
  }) => DetailState(
    status: status ?? this.status,
    location: location ?? this.location,
    weather: weather ?? this.weather,
    failure: status == DetailStatus.failure ? failure : null,
  );

  @override
  List<Object?> get props => [status, location, weather, failure];
}
