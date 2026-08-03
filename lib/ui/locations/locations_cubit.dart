import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/ui/locations/locations_state.dart';
import 'package:weather_flutter/utils/result.dart';

class LocationsCubit extends Cubit<LocationsState> {
  LocationsCubit({required this.locations, required this.weather})
    : super(const LocationsState());

  final LocationsRepository locations;
  final WeatherRepository weather;

  Future<void> load() async {
    emit(state.copyWith(status: LocationsStatus.loading));

    final saved = locations.saved;
    final position = await locations.currentPosition();

    Coordinates? here;
    var permissionDenied = false;
    switch (position) {
      case Ok(:final value):
        here = value;
      case Error(:final failure):
        // An unavailable sensor has no screen of its own: the list loads
        // without the row on top.
        permissionDenied = failure == LocationFailure.permissionDenied;
    }

    final currentRequest = here == null ? null : weather.currentWeather(here);
    final results = await Future.wait(
      saved.map((location) => weather.currentWeather(location.coordinates)),
    );
    final currentResult = await currentRequest;

    // One failed reading fails the load: they share a network, so a partial
    // list would be a state the design never draws.
    CurrentWeather? current;
    var isOffline = false;
    switch (currentResult) {
      case Ok(:final value):
        current = value.weather;
        isOffline = value.fromCache;
      case Error(:final failure):
        emit(_failed(failure));
        return;
      case null:
        break;
    }

    final readings = <LocationWeather>[];
    for (var index = 0; index < results.length; index++) {
      switch (results[index]) {
        case Ok(:final value):
          readings.add(
            LocationWeather(location: saved[index], weather: value.weather),
          );
          isOffline |= value.fromCache;
        case Error(:final failure):
          emit(_failed(failure));
          return;
      }
    }

    emit(
      LocationsState(
        status: LocationsStatus.success,
        current: current,
        currentSpot: current == null ? null : here,
        permissionDenied: permissionDenied,
        locations: readings,
        isOffline: isOffline,
      ),
    );
  }

  /// Reloads whatever the request produced. When it left for the system
  /// settings the answer is still pending, and the screen's `OnResume` runs
  /// this again on the way back.
  Future<void> requestAccess() async {
    await locations.requestLocationAccess();
    await load();
  }

  /// Drops the row without refetching the survivors: their readings did not
  /// change because a neighbour left.
  Future<void> remove(Location location) async {
    await locations.remove(location);
    emit(
      state.copyWith(
        locations: [
          for (final entry in state.locations)
            if (!entry.location.isSameSpot(location)) entry,
        ],
      ),
    );
  }

  LocationsState _failed(WeatherFailure failure) =>
      LocationsState(status: LocationsStatus.failure, failure: failure);
}
