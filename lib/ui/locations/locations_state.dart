import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

enum LocationsStatus { initial, loading, success, failure }

/// One class with a status, so `copyWith(status: loading)` keeps the rows on
/// screen while a refresh runs.
class LocationsState extends Equatable {
  const LocationsState({
    this.status = LocationsStatus.initial,
    this.current,
    this.currentSpot,
    this.permissionDenied = false,
    this.locations = const [],
    this.isOffline = false,
    this.failure,
  });

  final LocationsStatus status;

  /// The reading for the device position, which is not a saved place and has
  /// no name of its own.
  final CurrentWeather? current;

  /// Where [current] was read, which the detail route needs and the reading
  /// itself does not carry.
  final Coordinates? currentSpot;

  final bool permissionDenied;
  final List<LocationWeather> locations;

  /// True when any row on screen came from the cache.
  final bool isOffline;

  final WeatherFailure? failure;

  bool get isEmpty =>
      status == LocationsStatus.success && locations.isEmpty && current == null;

  /// [failure] is cleared on every transition that is not a failure, so a stale
  /// one never leaks into the next render. [current] survives instead: a load
  /// that has to drop it builds the state directly.
  LocationsState copyWith({
    LocationsStatus? status,
    CurrentWeather? current,
    Coordinates? currentSpot,
    bool? permissionDenied,
    List<LocationWeather>? locations,
    bool? isOffline,
    WeatherFailure? failure,
  }) => LocationsState(
    status: status ?? this.status,
    current: current ?? this.current,
    currentSpot: currentSpot ?? this.currentSpot,
    permissionDenied: permissionDenied ?? this.permissionDenied,
    locations: locations ?? this.locations,
    isOffline: isOffline ?? this.isOffline,
    failure: status == LocationsStatus.failure ? failure : null,
  );

  @override
  List<Object?> get props => [
    status,
    current,
    currentSpot,
    permissionDenied,
    locations,
    isOffline,
    failure,
  ];
}
