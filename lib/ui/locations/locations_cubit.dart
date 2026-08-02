import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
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
    if (saved.isEmpty) {
      emit(const LocationsState(status: LocationsStatus.success));
      return;
    }

    final results = await Future.wait(
      saved.map((location) => weather.currentWeather(location.coordinates)),
    );

    // One failed reading fails the load: they share a network, so a partial
    // list would be a state the design never draws.
    final readings = <LocationWeather>[];
    for (var index = 0; index < results.length; index++) {
      switch (results[index]) {
        case Ok(:final value):
          readings.add(
            LocationWeather(location: saved[index], weather: value),
          );
        case Error(:final failure):
          emit(
            state.copyWith(status: LocationsStatus.failure, failure: failure),
          );
          return;
      }
    }

    emit(state.copyWith(status: LocationsStatus.success, locations: readings));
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
}
